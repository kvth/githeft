package gitsync

import (
	"container/heap"
	"context"
	"errors"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// Shallow tells whether the history on this device starts later than the
// remote's, as after cloning only the latest commits.
func (r *Repo) Shallow() bool {
	defer r.lock()()
	return r.shallow()
}

func (r *Repo) shallow() bool {
	s, err := r.repo.Storer.Shallow()
	return err == nil && len(s) > 0
}

// cut tells whether err only says that the history ends where it was cut
// off: a commit whose parents are not on this device.
func (r *Repo) cut(err error) bool {
	return errors.Is(err, plumbing.ErrObjectNotFound) && r.shallow()
}

// parentTree is the tree of c's first parent; nil for a first commit, and
// for the first commit of a cut off history.
func (r *Repo) parentTree(c *object.Commit) (*object.Tree, error) {
	if len(c.ParentHashes) == 0 {
		return nil, nil
	}
	parent, err := r.repo.CommitObject(c.ParentHashes[0])
	if r.cut(err) {
		return nil, nil
	} else if err != nil {
		return nil, err
	}
	return parent.Tree()
}

// cutOff tells whether c is where the history on this device starts
// though it had parents.
func (r *Repo) cutOff(c *object.Commit) bool {
	if len(c.ParentHashes) == 0 {
		return false
	}
	_, err := r.repo.CommitObject(c.ParentHashes[0])
	return r.cut(err)
}

// FetchHistory brings commits older than the history on this device
// starts with: commits more of them, or with 0 all.
func (r *Repo) FetchHistory(ctx context.Context, remote Remote, commits int) error {
	defer r.lock()()
	if !r.shallow() {
		return nil
	}
	depth := 1 << 30
	if commits > 0 {
		// The depth counts from the remote's latest commit.
		have := 0
		if ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, r.Branch()), true); err == nil {
			if iter, err := r.repo.Log(&git.LogOptions{From: ref.Hash()}); err == nil {
				iter.ForEach(func(*object.Commit) error {
					have++
					return nil
				})
			}
		}
		depth = have + commits
	}
	auth, err := remote.Auth.method(remote.URL, r.Hosts)
	if err != nil {
		return err
	}
	err = r.repo.FetchContext(ctx, &git.FetchOptions{RemoteName: remoteName, Auth: auth, Depth: depth, Tags: git.NoTags})
	if err != nil && !errors.Is(err, git.NoErrAlreadyUpToDate) {
		return explainAuth(err, remote.Auth)
	}
	return r.tidyShallow()
}

// tidyShallow keeps only the commits whose parents are still missing in
// the list of where the history is cut off: go-git adds to it, but never
// takes out the commits whose parents came since.
func (r *Repo) tidyShallow() error {
	shallows, err := r.repo.Storer.Shallow()
	if err != nil {
		return err
	}
	var still []plumbing.Hash
	for _, h := range shallows {
		c, err := r.repo.CommitObject(h)
		if err != nil {
			continue
		}
		for _, p := range c.ParentHashes {
			if _, err := r.repo.CommitObject(p); err != nil {
				still = append(still, h)
				break
			}
		}
	}
	if len(still) == len(shallows) {
		return nil
	}
	return r.repo.Storer.SetShallow(still)
}

// walk calls fn for the commits from from, newest first by commit time,
// as git log does, until fn returns an error; io.EOF stops it without one
// for the caller to see. Parents that are not on this device, where a
// shallow history was cut off, are left out.
func (r *Repo) walk(from plumbing.Hash, fn func(*object.Commit) error) error {
	start, err := r.repo.CommitObject(from)
	if err != nil {
		return err
	}
	queue := &byTime{start}
	seen := map[plumbing.Hash]bool{from: true}
	for queue.Len() > 0 {
		c := heap.Pop(queue).(*object.Commit)
		if err := fn(c); err != nil {
			return err
		}
		for _, p := range c.ParentHashes {
			if seen[p] {
				continue
			}
			seen[p] = true
			parent, err := r.repo.CommitObject(p)
			if r.cut(err) {
				continue
			} else if err != nil {
				return err
			}
			heap.Push(queue, parent)
		}
	}
	return nil
}

// byTime is a heap of commits, the newest by commit time first.
type byTime []*object.Commit

func (h byTime) Len() int           { return len(h) }
func (h byTime) Less(i, j int) bool { return h[i].Committer.When.After(h[j].Committer.When) }
func (h byTime) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *byTime) Push(x any)        { *h = append(*h, x.(*object.Commit)) }
func (h *byTime) Pop() any {
	old := *h
	c := old[len(old)-1]
	*h = old[:len(old)-1]
	return c
}
