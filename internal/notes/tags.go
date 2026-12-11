package notes

import (
	"strings"
)

// TagMatches reports whether tag is name or below it (name/sub), ignoring
// case.
func TagMatches(tag, name string) bool {
	t, n := strings.ToLower(tag), strings.ToLower(name)
	return t == n || strings.HasPrefix(t, n+"/")
}

// RenameTag renames the tag from, and the tags below it, to to in a note:
// in the front matter list under key and as #tags in the text outside code
// blocks. An empty to removes the tag instead; #tags in the text then
// become the plain words. It returns the new text and whether it changed.
func RenameTag(raw, key, from, to string) (string, bool) {
	rename := func(t string) string {
		if to == "" {
			return ""
		}
		return to + t[len(from):]
	}
	doc := Parse(raw)
	if tags := doc.Tags(key); len(tags) > 0 {
		var out []string
		seen := map[string]bool{}
		changed := false
		for _, t := range tags {
			if TagMatches(t, from) {
				t = rename(t)
				changed = true
			}
			if t == "" || seen[strings.ToLower(t)] {
				continue
			}
			seen[strings.ToLower(t)] = true
			out = append(out, t)
		}
		if changed {
			doc.SetTags(key, out)
		}
	}

	lines := strings.SplitAfter(doc.Body, "\n")
	inCode := false
	for i, l := range lines {
		if strings.HasPrefix(strings.TrimSpace(l), "```") {
			inCode = !inCode
			continue
		}
		if inCode {
			continue
		}
		lines[i] = inlineTag.ReplaceAllStringFunc(l, func(m string) string {
			hash := strings.IndexByte(m, '#')
			t := m[hash+1:]
			if !TagMatches(t, from) {
				return m
			}
			if to == "" {
				return m[:hash] + t
			}
			return m[:hash+1] + rename(t)
		})
	}
	doc.Body = strings.Join(lines, "")
	text := doc.String()
	return text, text != raw
}
