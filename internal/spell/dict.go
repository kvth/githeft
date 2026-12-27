// Package spell checks words against Hunspell dictionaries (.aff and .dic
// files, as LibreOffice and most spell checkers use them), with what of
// Hunspell's affix and compound rules the common dictionaries need, and
// finds the words of Markdown notes to check.
package spell

import (
	"bufio"
	"fmt"
	"io"
	"slices"
	"strconv"
	"strings"
	"sync"
	"unicode/utf8"
)

type flag uint32

// flagSet is sorted.
type flagSet []flag

func (s flagSet) has(f flag) bool {
	if f == 0 || len(s) == 0 {
		return false
	}
	_, ok := slices.BinarySearch(s, f)
	return ok
}

type flagMode int

const (
	flagChar flagMode = iota // one character a flag
	flagLong                 // two characters a flag
	flagNum                  // numbers, separated by commas
)

// affix is a prefix or suffix rule: strip is taken off the stem and add
// put in its place, where the stem matches cond.
type affix struct {
	flag   flag
	strip  string
	add    string
	cond   condition
	cont   flagSet
	cross  bool
	prefix bool
}

// condition matches the start (prefixes) or end (suffixes) of a stem: one
// part a character, each any character, one of some or none of some.
type condition []condPart

type condPart struct {
	any   bool
	neg   bool
	runes []rune
}

func (p condPart) match(r rune) bool {
	if p.any {
		return true
	}
	return slices.Contains(p.runes, r) != p.neg
}

func parseCondition(s string) (condition, error) {
	if s == "." || s == "" {
		return nil, nil
	}
	var c condition
	rs := []rune(s)
	for i := 0; i < len(rs); i++ {
		switch rs[i] {
		case '.':
			c = append(c, condPart{any: true})
		case '[':
			j := i + 1
			p := condPart{}
			if j < len(rs) && rs[j] == '^' {
				p.neg = true
				j++
			}
			for j < len(rs) && rs[j] != ']' {
				p.runes = append(p.runes, rs[j])
				j++
			}
			if j >= len(rs) {
				return nil, fmt.Errorf("condition %q: no ]", s)
			}
			c = append(c, p)
			i = j
		default:
			c = append(c, condPart{runes: []rune{rs[i]}})
		}
	}
	return c, nil
}

func (c condition) matchStart(s string) bool {
	for _, p := range c {
		r, size := utf8.DecodeRuneInString(s)
		if size == 0 || !p.match(r) {
			return false
		}
		s = s[size:]
	}
	return true
}

func (c condition) matchEnd(s string) bool {
	for i := len(c) - 1; i >= 0; i-- {
		r, size := utf8.DecodeLastRuneInString(s)
		if size == 0 || !c[i].match(r) {
			return false
		}
		s = s[:len(s)-size]
	}
	return true
}

// Dict is a loaded dictionary. It is safe for use by several goroutines.
type Dict struct {
	words map[string][]flagSet

	prefixes, suffixes []*affix
	// The affixes by the first (prefixes) or last (suffixes) character of
	// what they add; those that add nothing apart.
	pfxBy, sfxBy       map[rune][]*affix
	pfxEmpty, sfxEmpty []*affix
	// The flags some affix has in its continuation, for two suffixes.
	contclasses map[flag]bool

	mode    flagMode
	aliases []flagSet

	forbidden, needAffix, onlyInCompound, keepCase, noSuggest, circumfix flag
	compoundFlag, compoundBegin, compoundMiddle, compoundEnd             flag
	compoundPermit, compoundForbid                                       flag
	compoundMin                                                          int

	try    []rune
	rep    [][2]string
	iconv  [][2]string
	ignore string

	mu    sync.Mutex
	cache map[string]bool
}

func (d *Dict) compounds() bool {
	return d.compoundFlag != 0 || d.compoundBegin != 0
}

// Load reads a dictionary from its .aff and .dic files, which must be
// UTF-8 or ISO 8859-1.
func Load(aff, dic io.Reader) (*Dict, error) {
	d := &Dict{
		words:       map[string][]flagSet{},
		pfxBy:       map[rune][]*affix{},
		sfxBy:       map[rune][]*affix{},
		contclasses: map[flag]bool{},
		compoundMin: 3,
		cache:       map[string]bool{},
	}
	if err := d.readAff(aff); err != nil {
		return nil, fmt.Errorf("affix file: %w", err)
	}
	if err := d.readDic(dic); err != nil {
		return nil, fmt.Errorf("dictionary file: %w", err)
	}
	return d, nil
}

