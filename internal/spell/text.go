package spell

import (
	"regexp"
	"strings"
	"unicode"
	"unicode/utf8"
)

// Word is a word of a text to check, where it is in UTF-16 code units, as
// the app counts.
type Word struct {
	Start, End int
	Text       string
}

var (
	reMask = []*regexp.Regexp{
		regexp.MustCompile(`<!--.*?(-->|$)`),
		regexp.MustCompile(`(?i)\b(?:https?|ftp|file|mailto|tel):[^\s<>()\[\]]+`),
		regexp.MustCompile(`(?i)\bwww\.[^\s<>()\[\]]+`),
		regexp.MustCompile(`[\w.+-]+@[\w-]+(?:\.[\w-]+)+`),
		regexp.MustCompile(`</?[A-Za-z][^<>]*>`),
		regexp.MustCompile(`<[^<>\s]+>`),
		regexp.MustCompile(`\$\$.*?\$\$`),
		regexp.MustCompile(`\$(?:[^\s$\\]|\\.)(?:[^$\\]|\\.)*?\$`),
		regexp.MustCompile(`\]\([^)]*\)?`),
		regexp.MustCompile(`\[\^[^\]]*\]`),
		regexp.MustCompile(`\{[#.:][^{}]*\}`),
		regexp.MustCompile(`(?:^|[\s(])[@#][\p{L}\p{N}_/:.-]+`),
		regexp.MustCompile(`:[a-z0-9_+-]+:`),
		regexp.MustCompile(`&#?\w+;`),
	}
	reRefDef  = regexp.MustCompile(`^ {0,3}\[[^\]]+\]:\s*\S+`)
	reWiki    = regexp.MustCompile(`\[\[([^\]|]*)(\|[^\]]*)?\]\]`)
	reFence   = regexp.MustCompile("^ {0,3}(`{3,}|~{3,})")
	reDivider = regexp.MustCompile(`^\s*(\$\$)\s*$`)
)

// Words finds the words of a Markdown note to check: not in its front
// matter, code, math, web and mail addresses, link targets, HTML tags,
// #tags and @citations. Words with digits, in capitals (like acronyms)
// or with capitals inside (like names in code) are left out, and so are
// single letters.
func Words(text string) []Word {
	var out []Word
	lines := strings.SplitAfter(text, "\n")
	u16 := 0 // where the line starts, in UTF-16
	inFront := len(lines) > 0 && strings.TrimRight(lines[0], "\r\n") == "---"
	fence, inMath := "", false
	for li, line := range lines {
		start := u16
		u16 += utf16Len(line)
		trimmed := strings.TrimRight(line, "\r\n")
		if inFront {
			if li > 0 && (trimmed == "---" || trimmed == "...") {
				inFront = false
			}
			continue
		}
		if m := reFence.FindStringSubmatch(trimmed); m != nil {
			switch {
			case fence == "":
				fence = m[1]
				continue
			case m[1][0] == fence[0] && len(m[1]) >= len(fence) && strings.TrimSpace(trimmed[len(m[0]):]) == "":
				fence = ""
				continue
			}
		}
		if fence != "" {
			continue
		}
		if reDivider.MatchString(trimmed) {
			inMath = !inMath
			continue
		}
		if inMath {
			continue
		}
		out = append(out, lineWords(trimmed, start)...)
	}
	return out
}

// lineWords finds the words of one line, which starts at start.
func lineWords(line string, start int) []Word {
	b := []byte(maskCode(line))
	blank := func(i, j int) {
		for k := i; k < j; k++ {
			b[k] = ' '
		}
	}
	if m := reRefDef.FindIndex(b); m != nil {
		blank(m[0], m[1])
	}
	for _, m := range reWiki.FindAllSubmatchIndex(b, -1) {
		// The alias is text; the target is no word.
		blank(m[2], m[3])
	}
	for _, re := range reMask {
		for _, m := range re.FindAllIndex(b, -1) {
			blank(m[0], m[1])
		}
	}
	masked := string(b)
	var out []Word
	i := 0
	for i < len(masked) {
		r, size := utf8.DecodeRuneInString(masked[i:])
		if !isWordRune(r) {
			i += size
			continue
		}
		j := i + size
		for j < len(masked) {
			r, size := utf8.DecodeRuneInString(masked[j:])
			if isWordRune(r) {
				j += size
				continue
			}
			// ' and - inside a word: don't, well-known.
			if r == '\'' || r == '’' || r == '-' {
				if next, _ := utf8.DecodeRuneInString(masked[j+size:]); isLetter(next) {
					j += size
					continue
				}
			}
			break
		}
		w := line[i:j]
		if keep(w) {
			s := start + utf16Len(line[:i])
			out = append(out, Word{Start: s, End: s + utf16Len(w), Text: w})
		}
		i = j
	}
	return out
}

func isLetter(r rune) bool { return unicode.IsLetter(r) || unicode.Is(unicode.M, r) }

func isWordRune(r rune) bool { return isLetter(r) || unicode.IsDigit(r) || r == '_' }

// keep tells the words worth checking: those with a part between
// hyphens that is.
func keep(w string) bool {
	for _, part := range strings.Split(w, "-") {
		if keepPart(part) {
			return true
		}
	}
	return false
}

func keepPart(w string) bool {
	n, upper, lower := 0, 0, 0
	innerUpper := false
	for i, r := range w {
		n++
		switch {
		case unicode.IsDigit(r) || r == '_':
			return false
		case unicode.IsUpper(r):
			upper++
			if i > 0 && lower > 0 {
				innerUpper = true
			}
		case unicode.IsLower(r):
			lower++
		}
	}
	return n > 1 && lower > 0 && !innerUpper && !(upper > 1 && lower == 0)
}

// maskCode puts spaces in place of code spans, keeping the length.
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

func utf16Len(s string) int {
	n := 0
	for _, r := range s {
		if r >= 0x10000 {
			n += 2
		} else {
			n++
		}
	}
	return n
}
