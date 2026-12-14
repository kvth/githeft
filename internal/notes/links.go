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
		if l, ok := replaceInLine(line, fn); ok {
			lines[i] = l
			changed = true
		}
	}
	if !changed {
		return text, false
	}
	return strings.Join(lines, ""), true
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
	masked := maskCode(line)
	var spans []span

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
		if i := strings.IndexByte(inner[:end], '#'); i >= 0 {
			end = i
		}
		target := inner[:end]
		lead := len(target) - len(strings.TrimLeft(target, " "))
		target = strings.TrimSpace(target)
		if target == "" {
			continue
		}
		if repl, ok := fn(Link{Wiki: true, Target: target}); ok && repl != target {
			start := m[2] + lead
			spans = append(spans, span{start, start + len(target), repl})
		}
	}

	href := func(at int) {
		start, end, angle := hrefAt(masked, at)
		if start < 0 || end <= start {
			return
		}
		target := line[start:end]
		if repl, ok := fn(Link{Target: target, Angle: angle}); ok && repl != target {
			spans = append(spans, span{start, end, repl})
		}
	}
	if m := refDef.FindStringIndex(masked); m != nil {
		href(m[1])
	}
	for i := 0; ; {
		j := strings.Index(masked[i:], "](")
		if j < 0 {
			break
		}
		href(i + j + 2)
		i += j + 2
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
