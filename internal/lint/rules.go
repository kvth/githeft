package lint

import (
	"fmt"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"unicode/utf8"

	"gopkg.in/yaml.v3"
)

// Problem is a rule a note breaks, and where: the line (from 0) and the
// range in it, in UTF-16 code units.
type Problem struct {
	Rule, Alias string
	Line        int
	Start, End  int
	Message     string
	Fix         *Fix
}

// Fix is the edit that mends a problem: the range of the whole text (in
// UTF-16 code units) to put Text in place of, and what it does.
type Fix struct {
	Start, End int
	Text       string
	Title      string
}

// RuleInfo describes a rule, for the documentation.
type RuleInfo struct {
	ID, Alias, Title string
}

// Rules are the rules there are, in the order of their ids.
func Rules() []RuleInfo {
	out := make([]RuleInfo, len(rules))
	for i, r := range rules {
		out[i] = RuleInfo{r.id, r.alias, r.title}
	}
	return out
}

type rule struct {
	id, alias, title string
	tags             []string
	check            func(c *ctx)
}

// edit is a fix within a line: bytes [start, end) of the line, where end
// past the line's end takes its line break too.
type edit struct {
	line, start, end int
	text, title      string
}

type ctx struct {
	d      *doc
	src    string
	id     string
	alias  string
	params map[string]*yaml.Node
	starts []int // where each line starts in src, in UTF-16 code units
	out    *[]Problem
}

func (c *ctx) report(line, start, end int, msg string, fix *edit) {
	if c.d.off[line][c.id] {
		return
	}
	raw := c.d.lines[line].raw
	p := Problem{
		Rule: c.id, Alias: c.alias, Line: line,
		Start: utf16At(raw, start), End: utf16At(raw, end),
		Message: msg,
	}
	if fix != nil {
		fr := c.d.lines[fix.line].raw
		at := func(b int) int {
			if b > len(fr) {
				if fix.line+1 < len(c.starts) {
					return c.starts[fix.line+1]
				}
				return c.starts[fix.line] + utf16At(fr, len(fr))
			}
			return c.starts[fix.line] + utf16At(fr, b)
		}
		p.Fix = &Fix{Start: at(fix.start), End: at(fix.end), Text: fix.text, Title: fix.title}
	}
	*c.out = append(*c.out, p)
}

func (c *ctx) param(name string) *yaml.Node {
	if c.params == nil {
		return nil
	}
	return c.params[name]
}

func (c *ctx) intParam(name string, def int) int {
	if v := c.param(name); v != nil {
		if n, err := strconv.Atoi(v.Value); err == nil {
			return n
		}
	}
	return def
}

func (c *ctx) boolParam(name string, def bool) bool {
	if v := c.param(name); v != nil {
		if b, err := strconv.ParseBool(v.Value); err == nil {
			return b
		}
	}
	return def
}

func (c *ctx) stringParam(name, def string) string {
	if v := c.param(name); v != nil && v.Kind == yaml.ScalarNode {
		return v.Value
	}
	return def
}

func (c *ctx) listParam(name string, def []string) []string {
	v := c.param(name)
	if v == nil || v.Kind != yaml.SequenceNode {
		return def
	}
	var out []string
	for _, e := range v.Content {
		out = append(out, e.Value)
	}
	return out
}

// Check lists the problems of the note src under cfg, in the order of
// where they are.
func Check(src string, cfg *Config) []Problem {
	d := parse(src)
	starts := make([]int, len(d.lines))
	pos := 0
	for i, raw := range strings.Split(src, "\n") {
		starts[i] = pos
		pos += utf16At(raw, len(raw)) + 1
	}
	settings := cfg.resolve()
	var out []Problem
	for _, r := range rules {
		s := settings[r.id]
		if !s.on {
			continue
		}
		r.check(&ctx{d: d, src: src, id: r.id, alias: r.alias, params: s.params, starts: starts, out: &out})
	}
	sort.SliceStable(out, func(i, j int) bool {
		if out[i].Line != out[j].Line {
			return out[i].Line < out[j].Line
		}
		return out[i].Start < out[j].Start
	})
	return out
}

var rules []rule

