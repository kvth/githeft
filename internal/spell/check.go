package spell

import (
	"strings"
	"unicode"
	"unicode/utf8"
)

// Where a word being checked is: on its own or a part of a compound.
type cpdPos int

const (
	notInCpd cpdPos = iota
	cpdBegin
	cpdEnd
)

// hit is a dictionary entry a word was found as, with the affixes that
// made it.
type hit struct {
	flags    flagSet
	pfx, sfx *affix
}

// Check tells whether a word is spelled right, trying it also in lower
// case, or with a capital, when it is written in capitals or with one.
func (d *Dict) Check(word string) bool {
	word = d.input(word)
	if word == "" {
		return true
	}
	d.mu.Lock()
	ok, cached := d.cache[word]
	d.mu.Unlock()
	if cached {
		return ok
	}
	ok = d.spell(word) != nil
	d.mu.Lock()
	if len(d.cache) > 50000 {
		clear(d.cache)
	}
	d.cache[word] = ok
	d.mu.Unlock()
	return ok
}

type capType int

const (
	noCap capType = iota
	initCap
	allCap
	huhCap     // upper case after the first letter, which is lower case
	huhInitCap // the first letter and more in upper case
)

func captype(w string) capType {
	upper, lower := 0, 0
	first := false
	for i, r := range w {
		switch {
		case unicode.IsUpper(r):
			upper++
			if i == 0 {
				first = true
			}
		case unicode.IsLower(r):
			lower++
		}
	}
	switch {
	case upper == 0:
		return noCap
	case first && upper == 1:
		return initCap
	case lower == 0:
		return allCap
	case first:
		return huhInitCap
	}
	return huhCap
}

func lowerFirst(w string) string { return strings.ToLower(w) }

func capitalize(w string) string {
	r, size := utf8.DecodeRuneInString(w)
	return string(unicode.ToTitle(r)) + w[size:]
}

// spell checks a word as Hunspell does for its capitalisation, returning
// the flags of the entry it was found as.
func (d *Dict) spell(w string) flagSet {
	switch captype(w) {
	case noCap, huhCap, huhInitCap:
		f, _ := d.checkWord(w)
		return f
	case allCap:
		if f, forbidden := d.checkWord(w); f != nil || forbidden {
			return f
		}
		init := capitalize(strings.ToLower(w))
		if f, forbidden := d.checkWord(init); forbidden {
			return nil
		} else if f != nil && !f.has(d.keepCase) {
			return f
		}
		if f, _ := d.checkWord(strings.ToLower(w)); f != nil && !f.has(d.keepCase) {
			return f
		}
		return nil
	default: // initCap
		if f, forbidden := d.checkWord(w); f != nil || forbidden {
			return f
		}
		if f, _ := d.checkWord(lowerFirst(w)); f != nil && !f.has(d.keepCase) {
			return f
		}
		return nil
	}
}

// checkWord looks a word up as it is: in the dictionary, with affixes,
// as a compound. forbidden tells a word the dictionary rules out.
func (d *Dict) checkWord(w string) (flags flagSet, forbidden bool) {
	homs := d.words[w]
	for _, f := range homs {
		if f.has(d.forbidden) {
			return nil, true
		}
	}
	for _, f := range homs {
		if !f.has(d.needAffix) && !f.has(d.onlyInCompound) {
			return nonNil(f), false
		}
	}
	if h, ok := d.affixCheck(w, 0, notInCpd); ok {
		switch {
		case h.flags.has(d.onlyInCompound):
		case h.flags.has(d.forbidden):
			return nil, true
		default:
			return nonNil(h.flags), false
		}
	}
	if d.compounds() {
		if h, ok := d.compoundCheck(w, 0, 0, false); ok {
			return nonNil(h.flags), false
		}
		if h, ok := d.compoundCheck(w, 0, 0, true); ok {
			return nonNil(h.flags), false
		}
	}
	return nil, false
}

func nonNil(f flagSet) flagSet {
	if f == nil {
		return flagSet{}
	}
	return f
}

// affixCheck finds the word as a dictionary entry with a prefix, a
// suffix, both, or two suffixes. needflag, if set, must be the entry's or
// an affix's.
func (d *Dict) affixCheck(w string, needflag flag, pos cpdPos) (hit, bool) {
	if h, ok := d.prefixCheck(w, needflag, pos); ok {
		return h, true
	}
	if h, ok := d.suffixCheck(w, nil, 0, needflag, pos); ok {
		return h, true
	}
	if len(d.contclasses) > 0 {
		if h, ok := d.suffixCheckTwofold(w, nil, needflag); ok {
			return h, true
		}
		if h, ok := d.prefixCheckTwofold(w, needflag); ok {
			return h, true
		}
	}
	return hit{}, false
}

