package gitsync

import (
	"io"
	"sort"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// Outlook is what a sync would do: the changes and commits it sends, and
// the commits of the remote, as last fetched, it brings in.
type Outlook struct {
	// Pending lists the files with uncommitted changes, sorted by path,
	// without line counts.
	Pending []Change
	// Outgoing and Incoming list commits newest first, with their counts.
	Outgoing, Incoming []CommitInfo
	// More commits than listed.
	MoreOutgoing, MoreIncoming bool
}

// Outlook tells what a sync would send and bring in, up to limit commits
// each way.
func (r *Repo) Outlook(limit int) (Outlook, error) {
	defer r.lock()()
	var out Outlook
	wt, err := r.repo.Worktree()
	if err != nil {
		return out, err
	}
	status, err := wt.Status()
	if err != nil {
		return out, err
	}
	for p, s := range status {
		if s.Worktree == git.Unmodified && s.Staging == git.Unmodified {
			continue
		}
		kind := Modified
		switch {
		case s.Worktree == git.Deleted || s.Staging == git.Deleted:
			kind = Deleted
		case s.Worktree == git.Untracked || s.Staging == git.Added:
			kind = Added
		}
		out.Pending = append(out.Pending, Change{Path: p, Kind: kind})
	}
	sort.Slice(out.Pending, func(i, j int) bool { return out.Pending[i].Path < out.Pending[j].Path })
	local, remote := r.tips()
	describeAll := func(commits []*object.Commit, isLocal bool) ([]CommitInfo, error) {
		var infos []CommitInfo
		for _, c := range commits {
			info := describe(c)
			info.Local = isLocal
			if err := r.count(&info, c, ""); err != nil {
				return nil, err
			}
			infos = append(infos, info)
		}
		return infos, nil
	}
	outgoing, more := r.only(local, remote, limit)
	out.MoreOutgoing = more
	if out.Outgoing, err = describeAll(outgoing, r.RemoteURL() != ""); err != nil {
		return out, err
	}
	incoming, more := r.only(remote, local, limit)
	out.MoreIncoming = more
	if out.Incoming, err = describeAll(incoming, false); err != nil {
		return out, err
	}
	return out, nil
}

// Behind counts the commits of the remote branch, as last fetched, that
// are not here yet.
func (r *Repo) Behind() int {
	defer r.lock()()
	local, remote := r.tips()
	commits, _ := r.only(remote, local, 1000)
	return len(commits)
}

// tips returns the latest commits of the branch here and on the remote, as
// last fetched; the zero hash for one that has none.
func (r *Repo) tips() (local, remote plumbing.Hash) {
	if ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(r.Branch()), true); err == nil {
		local = ref.Hash()
	}
	if ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, r.Branch()), true); err == nil {
		remote = ref.Hash()
	}
	return local, remote
}

// only lists the commits from has that not does not have, newest first, up
// to limit; more tells whether there are others.
func (r *Repo) only(has, not plumbing.Hash, limit int) (commits []*object.Commit, more bool) {
	if has.IsZero() || has == not {
		return nil, false
	}
	seen := map[plumbing.Hash]bool{}
	if !not.IsZero() {
		if iter, err := r.repo.Log(&git.LogOptions{From: not}); err == nil {
			iter.ForEach(func(c *object.Commit) error {
				seen[c.Hash] = true
				if len(seen) >= 5000 {
					return io.EOF
				}
				return nil
			})
		}
	}
	iter, err := r.repo.Log(&git.LogOptions{From: has, Order: git.LogOrderCommitterTime})
	if err != nil {
		return nil, false
	}
	iter.ForEach(func(c *object.Commit) error {
		if seen[c.Hash] {
			return io.EOF
		}
		if len(commits) == limit {
			more = true
			return io.EOF
		}
		commits = append(commits, c)
		return nil
	})
	return commits, more
}
