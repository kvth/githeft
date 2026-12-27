package lint

import (
	"regexp"
	"strings"
	"unicode/utf8"
)

type kind int

const (
	text kind = iota
	blank
	front   // front matter, its --- lines too
	fence   // the ``` or ~~~ line that opens or closes a code block
	code    // in a fenced code block
	math    // in a $$ block, its $$ lines too
	comment // in an HTML comment over several lines
	under   // the === or --- below a setext heading
)

type line struct {
	raw  string
	kind kind
	// masked is raw with code spans, inline math, HTML comments and wiki
	// links blanked out, keeping its length, for the rules that look into
	// the text.
	masked string
	// The fence's character and length, and whether it opens the block.
	fenceMark string
	opens     bool
	// inList is whether the line is inside a list item: an item, or
	// indented below one without a blank line breaking the list.
	inList bool
	// inFence is whether a code line is in a fenced block, not an
	// indented one.
	inFence bool
}

type heading struct {
	line int
	// last is the underline of a setext heading, else line.
	last   int
	level  int
	text   string
	setext bool
	// inList is whether the heading is indented in a list item.
	inList bool
	// For ATX headings: where the #s end and the text starts, in bytes.
	hashes, textAt int
}

type item struct {
	line    int
	indent  int // columns, tabs counted to the next multiple of 4
	endCol  int // the column after the marker
	marker  string
	ordered bool
	// Where the marker starts and ends in the line, in bytes.
	at, end int
}

type table struct {
	header, delimiter, last int
	columns                 int
}

type doc struct {
	lines    []line
	headings []heading
	items    []item
	tables   []table
	// The front matter's lines (0 when there is none) and whether it has
	// a title.
	frontEnd   int
	frontTitle bool
	// The rules switched off on each line by markdownlint-disable comments.
	off []map[string]bool
}

var (
	atx          = regexp.MustCompile(`^( {0,3})(#{1,6})([ \t]+|$)`)
	atxNoSpace   = regexp.MustCompile(`^ {0,3}#{1,6}[^#\s]`)
	setextLine   = regexp.MustCompile(`^ {0,3}(=+|-+)[ \t]*$`)
	listItem     = regexp.MustCompile(`^([ \t]*)([-*+]|\d{1,9}[.)])([ \t]+|$)`)
	thematic     = regexp.MustCompile(`^ {0,3}(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})$`)
	delimiterRow = regexp.MustCompile(`^[ \t]*\|?[ \t]*:?-+:?[ \t]*(\|[ \t]*:?-+:?[ \t]*)*\|?[ \t]*$`)
	titleKey     = regexp.MustCompile(`^\s*"?title"?\s*[:=]`)
	directive    = regexp.MustCompile(`<!--\s*markdownlint-(disable-next-line|disable-line|disable-file|enable-file|disable|enable|capture|restore)((?:\s+[^\s>]+)*?)\s*-->`)
	wikiLink     = regexp.MustCompile(`!?\[\[[^\[\]\n]*\]\]`)
	htmlCode     = regexp.MustCompile(`(?i)<pre\b[^>]*>.*?</pre>|<code\b[^>]*>.*?</code>`)
	htmlComment  = regexp.MustCompile(`<!--.*?-->`)
)