func init() {
	rules = []rule{
		{"MD001", "heading-increment", "Heading levels go up one at a time", []string{"headings"}, headingIncrement},
		{"MD004", "ul-style", "The same bullet for all lists", []string{"bullet", "ul"}, ulStyle},
		{"MD005", "list-indent", "Items of a list level are indented alike", []string{"bullet", "ul", "indentation"}, listIndent},
		{"MD009", "no-trailing-spaces", "No spaces at the ends of lines", []string{"whitespace"}, trailingSpaces},
		{"MD010", "no-hard-tabs", "No tab characters", []string{"whitespace", "hard_tab"}, hardTabs},
		{"MD011", "no-reversed-links", "Links not written (text)[link]", []string{"links"}, reversedLinks},
		{"MD012", "no-multiple-blanks", "No blank lines in a row", []string{"whitespace", "blank_lines"}, multipleBlanks},
		{"MD013", "line-length", "Lines no longer than 80 characters", []string{"line_length"}, lineLength},
		{"MD018", "no-missing-space-atx", "A space after the # of a heading", []string{"headings", "atx", "spaces"}, missingSpaceATX},
		{"MD019", "no-multiple-space-atx", "One space after the # of a heading", []string{"headings", "atx", "spaces"}, multipleSpaceATX},
		{"MD022", "blanks-around-headings", "Blank lines around headings", []string{"headings", "blank_lines"}, blanksAroundHeadings},
		{"MD023", "heading-start-left", "Headings start at the beginning of the line", []string{"headings", "spaces"}, headingStartLeft},
		{"MD024", "no-duplicate-heading", "No two headings alike", []string{"headings"}, duplicateHeading},
		{"MD025", "single-title", "One top-level heading", []string{"headings"}, singleTitle},
		{"MD026", "no-trailing-punctuation", "No punctuation at the end of headings", []string{"headings"}, trailingPunctuation},
		{"MD027", "no-multiple-space-blockquote", "One space after the > of a quote", []string{"blockquote", "whitespace", "indentation"}, multipleSpaceBlockquote},
		{"MD031", "blanks-around-fences", "Blank lines around code blocks", []string{"code", "blank_lines"}, blanksAroundFences},
		{"MD034", "no-bare-urls", "Web and mail addresses written as links", []string{"links", "url"}, bareURLs},
		{"MD037", "no-space-in-emphasis", "No spaces inside ** ** and __ __", []string{"whitespace", "emphasis"}, spaceInEmphasis},
		{"MD039", "no-space-in-links", "No spaces inside the [text] of links", []string{"whitespace", "links"}, spaceInLinks},
		{"MD040", "fenced-code-language", "Code blocks name their language", []string{"code", "language"}, fenceLanguage},
		{"MD041", "first-line-heading", "The note starts with a top-level heading", []string{"headings"}, firstLineHeading},
		{"MD042", "no-empty-links", "Links go somewhere", []string{"links"}, emptyLinks},
		{"MD045", "no-alt-text", "Images have alt text", []string{"accessibility", "images"}, noAltText},
		{"MD047", "single-trailing-newline", "The note ends with a line break", []string{"blank_lines"}, trailingNewline},
		{"MD052", "reference-links-images", "References are defined", []string{"images", "links"}, referenceLinks},
		{"MD053", "link-image-reference-definitions", "Reference definitions are used", []string{"images", "links"}, referenceDefinitions},
		{"MD056", "table-column-count", "Table rows have as many cells as the table has columns", []string{"table"}, tableColumnCount},
		{"MD058", "blanks-around-tables", "Blank lines around tables", []string{"table"}, blanksAroundTables},
	}
}

// isText is whether a line is Markdown text, not code, front matter or a
// comment.
func (d *doc) isText(i int) bool { return d.lines[i].kind == text }

// blankAt is whether line i is blank, or before the note's first line or
// after its last (which count as blank).
func (d *doc) blankAt(i int) bool {
	if i < d.frontEnd || i >= len(d.lines) {
		return true
	}
	return d.lines[i].kind == blank
}

