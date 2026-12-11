package notes

import (
	"github.com/kvth/githeft/internal/merge"
)

// Merge merges two edits of a note. Both sides nearly always changed the
// modified date, which would make every concurrent edit a conflict, so both
// get the later of the two dates before the lines are merged.
func Merge(base, ours, theirs string) (string, bool) {
	ours, theirs = AlignModified(ours, theirs, "modified")
	return merge.Lines(base, ours, theirs)
}

// AlignModified gives two versions of a note the later of their modified
// dates (front matter key, "" for "modified"), so that comparing them shows
// only real differences.
func AlignModified(ours, theirs, key string) (string, string) {
	key = or(key, "modified")
	o, t := Parse(ours), Parse(theirs)
	ov, ook := o.Get(key)
	tv, tok := t.Get(key)
	if ook && tok && ov != tv {
		ot, _, ok1 := ParseTime(ov)
		tt, _, ok2 := ParseTime(tv)
		if ok1 && ok2 {
			later := ov
			if tt.After(ot) {
				later = tv
			}
			o.Set(key, later)
			t.Set(key, later)
			return o.String(), t.String()
		}
	}
	return ours, theirs
}