func parse(src string) *doc {
	raws := strings.Split(src, "\n")
	d := &doc{lines: make([]line, len(raws))}
	for i, r := range raws {
		d.lines[i] = line{raw: strings.TrimSuffix(r, "\r")}
	}
	n := len(d.lines)
	i := 0
	if n > 0 && strings.TrimRight(d.lines[0].raw, " \t") == "---" {
		for j := 1; j < n; j++ {
			t := strings.TrimRight(d.lines[j].raw, " \t")
			if t == "---" || t == "..." {
				for k := 0; k <= j; k++ {
					d.lines[k].kind = front
					if k > 0 && k < j && titleKey.MatchString(d.lines[k].raw) {
						d.frontTitle = true
					}
				}
				d.frontEnd = j + 1
				i = j + 1
				break
			}
		}
	}
	open := ""
	inMath, inComment := false, false
	for ; i < n; i++ {
		l := &d.lines[i]
		trimmed := strings.TrimLeft(l.raw, " \t")
		switch {
		case open != "":
			if f := fenceOf(trimmed); f != "" && f[0] == open[0] && len(f) >= len(open) && strings.TrimSpace(trimmed[len(f):]) == "" {
				l.kind, l.fenceMark = fence, f
				open = ""
			} else {
				l.kind, l.inFence = code, true
			}
		case inMath:
			l.kind = math
			if strings.HasSuffix(strings.TrimSpace(l.raw), "$$") {
				inMath = false
			}
		case inComment:
			l.kind = comment
			if strings.Contains(l.raw, "-->") {
				inComment = false
			}
		case strings.TrimSpace(l.raw) == "":
			l.kind = blank
		default:
			if f := fenceOf(trimmed); f != "" && !(f[0] == '`' && strings.Contains(trimmed[len(f):], "`")) {
				l.kind, l.fenceMark, l.opens = fence, f, true
				open = f
				continue
			}
			t := strings.TrimSpace(l.raw)
			if strings.HasPrefix(t, "$$") && (t == "$$" || !strings.HasSuffix(t[2:], "$$")) {
				l.kind = math
				inMath = true
				continue
			}
			if c := strings.LastIndex(t, "<!--"); c >= 0 && !strings.Contains(t[c:], "-->") {
				// The text before the comment stays text.
				inComment = true
			}
		}
	}
	for i := range d.lines {
		l := &d.lines[i]
		if l.kind == text {
			l.masked = mask(l.raw)
		}
	}
	d.structure()
	d.directives()
	return d
}

// fenceOf is the ``` or ~~~ (or longer) at the start of s, or "".
func fenceOf(s string) string {
	if len(s) < 3 || (s[0] != '`' && s[0] != '~') {
		return ""
	}
	n := 0
	for n < len(s) && s[n] == s[0] {
		n++
	}
	if n < 3 {
		return ""
	}
	return s[:n]
}

// mask blanks out code spans, inline math, HTML comments and wiki links.
func mask(s string) string {
	b := []byte(s)
	blankOut := func(from, to int) {
		for k := from; k < to; k++ {
			b[k] = ' '
		}
	}
	// Code spans: a run of backticks to the next run as long.
	for i := 0; i < len(b); {
		if b[i] != '`' || (i > 0 && b[i-1] == '\\') {
			i++
			continue
		}
		n := 0
		for i+n < len(b) && b[i+n] == '`' {
			n++
		}
		end := -1
		for j := i + n; j < len(b); {
			if b[j] != '`' {
				j++
				continue
			}
			m := 0
			for j+m < len(b) && b[j+m] == '`' {
				m++
			}
			if m == n {
				end = j + m
				break
			}
			j += m
		}
		if end < 0 {
			i += n
			continue
		}
		blankOut(i, end)
		i = end
	}
	maskMath(b)
	for _, re := range []*regexp.Regexp{htmlComment, htmlCode, wikiLink} {
		for _, m := range re.FindAllIndex(b, -1) {
			blankOut(m[0], m[1])
		}
	}
	return string(b)
}

// maskMath blanks out inline math as Pandoc finds it: $ not followed by
// a space, to the next $ not after a space nor before a digit, so prices
// ($5 and $6) stay text.
func maskMath(b []byte) {
	for i := 0; i < len(b); i++ {
		if b[i] != '$' || (i > 0 && b[i-1] == '\\') || i+1 >= len(b) || b[i+1] == ' ' || b[i+1] == '\t' || b[i+1] == '$' {
			continue
		}
		for j := i + 1; j < len(b); j++ {
			if b[j] != '$' || b[j-1] == '\\' {
				continue
			}
			if b[j-1] == ' ' || b[j-1] == '\t' || (j+1 < len(b) && b[j+1] >= '0' && b[j+1] <= '9') {
				continue
			}
			for k := i; k <= j; k++ {
				b[k] = ' '
			}
			i = j
			break
		}
	}
}