func headingIncrement(c *ctx) {
	prev := 0
	for _, h := range c.d.headings {
		if prev > 0 && h.level > prev+1 {
			msg := fmt.Sprintf("Heading level %d after a level %d heading, skipping level %d", h.level, prev, prev+1)
			if h.setext {
				c.report(h.line, 0, len(c.d.lines[h.line].raw), msg, nil)
			} else {
				ind := h.hashes - h.level
				c.report(h.line, ind, h.hashes, msg,
					&edit{h.line, ind, h.hashes, strings.Repeat("#", prev+1), fmt.Sprintf("Make it level %d", prev+1)})
			}
		}
		prev = h.level
	}
}

func ulStyle(c *ctx) {
	want := ""
	switch c.stringParam("style", "consistent") {
	case "asterisk":
		want = "*"
	case "dash":
		want = "-"
	case "plus":
		want = "+"
	case "consistent":
	default:
		return
	}
	for _, it := range c.d.items {
		if it.ordered {
			continue
		}
		if want == "" {
			want = it.marker
			continue
		}
		if it.marker != want {
			msg := fmt.Sprintf("Bullet %s where the lists use %s", it.marker, want)
			c.report(it.line, it.at, it.end, msg, &edit{it.line, it.at, it.end, want, "Use " + want})
		}
	}
}

func listIndent(c *ctx) {
	d := c.d
	var stack []item
	prevLine := -1
	same := func(a, b item) bool {
		return a.indent == b.indent || (a.ordered && b.ordered && a.endCol == b.endCol)
	}
	for _, it := range d.items {
		// A list ends at a line that is not in it.
		for j := prevLine + 1; j < it.line && prevLine >= 0; j++ {
			l := d.lines[j]
			if (l.kind == text && !l.inList) || ((l.kind == fence || l.kind == code) && !l.inList) {
				stack = nil
				break
			}
		}
		for _, h := range d.headings {
			if h.line > prevLine && h.line < it.line && !h.inList {
				stack = nil
			}
		}
		prevLine = it.line
		var popped *item
		for len(stack) > 0 && stack[len(stack)-1].indent > it.indent && !same(stack[len(stack)-1], it) {
			p := stack[len(stack)-1]
			popped = &p
			stack = stack[:len(stack)-1]
		}
		switch {
		case len(stack) > 0 && same(stack[len(stack)-1], it):
		case popped != nil:
			// Between a level and the one below it: meant for the one below.
			raw := d.lines[it.line].raw
			_, b := indentOf(raw)
			msg := fmt.Sprintf("Indented %d where the other items at this level are indented %d", it.indent, popped.indent)
			c.report(it.line, 0, it.end, msg,
				&edit{it.line, 0, b, strings.Repeat(" ", popped.indent), fmt.Sprintf("Indent by %d", popped.indent)})
			stack = append(stack, *popped)
		default:
			stack = append(stack, it)
		}
	}
}

func trailingSpaces(c *ctx) {
	br := c.intParam("br_spaces", 2)
	if br < 2 {
		br = 0
	}
	strict := c.boolParam("strict", false)
	for i, l := range c.d.lines {
		if l.kind != text && l.kind != blank {
			continue
		}
		t := strings.TrimRight(l.raw, " ")
		n := len(l.raw) - len(t)
		if n == 0 {
			continue
		}
		if l.kind == text && !strict && br > 0 && n == br {
			// A line break.
			continue
		}
		c.report(i, len(t), len(l.raw), "Spaces at the end of the line", &edit{i, len(t), len(l.raw), "", "Remove them"})
	}
}

func hardTabs(c *ctx) {
	inCode := c.boolParam("code_blocks", true)
	n := c.intParam("spaces_per_tab", 1)
	for i, l := range c.d.lines {
		if l.kind == front || l.kind == math || ((l.kind == code || l.kind == fence) && !inCode) {
			continue
		}
		for j := 0; j < len(l.raw); j++ {
			if l.raw[j] != '\t' {
				continue
			}
			k := j
			for k < len(l.raw) && l.raw[k] == '\t' {
				k++
			}
			c.report(i, j, k, "A tab character", &edit{i, j, k, strings.Repeat(" ", (k-j)*n), "Use spaces"})
			j = k
		}
	}
}

var reversedLink = regexp.MustCompile(`(^|[^\\])\(([^()\n]+)\)\[([^\]^@'"][^\]]*)\]`)

