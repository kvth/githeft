package notes

import (
	"regexp"
	"strconv"
	"strings"
	"unicode"
)

var (
	atxHeading  = regexp.MustCompile(`^ {0,3}(#{1,6})[ \t]+(.*?)[ \t#]*$`)
	headingAttr = regexp.MustCompile(`\s*\{([^{}]*)\}\s*$`)
	headingMark = regexp.MustCompile(`[*_` + "`" + `~=]|\[\[|\]\]`)
	blockID     = regexp.MustCompile(`(?:^|\s)\^([A-Za-z0-9-]+)\s*$`)
)

// Slug is a heading's id as the preview gives it: lower case, without
// punctuation, spaces as dashes.
func Slug(text string) string {
	var b strings.Builder
	for _, r := range strings.ToLower(strings.TrimSpace(text)) {
		switch {
		case unicode.IsSpace(r):
			b.WriteByte('-')
		case unicode.IsLetter(r) || unicode.IsNumber(r) || r == '_' || r == '-':
			b.WriteRune(r)
		}
	}
	return b.String()
}

// Anchors are what a #fragment of a link to the note can be: the ids of
// its headings (their own {#id} or from their text, -1, -2 for repeats),
// the slugs of their texts, and block ids (^id at the end of a line).
func Anchors(text string) map[string]bool {
	anchors := map[string]bool{}
	used := map[string]int{}
	for _, line := range strings.Split(text, "\n") {
		if m := blockID.FindStringSubmatch(line); m != nil {
			anchors["^"+m[1]] = true
		}
	}
	forLines(strings.Split(text, "\n"), func(_ int, line string) {
		m := atxHeading.FindStringSubmatch(strings.TrimRight(line, "\r"))
		if m == nil {
			return
		}
		heading, own := m[2], ""
		if a := headingAttr.FindStringSubmatchIndex(heading); a != nil {
			for _, f := range strings.Fields(heading[a[2]:a[3]]) {
				if strings.HasPrefix(f, "#") && len(f) > 1 {
					own = f[1:]
				}
			}
			heading = heading[:a[0]]
		}
		title := strings.TrimSpace(headingMark.ReplaceAllString(heading, ""))
		id := own
		if id == "" {
			id = Slug(title)
		}
		n, seen := used[id]
		used[id] = n + 1
		if seen {
			id += "-" + strconv.Itoa(n)
		}
		anchors[id] = true
		anchors[Slug(title)] = true
	})
	return anchors
}

// HasAnchor tells whether a #fragment (as written in a link, maybe URL
// escaped) finds a heading or block of the note with these anchors.
func HasAnchor(anchors map[string]bool, fragment string) bool {
	fragment = strings.TrimSpace(fragment)
	if strings.HasPrefix(fragment, "^") {
		return anchors[fragment]
	}
	if anchors[fragment] {
		return true
	}
	return anchors[Slug(unescapeFragment(fragment))]
}

func unescapeFragment(s string) string {
	if !strings.Contains(s, "%") {
		return s
	}
	var b strings.Builder
	for i := 0; i < len(s); i++ {
		if s[i] == '%' && i+2 < len(s) {
			if v, err := strconv.ParseUint(s[i+1:i+3], 16, 8); err == nil {
				b.WriteByte(byte(v))
				i += 2
				continue
			}
		}
		b.WriteByte(s[i])
	}
	return b.String()
}