func (d *Dict) prefixesOf(w string) [2][]*affix {
	r, _ := utf8.DecodeRuneInString(w)
	return [2][]*affix{d.pfxEmpty, d.pfxBy[r]}
}

func (d *Dict) suffixesOf(w string) [2][]*affix {
	r, _ := utf8.DecodeLastRuneInString(w)
	return [2][]*affix{d.sfxEmpty, d.sfxBy[r]}
}

func (d *Dict) prefixCheck(w string, needflag flag, pos cpdPos) (hit, bool) {
	for _, list := range d.prefixesOf(w) {
		for _, p := range list {
			if !strings.HasPrefix(w, p.add) || len(w) == len(p.add) {
				continue
			}
			// Fogemorphemes only in compounds; at a compound's end only
			// prefixes it permits.
			if pos == notInCpd && p.cont.has(d.onlyInCompound) {
				continue
			}
			if pos == cpdEnd && !p.cont.has(d.compoundPermit) {
				continue
			}
			stem := p.strip + w[len(p.add):]
			if !p.cond.matchStart(stem) {
				continue
			}
			for _, f := range d.words[stem] {
				if f.has(p.flag) && !p.cont.has(d.needAffix) &&
					(needflag == 0 || f.has(needflag) || p.cont.has(needflag)) {
					return hit{flags: f, pfx: p}, true
				}
			}
			if p.cross {
				if h, ok := d.suffixCheck(stem, p, 0, needflag, pos); ok {
					return h, true
				}
			}
		}
	}
	return hit{}, false
}

// suffixCheck finds w as a stem with a suffix; with ppfx, w is what is
// left after that prefix, and with cclass, the suffix must allow another
// suffix with that flag after it.
func (d *Dict) suffixCheck(w string, ppfx *affix, cclass flag, needflag flag, pos cpdPos) (hit, bool) {
	for _, list := range d.suffixesOf(w) {
		for _, s := range list {
			if !strings.HasSuffix(w, s.add) || len(w) == len(s.add) {
				continue
			}
			if ppfx != nil && !s.cross {
				continue
			}
			// At a compound's start only suffixes it permits.
			if pos == cpdBegin && !s.cont.has(d.compoundPermit) {
				continue
			}
			if d.circumfix != 0 {
				pc := ppfx != nil && ppfx.cont.has(d.circumfix)
				if pc != s.cont.has(d.circumfix) {
					continue
				}
			}
			if pos == notInCpd && s.cont.has(d.onlyInCompound) {
				continue
			}
			if cclass == 0 && s.cont.has(d.needAffix) && (ppfx == nil || ppfx.cont.has(d.needAffix)) {
				continue
			}
			stem := w[:len(w)-len(s.add)] + s.strip
			if !s.cond.matchEnd(stem) {
				continue
			}
			var bad flag
			if pos == notInCpd {
				bad = d.onlyInCompound
			}
			for _, f := range d.words[stem] {
				if !f.has(s.flag) && !(ppfx != nil && ppfx.cont.has(s.flag)) {
					continue
				}
				if ppfx != nil && !f.has(ppfx.flag) && !s.cont.has(ppfx.flag) {
					continue
				}
				if cclass != 0 && !s.cont.has(cclass) {
					continue
				}
				if bad != 0 && f.has(bad) {
					continue
				}
				if needflag != 0 && !f.has(needflag) && !s.cont.has(needflag) {
					continue
				}
				return hit{flags: f, pfx: ppfx, sfx: s}, true
			}
		}
	}
	return hit{}, false
}

// suffixCheckTwofold finds w as a stem with two suffixes.
func (d *Dict) suffixCheckTwofold(w string, ppfx *affix, needflag flag) (hit, bool) {
	for _, list := range d.suffixesOf(w) {
		for _, s := range list {
			if !d.contclasses[s.flag] || !strings.HasSuffix(w, s.add) || len(w) == len(s.add) {
				continue
			}
			if ppfx != nil && !s.cross {
				continue
			}
			stem := w[:len(w)-len(s.add)] + s.strip
			if !s.cond.matchEnd(stem) {
				continue
			}
			if h, ok := d.suffixCheck(stem, ppfx, s.flag, needflag, notInCpd); ok {
				h.sfx = s
				return h, true
			}
		}
	}
	return hit{}, false
}