func reversedLinks(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		for _, m := range reversedLink.FindAllStringSubmatchIndex(l.masked, -1) {
			if m[1] < len(l.masked) && l.masked[m[1]] == '(' {
				continue
			}
			start := m[2] + len(l.masked[m[2]:m[3]])
			txt, href := l.raw[m[4]:m[5]], l.raw[m[6]:m[7]]
			c.report(i, start, m[1], "Link written the wrong way round: (text)[link]",
				&edit{i, start, m[1], "[" + txt + "](" + href + ")", "Write it [text](link)"})
		}
	}
}

func multipleBlanks(c *ctx) {
	maximum := c.intParam("maximum", 1)
	run := 0
	for i, l := range c.d.lines {
		if l.kind != blank || i < c.d.frontEnd {
			run = 0
			continue
		}
		run++
		if run > maximum && i < len(c.d.lines)-1 {
			msg := "Blank lines in a row"
			c.report(i, 0, len(l.raw), msg, &edit{i, 0, len(l.raw) + 1, "", "Remove the line"})
		}
	}
}

func lineLength(c *ctx) {
	limit := c.intParam("line_length", 80)
	headingLimit := c.intParam("heading_line_length", limit)
	codeLimit := c.intParam("code_block_line_length", limit)
	inCode := c.boolParam("code_blocks", true)
	inTables := c.boolParam("tables", true)
	inHeadings := c.boolParam("headings", true)
	strict := c.boolParam("strict", false)
	headings := map[int]bool{}
	for _, h := range c.d.headings {
		headings[h.line] = true
	}
	tableRows := map[int]bool{}
	for _, t := range c.d.tables {
		for j := t.header; j <= t.last; j++ {
			tableRows[j] = true
		}
	}
	for i, l := range c.d.lines {
		lim := limit
		switch {
		case l.kind == code || l.kind == fence:
			if !inCode {
				continue
			}
			lim = codeLimit
		case l.kind != text:
			continue
		case headings[i]:
			if !inHeadings {
				continue
			}
			lim = headingLimit
		case tableRows[i] && !inTables:
			continue
		case refDefinition.MatchString(l.raw):
			continue
		}
		if runeLen(l.raw) <= lim {
			continue
		}
		at := 0
		for n := 0; n < lim; n++ {
			_, size := utf8.DecodeRuneInString(l.raw[at:])
			at += size
		}
		if !strict && !strings.ContainsAny(l.raw[at:], " \t") {
			// Nothing to wrap: a long address at the end.
			continue
		}
		c.report(i, at, len(l.raw), fmt.Sprintf("Line of %d characters, longer than %d", runeLen(l.raw), lim), nil)
	}
}

func missingSpaceATX(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text || l.inList || !atxNoSpace.MatchString(l.masked) {
			continue
		}
		t := strings.TrimLeft(l.masked, " ")
		if strings.HasPrefix(t, "#!") {
			continue
		}
		// #tags, not a heading.
		tags := true
		for _, f := range strings.Fields(t) {
			if !strings.HasPrefix(f, "#") {
				tags = false
				break
			}
		}
		if tags {
			continue
		}
		ind := len(l.masked) - len(t)
		end := ind + len(t) - len(strings.TrimLeft(t, "#"))
		c.report(i, ind, end+1, "No space after the # of the heading", &edit{i, end, end, " ", "Add a space"})
	}
}

func multipleSpaceATX(c *ctx) {
	for _, h := range c.d.headings {
		if h.setext || h.textAt-h.hashes < 2 {
			continue
		}
		raw := c.d.lines[h.line].raw
		if h.textAt >= len(raw) {
			continue
		}
		c.report(h.line, h.hashes, h.textAt, "More than one space after the # of the heading",
			&edit{h.line, h.hashes, h.textAt, " ", "Leave one space"})
	}
}

// linesParam is a number of lines for a heading level: one number for all,
// or a list by level.
func (c *ctx) linesParam(name string, level, def int) int {
	v := c.param(name)
	if v == nil {
		return def
	}
	if v.Kind == yaml.SequenceNode {
		if level-1 < len(v.Content) {
			if n, err := strconv.Atoi(v.Content[level-1].Value); err == nil {
				return n
			}
		}
		return def
	}
	if n, err := strconv.Atoi(v.Value); err == nil {
		return n
	}
	return def
}