func indentOf(s string) (cols, bytes int) {
	for bytes < len(s) {
		switch s[bytes] {
		case ' ':
			cols++
		case '\t':
			cols += 4 - cols%4
		default:
			return
		}
		bytes++
	}
	return
}

// structure finds the headings, list items and tables.
func (d *doc) structure() {
	inList := false
	prevBlank := true
	for i := 0; i < len(d.lines); i++ {
		l := &d.lines[i]
		if l.kind == blank {
			prevBlank = true
			continue
		}
		if l.kind != text {
			if l.kind == fence || l.kind == code {
				l.inList = inList && (l.kind == code || indentFirst(l.raw) > 0)
			}
			prevBlank = false
			continue
		}
		s := l.masked
		cols, _ := indentOf(l.raw)
		// An indented code block: after a blank line, or more of one.
		if cols >= 4 && !inList && (prevBlank || (i > 0 && d.lines[i-1].kind == code && d.lines[i-1].fenceMark == "" && !d.lines[i-1].inFence)) {
			l.kind, l.masked = code, ""
			prevBlank = false
			continue
		}
		// Setext headings: a paragraph line underlined.
		if i+1 < len(d.lines) && d.lines[i+1].kind == text && cols < 4 && !inList {
			if m := setextLine.FindStringSubmatch(d.lines[i+1].raw); m != nil && paragraphLine(s) {
				level := 1
				if m[1][0] == '-' {
					level = 2
				}
				d.headings = append(d.headings, heading{line: i, last: i + 1, level: level, text: strings.TrimSpace(l.raw), setext: true})
				d.lines[i+1].kind = under
				d.lines[i+1].masked = ""
				inList = false
				i++
				prevBlank = false
				continue
			}
		}
		if m := atx.FindStringSubmatchIndex(l.raw); m != nil {
			level := m[5] - m[4]
			body := strings.TrimRight(l.raw[m[7]:], " \t")
			// Without a closing run of #s.
			if t := strings.TrimRight(body, "#"); t != body && (t == "" || strings.HasSuffix(t, " ") || strings.HasSuffix(t, "\t")) {
				body = strings.TrimRight(t, " \t")
			}
			nested := inList && cols > 0
			d.headings = append(d.headings, heading{line: i, last: i, level: level, text: body, hashes: m[5], textAt: m[7], inList: nested})
			inList = nested
			prevBlank = false
			continue
		}
		if thematic.MatchString(s) {
			inList = false
			prevBlank = false
			continue
		}
		if m := listItem.FindStringSubmatchIndex(s); m != nil {
			col, _ := indentOf(s[:m[3]])
			marker := s[m[4]:m[5]]
			d.items = append(d.items, item{
				line: i, indent: col, endCol: col + m[5] - m[4], marker: marker, ordered: marker[0] >= '0' && marker[0] <= '9',
				at: m[4], end: m[5],
			})
			inList = true
			l.inList = true
			prevBlank = false
			continue
		}
		if inList && (cols > 0 || !prevBlank) {
			// A paragraph of the item, or a lazy line of it.
			l.inList = true
		} else {
			inList = false
		}
		// A table: a header row with pipes over a delimiter row.
		if strings.Contains(l.raw, "|") && i+1 < len(d.lines) && d.lines[i+1].kind == text &&
			delimiterRow.MatchString(d.lines[i+1].raw) && strings.Contains(d.lines[i+1].raw, "|") {
			t := table{header: i, delimiter: i + 1, last: i + 1, columns: len(cells(d.lines[i+1].raw))}
			for j := i + 2; j < len(d.lines) && d.lines[j].kind == text && strings.Contains(d.lines[j].raw, "|"); j++ {
				t.last = j
			}
			d.tables = append(d.tables, t)
			i = t.last
		}
		prevBlank = false
	}
}

func indentFirst(s string) int {
	c, _ := indentOf(s)
	return c
}

