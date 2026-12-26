package gitsync

import (
	"context"
	"errors"
	"io"
	"strings"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// HistoryMatch is a commit where a text came into a file or went out of
// it: the times it is there changed.
type HistoryMatch struct {
	Commit CommitInfo
	// Path is the file in the commit, or before it when deleted.
	Path string
	// Before and After count the text in the file.
	Before, After int
	// Line is a line with the text: from after the commit when it came in,
	// else from before.
	Line string
}

// maxSearched is the most file content Search reads in one file.
const maxSearched = 2 << 20

// Search finds the commits where query, ignoring case, came into files or
// went out of them, newest first; with file set, in that file only,
// following its renames. It goes through commits from the offset'th on
// and stops after limit matches or scan commits; next is the offset to go
// on from, and more tells whether there are older commits.
func (r *Repo) Search(query, file string, offset, limit, scan int) (matches []HistoryMatch, next int, more bool, err error) {
	defer r.lock()()
	needle := strings.ToLower(query)
	if needle == "" {
		return nil, offset, false, nil
	}
	ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(r.Branch()), true)
	if errors.Is(err, plumbing.ErrReferenceNotFound) {
		return nil, offset, false, nil
	} else if err != nil {
		return nil, offset, false, err
	}
	iter, err := r.repo.Log(&git.LogOptions{From: ref.Hash(), Order: git.LogOrderCommitterTime})
	if err != nil {
		return nil, offset, false, err
	}
	var remote map[plumbing.Hash]bool
	complete := true
	if r.RemoteURL() != "" {
		remote, complete = r.onRemote()
	}
	n, name := 0, file
	err = iter.ForEach(func(c *object.Commit) error {
		path := name
		if file != "" {
			changed, before, err := r.touches(c, name)
			if err != nil {
				return err
			}
			if before != "" {
				name = before
			}
			if !changed {
				n++
				return nil
			}
		}
		if n++; n <= offset {
			return nil
		}
		if len(matches) >= limit || n-offset > scan {
			more = true
			n--
			return io.EOF
		}
		found, err := r.searchCommit(c, needle, path)
		if err != nil {
			return err
		}
		for _, m := range found {
			m.Commit = describe(c)
			m.Commit.Local = remote != nil && complete && !remote[c.Hash]
			matches = append(matches, m)
		}
		return nil
	})
	if errors.Is(err, io.EOF) {
		err = nil
	}
	return matches, n, more, err
}

// searchCommit counts needle in the files c changed, or only in file.
func (r *Repo) searchCommit(c *object.Commit, needle, file string) ([]HistoryMatch, error) {
	tree, err := c.Tree()
	if err != nil {
		return nil, err
	}
	var parentTree *object.Tree
	if len(c.ParentHashes) > 0 {
		parent, err := r.repo.CommitObject(c.ParentHashes[0])
		if err != nil {
			return nil, err
		}
		if parentTree, err = parent.Tree(); err != nil {
			return nil, err
		}
	}
	chs, err := object.DiffTreeWithOptions(context.Background(), parentTree, tree, nil)
	if err != nil {
		return nil, err
	}
	var out []HistoryMatch
	for _, ch := range chs {
		path := ch.To.Name
		if path == "" {
			path = ch.From.Name
		}
		if file != "" && ch.To.Name != file && ch.From.Name != file {
			continue
		}
		before, beforeLine := r.countIn(ch.From.TreeEntry.Hash, ch.From.Name, needle)
		after, afterLine := r.countIn(ch.To.TreeEntry.Hash, ch.To.Name, needle)
		if before == after {
			continue
		}
		line := afterLine
		if after < before {
			line = beforeLine
		}
		out = append(out, HistoryMatch{Path: path, Before: before, After: after, Line: line})
	}
	return out, nil
}

// countIn counts needle in a blob of text, and returns the first line with
// it; nothing for no blob, binary or large files.
func (r *Repo) countIn(h plumbing.Hash, name string, needle string) (int, string) {
	if name == "" || h.IsZero() {
		return 0, ""
	}
	b, err := r.repo.BlobObject(h)
	if err != nil || b.Size > maxSearched {
		return 0, ""
	}
	data, err := r.blob(h)
	if err != nil || !text(data) {
		return 0, ""
	}
	lower := strings.ToLower(string(data))
	count := strings.Count(lower, needle)
	if count == 0 {
		return 0, ""
	}
	// Lowering may change byte lengths but never the lines.
	number := strings.Count(lower[:strings.Index(lower, needle)], "\n")
	line := strings.TrimSpace(strings.SplitN(string(data), "\n", number+2)[number])
	if runes := []rune(line); len(runes) > 200 {
		line = string(runes[:200]) + "…"
	}
	return count, line
}