func blanksAroundHeadings(c *ctx) {
	d := c.d
	for _, h := range d.headings {
		above := c.linesParam("lines_above", h.level, 1)
		below := c.linesParam("lines_below", h.level, 1)
		raw := d.lines[h.line].raw
		if above > 0 && h.line > d.frontEnd {
			n := 0
			for j := h.line - 1; j >= d.frontEnd && d.lines[j].kind == blank; j-- {
				n++
			}
			if n < above && h.line-n > d.frontEnd {
				c.report(h.line, 0, len(raw), "Heading without a blank line above it",
					&edit{h.line, 0, 0, strings.Repeat("\n", above-n), "Add a blank line"})
			}
		}
		if below > 0 && h.last+1 < len(d.lines) {
			n := 0
			for j := h.last + 1; j < len(d.lines) && d.lines[j].kind == blank; j++ {
				n++
			}
			if n < below && h.last+1+n < len(d.lines) {
				last := d.lines[h.last].raw
				c.report(h.line, 0, len(raw), "Heading without a blank line below it",
					&edit{h.last, len(last), len(last), strings.Repeat("\n", below-n), "Add a blank line"})
			}
		}
	}
}

func headingStartLeft(c *ctx) {
	for _, h := range c.d.headings {
		if h.inList {
			continue
		}
		raw := c.d.lines[h.line].raw
		_, b := indentOf(raw)
		if b == 0 {
			continue
		}
		c.report(h.line, 0, b, "Heading indented", &edit{h.line, 0, b, "", "Remove the indentation"})
	}
}

func duplicateHeading(c *ctx) {
	siblings := c.boolParam("siblings_only", false)
	seen := map[int]map[string]int{}
	for _, h := range c.d.headings {
		key := 0
		if siblings {
			key = h.level
			for k := range seen {
				if k > h.level {
					delete(seen, k)
				}
			}
		}
		if seen[key] == nil {
			seen[key] = map[string]int{}
		}
		if first, ok := seen[key][h.text]; ok {
			c.report(h.line, 0, len(c.d.lines[h.line].raw), fmt.Sprintf("Same heading as on line %d", first+1), nil)
			continue
		}
		seen[key][h.text] = h.line
	}
}

// frontTitle is whether the front matter has a title, as the parameter
// front_matter_title finds it.
func (c *ctx) frontTitle() bool {
	re := c.stringParam("front_matter_title", `^\s*"?title"?\s*[:=]`)
	if re == "" {
		return false
	}
	pat, err := regexp.Compile(re)
	if err != nil {
		return c.d.frontTitle
	}
	for i := 1; i < c.d.frontEnd-1; i++ {
		if pat.MatchString(c.d.lines[i].raw) {
			return true
		}
	}
	return false
}

// firstContent is the first line after the front matter that is not
// blank or a comment, or -1.
func (d *doc) firstContent() int {
	for i := d.frontEnd; i < len(d.lines); i++ {
		l := d.lines[i]
		if l.kind == blank || l.kind == comment || (l.kind == text && strings.TrimSpace(l.masked) == "" && strings.Contains(l.raw, "<!--")) {
			continue
		}
		if l.kind == text && strings.HasPrefix(strings.TrimSpace(l.raw), "<!--") {
			continue
		}
		return i
	}
	return -1
}

func singleTitle(c *ctx) {
	level := c.intParam("level", 1)
	titled := c.frontTitle()
	first := c.d.firstContent()
	if !titled {
		for _, h := range c.d.headings {
			if h.line == first && h.level == level {
				titled = true
			}
		}
		if !titled {
			return
		}
	}
	for _, h := range c.d.headings {
		if h.level != level || (h.line == first && !c.frontTitle()) {
			continue
		}
		msg := "A second top-level heading"
		if c.frontTitle() {
			msg = "A top-level heading where the front matter has the title"
		}
		c.report(h.line, 0, len(c.d.lines[h.line].raw), msg, nil)
	}
}

var entity = regexp.MustCompile(`&(?:#\d+|#[xX][0-9a-fA-F]+|[A-Za-z][A-Za-z0-9]*);$`)

