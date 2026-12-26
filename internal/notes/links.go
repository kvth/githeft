package notes

import (
	"regexp"
	"slices"
	"strings"
)

// Link is a link to a file of the notebook as written in a note: the
// target of a [[wiki link]] (without #heading and |alias) or the href of a
// Markdown link, image or reference definition.
type Link struct {
	// Wiki is true for [[target]] and ![[target]].
	Wiki bool
	// Target as written; hrefs keep their #fragment and URL escapes.
	Target string
	// Angle is true for a Markdown href written as <href>.
	Angle bool
}

var (
	wikiAny = regexp.MustCompile(`\[\[([^\[\]\n]+)\]\]`)
	refDef  = regexp.MustCompile(`^ {0,3}\[[^\]\n]+\]:[ \t]*`)
)

// ReplaceLinks calls fn for every link in text outside code blocks and code
// spans and puts the target fn returns in its place; fn returns false to
// leave a link as it is. It reports whether anything changed.
func ReplaceLinks(text string, fn func(Link) (string, bool)) (string, bool) {
	lines := strings.SplitAfter(text, "\n")
	changed := false
	forLines(lines, func(i int, line string) {
		if l, ok := replaceInLine(line, fn); ok {
			lines[i] = l
			changed = true
		}
	})
	if !changed {
		return text, false
	}
	return strings.Join(lines, ""), true
}

// forLines calls fn for the lines (with or without their line ends) that
// are outside fenced code blocks.
func forLines(lines []string, fn func(i int, line string)) {
	fence := ""
	for i, line := range lines {
		trimmed := strings.TrimLeft(line, " ")
		if len(line)-len(trimmed) < 4 {
			if f := fenceOf(trimmed); f != "" {
				if fence == "" {
					fence = f
					continue
				}
				if f[0] == fence[0] && len(f) >= len(fence) && strings.TrimSpace(trimmed[len(f):]) == "" {
					fence = ""
					continue
				}
			}
		}
		if fence != "" {
			continue
		}
		fn(i, line)
	}
}

// LinkAt is a link found in a note, where it is.
type LinkAt struct {
	Link
	// Line counts from 0; Start and End are the byte offsets in the line of
	// the destination: the target and its #fragment, without |alias.
	Line, Start, End int
	// Fragment is what follows the #, as written; Target is empty for a
	// link to a heading of the note itself ([[#Heading]], [x](#heading)).
	Fragment string
	// Embed is true for ![[target]] and images.
	Embed bool
}

// FindLinks lists the links in text outside code blocks and code spans:
// [[wiki links]] and ![[embeds]], Markdown links and images and reference
// definitions, web links too.
func FindLinks(text string) []LinkAt {
	var out []LinkAt
	forLines(strings.Split(text, "\n"), func(i int, line string) {
		found := linksInLine(line)
		slices.SortStableFunc(found, func(a, b LinkAt) int { return a.Start - b.Start })
		for _, f := range found {
			f.Line = i
			out = append(out, f)
		}
	})
	return out
}

// linksInLine finds the links of one line, the wiki links first. For
// Markdown links Target is the whole href, its #fragment included.
func linksInLine(line string) []LinkAt {
	masked := maskCode(line)
	var found []LinkAt

	for _, m := range wikiAny.FindAllStringSubmatchIndex(masked, -1) {
		inner := line[m[2]:m[3]]
		// The target ends at the alias (| or \| in tables) or the heading.
		end := len(inner)
		if i := strings.IndexByte(inner, '|'); i >= 0 {
			end = i
			if i > 0 && inner[i-1] == '\\' {
				end = i - 1
			}
		}
		dest := inner[:end]
		target, fragment := dest, ""
		if i := strings.IndexByte(dest, '#'); i >= 0 {
			target, fragment = dest[:i], strings.TrimSpace(dest[i+1:])
		}
		lead := len(target) - len(strings.TrimLeft(target, " "))
		target = strings.TrimSpace(target)
		start := m[2] + lead
		destEnd := m[2] + len(strings.TrimRight(dest, " "))
		if target == "" && fragment == "" {
			continue
		}
		found = append(found, LinkAt{
			Link:     Link{Wiki: true, Target: target},
			Start:    start,
			End:      max(destEnd, start+len(target)),
			Fragment: fragment,
			Embed:    m[0] > 0 && masked[m[0]-1] == '!',
		})
	}

	href := func(at int, embed bool) {
		start, end, angle := hrefAt(masked, at)
		if start < 0 || end <= start {
			return
		}
		target, fragment := line[start:end], ""
		if i := strings.IndexByte(target, '#'); i >= 0 {
			fragment = target[i+1:]
		}
		found = append(found, LinkAt{Link: Link{Target: target, Angle: angle}, Start: start, End: end, Fragment: fragment, Embed: embed})
	}
	if m := refDef.FindStringIndex(masked); m != nil {
		href(m[1], false)
	}
	for i := 0; ; {
		j := strings.Index(masked[i:], "](")
		if j < 0 {
			break
		}
		// An image when the [ that opens it follows a !.
		embed := false
		if open := strings.LastIndexByte(masked[:i+j], '['); open > 0 && masked[open-1] == '!' {
			embed = true
		}
		href(i+j+2, embed)
		i += j + 2
	}
	return found
}

