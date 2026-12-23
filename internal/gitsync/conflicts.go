package gitsync

import (
	"errors"
	"io"
	"strings"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// BaseTrailer starts the line that names, in the message of the commit that
// adds a conflict copy, the blob both edits started from. Copies a merge
// makes need none: the merged commits have that version in common.
const BaseTrailer = "Conflict-Base: "

// FindVersion looks through the last commits for a version of file that
// match accepts and returns the hash of its blob.
func (r *Repo) FindVersion(file string, match func([]byte) bool) (string, bool) {
	defer r.lock()()
	head, err := r.repo.Head()
	if err != nil {
		return "", false
	}
	iter, err := r.repo.Log(&git.LogOptions{From: head.Hash()})
	if err != nil {
		return "", false
	}
	seen := map[plumbing.Hash]bool{}
	n, found := 0, ""
	_ = iter.ForEach(func(c *object.Commit) error {
		if n++; n > 200 {
			return io.EOF
		}
		f, err := c.File(file)
		if err != nil || seen[f.Hash] {
			return nil
		}
		seen[f.Hash] = true
		if data, err := r.blob(f.Hash); err == nil && match(data) {
			found = f.Hash.String()
			return io.EOF
		}
		return nil
	})
	return found, found != ""
}

// ConflictBase returns the version of note that it and its conflict copy
// were both edited from. It goes back to the commit that added the copy:
// the base is the blob its message names (BaseTrailer), or for a merge the
// note in the commit both merged sides have in common. ok is false when
// that cannot be told, such as for copies of older versions of the app;
// base is empty when the note did not exist there.
func (r *Repo) ConflictBase(copyPath, note string) (base []byte, ok bool) {
	defer r.lock()()
	head, err := r.repo.Head()
	if err != nil {
		return nil, false
	}
	c, err := r.repo.CommitObject(head.Hash())
	if err != nil || !hasFile(c, copyPath) {
		return nil, false
	}
	// The commit that added the copy has it, but none of its parents.
	queue, seen := []*object.Commit{c}, map[plumbing.Hash]bool{c.Hash: true}
	for len(queue) > 0 && len(seen) < 2000 {
		c, queue = queue[0], queue[1:]
		var with []*object.Commit
		_ = c.Parents().ForEach(func(p *object.Commit) error {
			if hasFile(p, copyPath) {
				with = append(with, p)
			}
			return nil
		})
		if len(with) == 0 {
			return r.baseAt(c, note)
		}
		for _, p := range with {
			if !seen[p.Hash] {
				seen[p.Hash] = true
				queue = append(queue, p)
			}
		}
	}
	return nil, false
}

// baseAt reads the base of a conflict copy from the commit that added it.
func (r *Repo) baseAt(c *object.Commit, note string) ([]byte, bool) {
	for _, l := range strings.Split(c.Message, "\n") {
		if h, ok := strings.CutPrefix(strings.TrimSpace(l), BaseTrailer); ok {
			data, err := r.blob(plumbing.NewHash(strings.TrimSpace(h)))
			return data, err == nil
		}
	}
	if c.NumParents() != 2 {
		return nil, false
	}
	ours, err1 := c.Parent(0)
	theirs, err2 := c.Parent(1)
	if err1 != nil || err2 != nil {
		return nil, false
	}
	bases, err := ours.MergeBase(theirs)
	if err != nil {
		return nil, false
	}
	if len(bases) == 0 {
		return nil, true // no history in common
	}
	f, err := bases[0].File(note)
	if errors.Is(err, object.ErrFileNotFound) {
		return nil, true
	} else if err != nil {
		return nil, false
	}
	data, err := r.blob(f.Hash)
	return data, err == nil
}

func hasFile(c *object.Commit, p string) bool {
	t, err := c.Tree()
	if err != nil {
		return false
	}
	_, err = t.FindEntry(p)
	return err == nil
}