func trailingPunctuation(c *ctx) {
	punct := c.stringParam("punctuation", ".,;:!。，；：！")
	if punct == "" {
		return
	}
	for _, h := range c.d.headings {
		raw := c.d.lines[h.line].raw
		t := strings.TrimRight(h.text, " \t")
		if t == "" || entity.MatchString(t) {
			continue
		}
		r, size := utf8.DecodeLastRuneInString(t)
		if !strings.ContainsRune(punct, r) {
			continue
		}
		at := strings.LastIndex(raw, t) + len(t) - size
		if at < 0 {
			continue
		}
		c.report(h.line, at, at+size, fmt.Sprintf("Heading ending in %c", r), &edit{h.line, at, at + size, "", "Remove it"})
	}
}

func multipleSpaceBlockquote(c *ctx) {
	inList := c.boolParam("list_items", true)
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		s := l.raw
		j := 0
		for j < len(s) && j < 3 && s[j] == ' ' {
			j++
		}
		if j >= len(s) || s[j] != '>' {
			continue
		}
		for j < len(s) && s[j] == '>' {
			k := j + 1
			for k < len(s) && s[k] == ' ' {
				k++
			}
			if k < len(s) && s[k] == '>' {
				j = k
				continue
			}
			if k-j-1 > 1 && k < len(s) && (inList || !listItem.MatchString(s[k:])) {
				c.report(i, j+1, k, "More than one space after the > of the quote", &edit{i, j + 1, k, " ", "Leave one space"})
			}
			break
		}
	}
}

func blanksAroundFences(c *ctx) {
	d := c.d
	inList := c.boolParam("list_items", true)
	for i, l := range d.lines {
		if l.kind != fence || (!inList && l.inList) {
			continue
		}
		if l.opens && !d.blankAt(i-1) {
			c.report(i, 0, len(l.raw), "Code block without a blank line above it", &edit{i, 0, 0, "\n", "Add a blank line"})
		}
		if !l.opens && i+1 < len(d.lines) && !d.blankAt(i+1) {
			c.report(i, 0, len(l.raw), "Code block without a blank line below it",
				&edit{i, len(l.raw), len(l.raw), "\n", "Add a blank line"})
		}
	}
}

var (
	bareURL       = regexp.MustCompile(`(?:https?|ftp)://[^\s<>"'` + "`" + `]+|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}`)
	notBare       = regexp.MustCompile(`<[^>\s]+>|<[A-Za-z/][^>]*>|\[[^\[\]]*\]\([^()]*\)|\]\([^()]*\)`)
	refDefinition = regexp.MustCompile(`^ {0,3}\[((?:[^\[\]\\]|\\.)+)\]:`)
)

func bareURLs(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		s := l.masked
		if m := refDefinition.FindStringIndex(s); m != nil {
			continue
		}
		b := []byte(s)
		for _, m := range notBare.FindAllIndex(b, -1) {
			for k := m[0]; k < m[1]; k++ {
				b[k] = ' '
			}
		}
		for _, m := range bareURL.FindAllIndex(b, -1) {
			start, end := m[0], m[1]
			// Not the punctuation after it, nor a ) it does not open.
			for end > start && strings.ContainsRune(".,:;!?*_~'\"", rune(b[end-1])) {
				end--
			}
			if b[end-1] == ')' && strings.Count(string(b[start:end]), "(") < strings.Count(string(b[start:end]), ")") {
				end--
			}
			if start > 0 && (b[start-1] == '@' || b[start-1] == '/') {
				continue
			}
			c.report(i, start, end, "Address not written as a link",
				&edit{i, start, end, "<" + l.raw[start:end] + ">", "Put it in < >"})
		}
	}
}

func spaceInEmphasis(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		s := l.masked
		for _, mark := range []string{"**", "__"} {
			var at []int
			for j := 0; j+1 < len(s); j++ {
				if s[j:j+2] != mark {
					continue
				}
				run := 2
				for j+run < len(s) && s[j+run] == mark[0] {
					run++
				}
				if run == 2 && (j == 0 || s[j-1] != mark[0]) && (j == 0 || s[j-1] != '\\') {
					at = append(at, j)
				}
				j += run - 1
			}
			for k := 0; k+1 < len(at); k += 2 {
				a, b := at[k], at[k+1]
				inner := l.raw[a+2 : b]
				t := strings.TrimSpace(inner)
				// Not between words: bold from the line before ending
				// and another starting (end** and **start).
				if t == "" || t == inner || (a > 0 && isWordByte(s[a-1])) || (b+2 < len(s) && isWordByte(s[b+2])) {
					continue
				}
				c.report(i, a, b+2, fmt.Sprintf("Spaces inside %s %s, so it is not bold", mark, mark),
					&edit{i, a + 2, b, t, "Remove the spaces"})
			}
		}
	}
}