// lines reads a file's lines as UTF-8, converting from ISO 8859-1 once
// it says it is (or when a line is no UTF-8).
func lines(r io.Reader, fn func(string) error) error {
	sc := bufio.NewScanner(r)
	sc.Buffer(make([]byte, 64*1024), 4*1024*1024)
	latin1 := false
	for sc.Scan() {
		b := sc.Bytes()
		var line string
		if latin1 || !utf8.Valid(b) {
			rs := make([]rune, len(b))
			for i, c := range b {
				rs[i] = rune(c)
			}
			line = string(rs)
		} else {
			line = string(b)
		}
		line = strings.TrimPrefix(line, "\uFEFF")
		if strings.HasPrefix(line, "SET ") {
			enc := strings.ToUpper(strings.TrimSpace(line[4:]))
			switch enc {
			case "UTF-8":
			case "ISO8859-1", "ISO-8859-1", "ISO8859-15", "ISO-8859-15":
				latin1 = true
			default:
				return fmt.Errorf("the encoding %s is not supported", enc)
			}
		}
		if err := fn(line); err != nil {
			return err
		}
	}
	return sc.Err()
}

func (d *Dict) readAff(r io.Reader) error {
	// Lines still to come of a directive with a count, like REP 3.
	var pending string
	var left int
	remaining := map[string]int{} // affix lines still to come, by PFX/SFX and flag
	cross := map[string]bool{}
	var flagDirectives []func() error
	err := lines(r, func(line string) error {
		f := strings.Fields(line)
		if len(f) == 0 || strings.HasPrefix(f[0], "#") {
			return nil
		}
		if left > 0 && f[0] == pending {
			left--
			switch pending {
			case "REP", "ICONV":
				if len(f) >= 3 {
					from, to := f[1], f[2]
					if pending == "REP" {
						from, to = strings.ReplaceAll(from, "_", " "), strings.ReplaceAll(to, "_", " ")
						d.rep = append(d.rep, [2]string{from, to})
					} else {
						d.iconv = append(d.iconv, [2]string{from, to})
					}
				}
			case "AF":
				if len(f) >= 2 {
					set, err := d.parseFlags(f[1], false)
					if err != nil {
						return err
					}
					d.aliases = append(d.aliases, set)
				}
			}
			return nil
		}
		switch f[0] {
		case "FLAG":
			if len(f) > 1 {
				switch strings.ToLower(f[1]) {
				case "long":
					d.mode = flagLong
				case "num":
					d.mode = flagNum
				}
			}
		case "REP", "ICONV", "AF", "BREAK", "MAP", "OCONV", "PHONE", "COMPOUNDRULE", "CHECKCOMPOUNDPATTERN", "AM", "KEY":
			if len(f) > 1 {
				if n, err := strconv.Atoi(f[1]); err == nil {
					pending, left = f[0], n
				}
			}
		case "TRY":
			if len(f) > 1 {
				d.try = []rune(f[1])
			}
		case "IGNORE":
			if len(f) > 1 {
				d.ignore = f[1]
			}
		case "COMPOUNDMIN":
			if len(f) > 1 {
				if n, err := strconv.Atoi(f[1]); err == nil && n > 0 {
					d.compoundMin = n
				}
			}
		case "FORBIDDENWORD", "NEEDAFFIX", "PSEUDOROOT", "ONLYINCOMPOUND", "KEEPCASE", "NOSUGGEST", "CIRCUMFIX",
			"COMPOUNDFLAG", "COMPOUNDBEGIN", "COMPOUNDMIDDLE", "COMPOUNDEND", "COMPOUNDLAST", "COMPOUNDPERMITFLAG", "COMPOUNDFORBIDFLAG":
			if len(f) < 2 {
				return nil
			}
			name, value := f[0], f[1]
			// After FLAG, which may come later.
			flagDirectives = append(flagDirectives, func() error {
				fl, err := d.parseFlag(value)
				if err != nil {
					return err
				}
				switch name {
				case "FORBIDDENWORD":
					d.forbidden = fl
				case "NEEDAFFIX", "PSEUDOROOT":
					d.needAffix = fl
				case "ONLYINCOMPOUND":
					d.onlyInCompound = fl
				case "KEEPCASE":
					d.keepCase = fl
				case "NOSUGGEST":
					d.noSuggest = fl
				case "CIRCUMFIX":
					d.circumfix = fl
				case "COMPOUNDFLAG":
					d.compoundFlag = fl
				case "COMPOUNDBEGIN":
					d.compoundBegin = fl
				case "COMPOUNDMIDDLE":
					d.compoundMiddle = fl
				case "COMPOUNDEND", "COMPOUNDLAST":
					d.compoundEnd = fl
				case "COMPOUNDPERMITFLAG":
					d.compoundPermit = fl
				case "COMPOUNDFORBIDFLAG":
					d.compoundForbid = fl
				}
				return nil
			})
		case "PFX", "SFX":
			if len(f) < 4 {
				return nil
			}
			key := f[0] + " " + f[1]
			if remaining[key] == 0 {
				// The header: PFX A Y 3.
				n, err := strconv.Atoi(f[3])
				if err != nil {
					return fmt.Errorf("%q: %w", line, err)
				}
				remaining[key], cross[key] = n, f[2] == "Y"
				return nil
			}
			remaining[key]--
			fl, err := d.parseFlag(f[1])
			if err != nil {
				return err
			}
			a := &affix{flag: fl, cross: cross[key], prefix: f[0] == "PFX"}
			if f[2] != "0" {
				a.strip = f[2]
			}
			add := f[3]
			if i := strings.IndexByte(add, '/'); i >= 0 {
				if a.cont, err = d.parseFlags(add[i+1:], true); err != nil {
					return err
				}
				add = add[:i]
			}
			if add != "0" {
				a.add = d.clean(add)
			}
			cond := "."
			if len(f) > 4 {
				cond = f[4]
			}
			if a.cond, err = parseCondition(cond); err != nil {
				return err
			}
			if a.prefix {
				d.prefixes = append(d.prefixes, a)
			} else {
				d.suffixes = append(d.suffixes, a)
			}
		}
		return nil
	})
	if err != nil {
		return err
	}
	for _, fn := range flagDirectives {
		if err := fn(); err != nil {
			return err
		}
	}
	// Affix flags were read before FLAG may have said how: read them
	// again is not needed, as FLAG comes first in every dictionary that
	// uses it; index them.
	for _, a := range d.prefixes {
		if r, _ := utf8.DecodeRuneInString(a.add); a.add == "" {
			d.pfxEmpty = append(d.pfxEmpty, a)
		} else {
			d.pfxBy[r] = append(d.pfxBy[r], a)
		}
		for _, c := range a.cont {
			d.contclasses[c] = true
		}
	}
	for _, a := range d.suffixes {
		if r, _ := utf8.DecodeLastRuneInString(a.add); a.add == "" {
			d.sfxEmpty = append(d.sfxEmpty, a)
		} else {
			d.sfxBy[r] = append(d.sfxBy[r], a)
		}
		for _, c := range a.cont {
			d.contclasses[c] = true
		}
	}
	return nil
}