// fenceOf returns the ``` or ~~~ (or longer) that opens or closes a code
// block at the start of line, or "".
func fenceOf(line string) string {
	if len(line) < 3 || (line[0] != '`' && line[0] != '~') {
		return ""
	}
	n := 0
	for n < len(line) && line[n] == line[0] {
		n++
	}
	if n < 3 {
		return ""
	}
	return line[:n]
}

type span struct {
	start, end int
	repl       string
}

func replaceInLine(line string, fn func(Link) (string, bool)) (string, bool) {
	var spans []span
	for _, f := range linksInLine(line) {
		if f.Wiki {
			if f.Target == "" {
				continue
			}
			if repl, ok := fn(f.Link); ok && repl != f.Target {
				spans = append(spans, span{f.Start, f.Start + len(f.Target), repl})
			}
			continue
		}
		target := line[f.Start:f.End]
		if repl, ok := fn(f.Link); ok && repl != target {
			spans = append(spans, span{f.Start, f.End, repl})
		}
	}
	if len(spans) == 0 {
		return line, false
	}
	slices.SortFunc(spans, func(a, b span) int { return a.start - b.start })
	var b strings.Builder
	last := 0
	for _, s := range spans {
		if s.start < last {
			continue
		}
		b.WriteString(line[last:s.start])
		b.WriteString(s.repl)
		last = s.end
	}
	b.WriteString(line[last:])
	return b.String(), true
}

// hrefAt finds the link destination that starts at i (after "](" or a
// reference label's colon): its bounds without angle brackets, or -1 when
// what follows is no destination.
func hrefAt(s string, i int) (start, end int, angle bool) {
	for i < len(s) && (s[i] == ' ' || s[i] == '\t') {
		i++
	}
	if i >= len(s) {
		return -1, -1, false
	}
	if s[i] == '<' {
		j := strings.IndexAny(s[i+1:], ">\n")
		if j < 0 || s[i+1+j] != '>' {
			return -1, -1, false
		}
		return i + 1, i + 1 + j, true
	}
	depth := 0
	j := i
	for ; j < len(s); j++ {
		c := s[j]
		if c == '\\' && j+1 < len(s) {
			j++
			continue
		}
		if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
			break
		}
		if c == '(' {
			depth++
		} else if c == ')' {
			if depth == 0 {
				break
			}
			depth--
		}
	}
	// A destination is followed by a title, the closing parenthesis or the
	// end of a reference definition.
	rest := strings.TrimLeft(s[j:], " \t")
	if rest != "" && rest[0] != ')' && rest[0] != '"' && rest[0] != '\'' && rest[0] != '(' && rest[0] != '\n' && rest[0] != '\r' {
		return -1, -1, false
	}
	return i, j, false
}

// maskCode replaces code spans in line with spaces, keeping its length.
func maskCode(line string) string {
	if !strings.Contains(line, "`") {
		return line
	}
	b := []byte(line)
	for i := 0; i < len(b); {
		if b[i] != '`' {
			i++
			continue
		}
		n := 0
		for i+n < len(b) && b[i+n] == '`' {
			n++
		}
		// The span ends at the next run of exactly n backticks.
		closeAt := -1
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
				closeAt = j
				break
			}
			j += m
		}
		if closeAt < 0 {
			i += n
			continue
		}
		for k := i; k < closeAt+n; k++ {
			b[k] = ' '
		}
		i = closeAt + n
	}
	return string(b)
}