func isWordByte(b byte) bool {
	return b >= 0x80 || b == '_' || (b >= '0' && b <= '9') || (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z')
}

var linkText = regexp.MustCompile(`(^|[^!\]\\])\[([^\[\]]*)\]\(`)

func spaceInLinks(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		for _, m := range linkText.FindAllStringSubmatchIndex(l.masked, -1) {
			inner := l.raw[m[4]:m[5]]
			t := strings.TrimSpace(inner)
			if t == "" || t == inner {
				continue
			}
			c.report(i, m[4]-1, m[5]+1, "Spaces inside the [text] of the link", &edit{i, m[4], m[5], t, "Remove the spaces"})
		}
	}
}

func fenceLanguage(c *ctx) {
	allowed := c.listParam("allowed_languages", nil)
	for i, l := range c.d.lines {
		if l.kind != fence || !l.opens {
			continue
		}
		t := strings.TrimLeft(l.raw, " \t")
		info := strings.TrimSpace(t[len(l.fenceMark):])
		lang := strings.Trim(strings.Fields(info + " x")[0], "{}.")
		if info == "" {
			c.report(i, 0, len(l.raw), "Code block without a language", nil)
		} else if len(allowed) > 0 && !contains(allowed, lang) {
			c.report(i, 0, len(l.raw), fmt.Sprintf("Code block in %s, which is not one of the allowed languages", lang), nil)
		}
	}
}

func contains(list []string, s string) bool {
	for _, e := range list {
		if e == s {
			return true
		}
	}
	return false
}

func firstLineHeading(c *ctx) {
	level := c.intParam("level", 1)
	if c.frontTitle() {
		return
	}
	first := c.d.firstContent()
	if first < 0 {
		return
	}
	for _, h := range c.d.headings {
		if h.line == first && h.level == level {
			return
		}
	}
	if t := strings.ToLower(strings.TrimSpace(c.d.lines[first].raw)); strings.HasPrefix(t, fmt.Sprintf("<h%d", level)) {
		return
	}
	c.report(first, 0, len(c.d.lines[first].raw), "The note does not start with a top-level heading", nil)
}

var emptyLink = regexp.MustCompile(`(^|[^!\\])\[([^\[\]]+)\]\(\s*(#?|<>)\s*\)`)

func emptyLinks(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		for _, m := range emptyLink.FindAllStringSubmatchIndex(l.masked, -1) {
			c.report(i, m[4]-1, m[1], "Link that goes nowhere", nil)
		}
	}
}

var (
	noAlt   = regexp.MustCompile(`!\[\s*\][(\[]`)
	imgTag  = regexp.MustCompile(`(?i)<img\b[^>]*>`)
	altAttr = regexp.MustCompile(`(?i)\salt\s*=`)
)

func noAltText(c *ctx) {
	for i, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		for _, m := range noAlt.FindAllStringIndex(l.masked, -1) {
			c.report(i, m[0], m[1]-1, "Image without alt text", nil)
		}
		for _, m := range imgTag.FindAllStringIndex(l.masked, -1) {
			if !altAttr.MatchString(l.masked[m[0]:m[1]]) {
				c.report(i, m[0], m[1], "Image without alt text", nil)
			}
		}
	}
}

func trailingNewline(c *ctx) {
	if c.src == "" || strings.HasSuffix(c.src, "\n") {
		return
	}
	last := len(c.d.lines) - 1
	raw := c.d.lines[last].raw
	c.report(last, len(raw), len(raw), "The note does not end with a line break",
		&edit{last, len(raw), len(raw), "\n", "Add one"})
}

// label is a reference label as matched: lower case, spaces collapsed.
func label(s string) string { return strings.ToLower(strings.Join(strings.Fields(s), " ")) }

