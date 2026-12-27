package gitsync

import (
	"fmt"
	"strings"
	"time"

	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// squash makes the commits of the branch that the remote does not have
// one commit: those since the remote's latest commit, the last merge or
// the last commit made by hand, whichever is newer. The files stay as they are; only the history
// changes, and only where it was never pushed.
func (r *Repo) squash() error {
	local, remote := r.tips()
	if local.IsZero() || remote.IsZero() || local == remote {
		return nil
	}
	only, _ := r.only(local, remote, 5000)
	unpushed := make(map[plumbing.Hash]bool, len(only))
	for _, c := range only {
		unpushed[c.Hash] = true
	}
	var chain []*object.Commit
	for h := local; unpushed[h]; {
		c, err := r.repo.CommitObject(h)
		if err != nil {
			return err
		}
		if len(c.ParentHashes) != 1 || !ByApp(c) {
			break // a merge stays, and so do commits made by hand
		}
		chain = append(chain, c)
		h = c.ParentHashes[0]
	}
	if len(chain) < 2 {
		return nil
	}
	newest, oldest := chain[0], chain[len(chain)-1]
	base := oldest.ParentHashes[0]
	baseCommit, err := r.repo.CommitObject(base)
	if err != nil {
		return err
	}
	ref := plumbing.NewBranchReferenceName(r.Branch())
	if baseCommit.TreeHash == newest.TreeHash {
		// The changes undid each other.
		return r.repo.Storer.SetReference(plumbing.NewHashReference(ref, base))
	}
	changed, err := r.changedFiles(base, newest.Hash)
	if err != nil {
		return err
	}
	c := &object.Commit{
		Author:       newest.Author,
		Committer:    *committer(&object.Signature{Email: newest.Author.Email, When: time.Now()}),
		Message:      squashMessage(chain, changed),
		TreeHash:     newest.TreeHash,
		ParentHashes: []plumbing.Hash{base},
	}
	obj := r.repo.Storer.NewEncodedObject()
	if err := c.Encode(obj); err != nil {
		return err
	}
	h, err := r.repo.Storer.SetEncodedObject(obj)
	if err != nil {
		return err
	}
	return r.repo.Storer.SetReference(plumbing.NewHashReference(ref, h))
}

// squashMessage describes squashed commits (newest first) that changed
// the files changed: the subject as for a commit of them all, the body
// listing what each one said, oldest first.
func squashMessage(chain []*object.Commit, changed []string) string {
	var subjects []string
	counts := map[string]int{}
	for i := len(chain) - 1; i >= 0; i-- {
		subject, _, _ := strings.Cut(strings.TrimSpace(chain[i].Message), "\n")
		subject = strings.TrimSpace(subject)
		if counts[subject] == 0 {
			subjects = append(subjects, subject)
		}
		counts[subject]++
	}
	var b strings.Builder
	switch {
	case len(subjects) == 1:
		b.WriteString(subjects[0])
	case len(changed) == 1:
		fmt.Fprintf(&b, "Changes to %s", changed[0])
	case len(changed) <= 3:
		fmt.Fprintf(&b, "Changes to %s", strings.Join(changed, ", "))
	default:
		fmt.Fprintf(&b, "Changes to %d files", len(changed))
	}
	b.WriteString("\n\n")
	fmt.Fprintf(&b, "%d commits made one:\n", len(chain))
	for _, s := range subjects {
		if n := counts[s]; n > 1 {
			fmt.Fprintf(&b, "- %s (%d times)\n", s, n)
		} else {
			fmt.Fprintf(&b, "- %s\n", s)
		}
	}
	return b.String()
}