// paragraphLine is whether s can be the text of a setext heading: not a
// list item, quote, table row or HTML.
func paragraphLine(s string) bool {
	t := strings.TrimSpace(s)
	return t != "" && !listItem.MatchString(s) && !strings.HasPrefix(t, ">") && !strings.HasPrefix(t, "|") &&
		!strings.HasPrefix(t, "<") && !strings.HasPrefix(t, ":::") && !atx.MatchString(s)
}

// cells splits a table row at its pipes that are not escaped, without the
// pipes at its ends; byte ranges of each cell. As in GitHub's tables (and
// the editor's), a pipe in code splits the row too.
func cells(row string) [][2]int {
	t := strings.TrimRight(row, " \t")
	i := len(t) - len(strings.TrimLeft(t, " \t"))
	if i < len(t) && t[i] == '|' {
		i++
	}
	start := i
	end := len(t)
	if end > start && t[end-1] == '|' && (end < 2 || t[end-2] != '\\') {
		end--
	}
	var out [][2]int
	for j := start; j < end; j++ {
		if t[j] == '\\' {
			j++
			continue
		}
		if t[j] == '|' {
			out = append(out, [2]int{start, j})
			start = j + 1
		}
	}
	return append(out, [2]int{start, end})
}

// directives finds the rules switched off on each line by comments like
// <!-- markdownlint-disable MD001 -->.
func (d *doc) directives() {
	d.off = make([]map[string]bool, len(d.lines))
	type found struct {
		line  int
		verb  string
		names []string
	}
	var all []found
	for i, l := range d.lines {
		if l.kind == code || l.kind == fence || l.kind == front || !strings.Contains(l.raw, "markdownlint-") {
			continue
		}
		for _, m := range directive.FindAllStringSubmatch(l.raw, -1) {
			all = append(all, found{i, m[1], strings.Fields(m[2])})
		}
	}
	if len(all) == 0 {
		return
	}
	ids := func(names []string) []string {
		if len(names) == 0 {
			var every []string
			for _, r := range rules {
				every = append(every, r.id)
			}
			return every
		}
		var out []string
		for _, n := range names {
			out = append(out, ruleNames(n)...)
		}
		return out
	}
	set := func(m map[string]bool, names []string, off bool) {
		for _, id := range ids(names) {
			if off {
				m[id] = true
			} else {
				delete(m, id)
			}
		}
	}
	file := map[string]bool{}
	for _, f := range all {
		switch f.verb {
		case "disable-file":
			set(file, f.names, true)
		case "enable-file":
			set(file, f.names, false)
		}
	}
	state := map[string]bool{}
	for k := range file {
		state[k] = true
	}
	var captured []map[string]bool
	at := 0
	for i := range d.lines {
		extra := map[string]bool{}
		for ; at < len(all) && all[at].line == i; at++ {
			f := all[at]
			switch f.verb {
			case "disable":
				state = copyMap(state)
				set(state, f.names, true)
			case "enable":
				state = copyMap(state)
				set(state, f.names, false)
			case "capture":
				captured = append(captured, state)
			case "restore":
				if len(captured) > 0 {
					state = captured[len(captured)-1]
					captured = captured[:len(captured)-1]
				}
			case "disable-line":
				set(extra, f.names, true)
			case "disable-next-line":
				if i+1 < len(d.lines) {
					if d.off[i+1] == nil {
						d.off[i+1] = map[string]bool{}
					}
					set(d.off[i+1], f.names, true)
				}
			}
		}
		if len(extra) == 0 && d.off[i] == nil {
			d.off[i] = state
			continue
		}
		m := copyMap(state)
		for k := range extra {
			m[k] = true
		}
		for k := range d.off[i] {
			m[k] = true
		}
		d.off[i] = m
	}
}

func copyMap(m map[string]bool) map[string]bool {
	out := make(map[string]bool, len(m))
	for k, v := range m {
		out[k] = v
	}
	return out
}

// utf16At is the UTF-16 length of s[:i].
func utf16At(s string, i int) int {
	n := 0
	for _, r := range s[:min(i, len(s))] {
		if r >= 0x10000 {
			n += 2
		} else {
			n++
		}
	}
	return n
}

func runeLen(s string) int { return utf8.RuneCountInString(s) }