var (
	fullRef    = regexp.MustCompile(`(^|[^\]\\])(!?)\[((?:[^\[\]\\]|\\.)*)\]\[((?:[^\[\]\\]|\\.)*)\]`)
	anyBracket = regexp.MustCompile(`\[((?:[^\[\]\\]|\\.)+)\]`)
)

// definitions are the note's reference definitions: the first line of
// each label, and the lines that define one again.
func (d *doc) definitions() (first map[string]int, again []int) {
	first = map[string]int{}
	for i, l := range d.lines {
		if l.kind != text {
			continue
		}
		m := refDefinition.FindStringSubmatch(l.masked)
		if m == nil || strings.HasPrefix(m[1], "^") {
			continue
		}
		k := label(m[1])
		if _, ok := first[k]; ok {
			again = append(again, i)
			continue
		}
		first[k] = i
	}
	return first, again
}

func referenceLinks(c *ctx) {
	defs, _ := c.d.definitions()
	ignored := map[string]bool{}
	for _, l := range c.listParam("ignored_labels", []string{"x"}) {
		ignored[label(l)] = true
	}
	for i, l := range c.d.lines {
		if l.kind != text || refDefinition.MatchString(l.masked) {
			continue
		}
		for _, m := range fullRef.FindAllStringSubmatchIndex(l.masked, -1) {
			ref, start, end := l.raw[m[8]:m[9]], m[8]-1, m[9]+1
			if ref == "" {
				// Collapsed: [label][].
				ref, start = l.raw[m[6]:m[7]], m[6]-1
			}
			k := label(ref)
			if k == "" || strings.HasPrefix(k, "^") || strings.HasPrefix(k, "@") || ignored[k] {
				continue
			}
			if _, ok := defs[k]; !ok {
				c.report(i, start, end, fmt.Sprintf("No definition of the reference [%s]", ref), nil)
			}
		}
	}
}

func referenceDefinitions(c *ctx) {
	defs, again := c.d.definitions()
	ignored := map[string]bool{}
	for _, l := range c.listParam("ignored_definitions", []string{"//"}) {
		ignored[label(l)] = true
	}
	used := map[string]bool{}
	for _, l := range c.d.lines {
		if l.kind != text {
			continue
		}
		s := l.masked
		if m := refDefinition.FindStringIndex(s); m != nil {
			s = s[m[1]:]
		}
		for _, m := range anyBracket.FindAllStringSubmatch(s, -1) {
			used[label(m[1])] = true
		}
	}
	for k, i := range defs {
		if used[k] || ignored[k] {
			continue
		}
		raw := c.d.lines[i].raw
		c.report(i, 0, len(raw), "Reference defined but not used", &edit{i, 0, len(raw) + 1, "", "Remove the definition"})
	}
	for _, i := range again {
		k := label(refDefinition.FindStringSubmatch(c.d.lines[i].masked)[1])
		if ignored[k] {
			continue
		}
		raw := c.d.lines[i].raw
		c.report(i, 0, len(raw), fmt.Sprintf("Reference defined again; first on line %d", defs[k]+1),
			&edit{i, 0, len(raw) + 1, "", "Remove this definition"})
	}
}

func tableColumnCount(c *ctx) {
	for _, t := range c.d.tables {
		for j := t.header; j <= t.last; j++ {
			if j == t.delimiter {
				continue
			}
			n := len(cells(c.d.lines[j].raw))
			if n == t.columns {
				continue
			}
			what := "cells"
			if n == 1 {
				what = "cell"
			}
			c.report(j, 0, len(c.d.lines[j].raw), fmt.Sprintf("Row of %d %s in a table of %d columns", n, what, t.columns), nil)
		}
	}
}

func blanksAroundTables(c *ctx) {
	d := c.d
	for _, t := range d.tables {
		if !d.blankAt(t.header - 1) {
			raw := d.lines[t.header].raw
			c.report(t.header, 0, len(raw), "Table without a blank line above it", &edit{t.header, 0, 0, "\n", "Add a blank line"})
		}
		if t.last+1 < len(d.lines) && !d.blankAt(t.last+1) {
			raw := d.lines[t.last].raw
			c.report(t.last, 0, len(raw), "Table without a blank line below it",
				&edit{t.last, len(raw), len(raw), "\n", "Add a blank line"})
		}
	}
}