func (d *Dict) prefixCheckTwofold(w string, needflag flag) (hit, bool) {
	for _, list := range d.prefixesOf(w) {
		for _, p := range list {
			if !p.cross || !strings.HasPrefix(w, p.add) || len(w) == len(p.add) {
				continue
			}
			stem := p.strip + w[len(p.add):]
			if !p.cond.matchStart(stem) {
				continue
			}
			if h, ok := d.suffixCheckTwofold(stem, p, needflag); ok {
				return h, true
			}
		}
	}
	return hit{}, false
}

// compoundCheck finds w as words put together, the first of them the
// wordnum-th of the whole: two of them, or with more three or more.
func (d *Dict) compoundCheck(w string, wordnum, depth int, more bool) (hit, bool) {
	if depth > 8 {
		return hit{}, false
	}
	n := utf8.RuneCountInString(w)
	if n < 2*d.compoundMin {
		return hit{}, false
	}
	i, runes := 0, 0
	for i < len(w) {
		_, size := utf8.DecodeRuneInString(w[i:])
		i += size
		runes++
		if runes < d.compoundMin {
			continue
		}
		if n-runes < d.compoundMin {
			break
		}
		first, rest := w[:i], w[i:]
		h, ok, stop := d.compoundFirst(first, wordnum)
		if stop {
			continue
		}
		if !ok {
			continue
		}
		if second, ok, forbidden := d.compoundLast(rest); forbidden {
			return hit{}, false
		} else if ok {
			_ = second
			return h, true
		}
		if more {
			if _, ok := d.compoundCheck(rest, wordnum+1, depth+1, true); ok {
				return h, true
			}
		}
	}
	return hit{}, false
}

// compoundFirst checks the first part of a compound, the wordnum-th word.
func (d *Dict) compoundFirst(w string, wordnum int) (h hit, ok, stop bool) {
	for _, f := range d.words[w] {
		if f.has(d.compoundForbid) {
			return hit{}, false, true
		}
	}
	for _, f := range d.words[w] {
		if f.has(d.needAffix) {
			continue
		}
		if f.has(d.compoundFlag) || (wordnum == 0 && f.has(d.compoundBegin)) || (wordnum > 0 && f.has(d.compoundMiddle)) {
			if f.has(d.forbidden) {
				return hit{}, false, true
			}
			return hit{flags: f}, true, false
		}
	}
	// With affixes, which must allow the word to begin (or go on) a
	// compound.
	var found bool
	if d.compoundFlag != 0 {
		if h, found = d.prefixCheck(w, d.compoundFlag, cpdBegin); !found {
			if h, found = d.suffixCheck(w, nil, 0, d.compoundFlag, cpdBegin); found && h.sfx != nil &&
				(h.sfx.cont.has(d.compoundForbid) || h.sfx.cont.has(d.compoundEnd)) {
				found = false
			}
		}
	}
	if !found {
		need := d.compoundBegin
		if wordnum > 0 {
			need = d.compoundMiddle
		}
		if need != 0 {
			if h, found = d.suffixCheck(w, nil, 0, need, cpdBegin); !found {
				h, found = d.prefixCheck(w, need, cpdBegin)
			}
		}
	}
	if !found {
		return hit{}, false, false
	}
	for _, a := range []*affix{h.pfx, h.sfx} {
		if a != nil && a.cont.has(d.compoundForbid) {
			return hit{}, false, false
		}
	}
	if h.flags.has(d.forbidden) {
		return hit{}, false, true
	}
	return h, true, false
}

// compoundLast checks the last part of a compound.
func (d *Dict) compoundLast(w string) (h hit, ok, forbidden bool) {
	for _, f := range d.words[w] {
		if f.has(d.needAffix) {
			continue
		}
		if f.has(d.compoundFlag) || f.has(d.compoundEnd) {
			if f.has(d.forbidden) {
				return hit{}, false, true
			}
			return hit{flags: f}, true, false
		}
	}
	var found bool
	if d.compoundFlag != 0 {
		h, found = d.affixCheck(w, d.compoundFlag, cpdEnd)
	}
	if !found && d.compoundEnd != 0 {
		h, found = d.affixCheck(w, d.compoundEnd, cpdEnd)
	}
	if !found {
		return hit{}, false, false
	}
	for _, a := range []*affix{h.pfx, h.sfx} {
		if a != nil && a.cont.has(d.compoundForbid) {
			return hit{}, false, false
		}
	}
	if h.flags.has(d.forbidden) {
		return hit{}, false, true
	}
	return h, true, false
}
