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

// RenameTag renames the tag from, and the tags below it, to to in the front
// matter list under key of a note. An empty to removes the tag instead. It
// returns the new text and whether it changed.
func RenameTag(raw, key, from, to string) (string, bool) {
	doc := Parse(raw)
	var out []string
	seen := map[string]bool{}
	changed := false
	for _, t := range doc.Tags(key) {
		if TagMatches(t, from) {
			if to == "" {
				t = ""
			} else {
				t = to + t[len(from):]
			}
			changed = true
		}
		if t == "" || seen[strings.ToLower(t)] {
			continue
		}
		seen[strings.ToLower(t)] = true
		out = append(out, t)
	}
	if !changed {
		return raw, false
	}
	doc.SetTags(key, out)
	return doc.String(), true
}