func (d *Dict) parseFlag(s string) (flag, error) {
	set, err := d.parseFlags(s, false)
	if err != nil || len(set) == 0 {
		return 0, err
	}
	return set[0], nil
}

// parseFlags reads flags as the FLAG mode says; with aliases (AF) and
// alias true, a number stands for the alias's flags.
func (d *Dict) parseFlags(s string, alias bool) (flagSet, error) {
	if alias && len(d.aliases) > 0 {
		if n, err := strconv.Atoi(s); err == nil {
			if n < 1 || n > len(d.aliases) {
				return nil, fmt.Errorf("no flag alias %d", n)
			}
			return d.aliases[n-1], nil
		}
	}
	var set flagSet
	switch d.mode {
	case flagNum:
		for _, p := range strings.Split(s, ",") {
			n, err := strconv.ParseUint(strings.TrimSpace(p), 10, 32)
			if err != nil {
				return nil, fmt.Errorf("flag %q: %w", p, err)
			}
			set = append(set, flag(n))
		}
	case flagLong:
		rs := []rune(s)
		for i := 0; i+1 < len(rs); i += 2 {
			set = append(set, flag(rs[i])<<16|flag(rs[i+1]))
		}
	default:
		for _, r := range s {
			set = append(set, flag(r))
		}
	}
	slices.Sort(set)
	return slices.Compact(set), nil
}

func (d *Dict) readDic(r io.Reader) error {
	first := true
	return lines(r, func(line string) error {
		if first {
			first = false
			if _, err := strconv.Atoi(strings.TrimSpace(line)); err == nil {
				return nil
			}
		}
		// Comments, and the notes some dictionaries begin with.
		if line == "" || line[0] == '\t' || line[0] == ' ' || line[0] == '#' {
			return nil
		}
		if i := strings.IndexByte(line, '\t'); i >= 0 {
			line = line[:i]
		}
		// Morphological fields after a space: "word/AB po:noun".
		if i := strings.Index(line, " "); i > 0 && strings.Contains(line[i:], ":") {
			line = line[:i]
		}
		word, flags := line, ""
		for i := 0; i < len(line); i++ {
			if line[i] == '\\' && i+1 < len(line) {
				i++
				continue
			}
			if line[i] == '/' && i > 0 {
				word, flags = line[:i], line[i+1:]
				break
			}
		}
		word = d.clean(strings.ReplaceAll(word, `\/`, "/"))
		if word == "" {
			return nil
		}
		var set flagSet
		if flags != "" {
			var err error
			if set, err = d.parseFlags(strings.TrimSpace(flags), true); err != nil {
				return fmt.Errorf("%q: %w", line, err)
			}
		}
		d.words[word] = append(d.words[word], set)
		return nil
	})
}

// clean takes out the characters IGNORE names.
func (d *Dict) clean(s string) string {
	if d.ignore == "" || !strings.ContainsAny(s, d.ignore) {
		return s
	}
	return strings.Map(func(r rune) rune {
		if strings.ContainsRune(d.ignore, r) {
			return -1
		}
		return r
	}, s)
}

// input converts a word as ICONV and IGNORE say.
func (d *Dict) input(w string) string {
	for _, c := range d.iconv {
		w = strings.ReplaceAll(w, c[0], c[1])
	}
	return d.clean(w)
}
