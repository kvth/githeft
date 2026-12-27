package gitsync

import (
	"context"
	"fmt"
	"sort"
	"strings"

	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// version finds the commit of a version: a commit's hash, also shortened,
// a branch here or on the remote, or "" for the latest commit of the
// branch, even while an older one is checked out.
func (r *Repo) version(rev string) (*object.Commit, error) {
	rev = strings.TrimSpace(rev)
	if rev == "" {
		ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(r.Branch()), true)
		if err != nil {
			return nil, fmt.Errorf("%w: no commits yet", ErrNoCommit)
		}
		return r.repo.CommitObject(ref.Hash())
	}
	if _, err := r.repo.Reference(plumbing.NewBranchReferenceName(rev), true); err != nil {
		// A branch only on the remote.
		if ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, rev), true); err == nil {
			return r.repo.CommitObject(ref.Hash())
		}
	}
	h, err := r.repo.ResolveRevision(plumbing.Revision(rev))
	if err != nil {
		return nil, fmt.Errorf("%w: %q", ErrNoCommit, rev)
	}
	return r.repo.CommitObject(*h)
}

// Version describes the commit of a version, as for Compare.
func (r *Repo) Version(rev string) (CommitInfo, error) {
	defer r.lock()()
	c, err := r.version(rev)
	if err != nil {
		return CommitInfo{}, err
	}
	return r.described(c), nil
}

// Compare lists the files that differ between two versions (see version),
// sorted by path, renames and moves found, with the commits they are.
func (r *Repo) Compare(from, to string) (CommitInfo, CommitInfo, []Change, error) {
	defer r.lock()()
	a, err := r.version(from)
	if err != nil {
		return CommitInfo{}, CommitInfo{}, nil, err
	}
	b, err := r.version(to)
	if err != nil {
		return CommitInfo{}, CommitInfo{}, nil, err
	}
	chs, err := r.diffCommits(a, b)
	if err != nil {
		return CommitInfo{}, CommitInfo{}, nil, err
	}
	var out []Change
	for _, ch := range chs {
		d, err := describeChange(ch)
		if err != nil {
			return CommitInfo{}, CommitInfo{}, nil, err
		}
		out = append(out, d)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Path < out[j].Path })
	return r.described(a), r.described(b), out, nil
}

// Between lists the commits only from has and only to has (see version),
// newest first, at most limit each; more tells there are others.
func (r *Repo) Between(from, to string, limit int) (onlyFrom, onlyTo []CommitInfo, moreFrom, moreTo bool, err error) {
	defer r.lock()()
	a, err := r.version(from)
	if err != nil {
		return nil, nil, false, false, err
	}
	b, err := r.version(to)
	if err != nil {
		return nil, nil, false, false, err
	}
	var remote map[plumbing.Hash]bool
	complete := true
	if r.RemoteURL() != "" {
		remote, complete = r.onRemote()
	}
	list := func(has, not plumbing.Hash) ([]CommitInfo, bool, error) {
		commits, more := r.only(has, not, limit)
		var out []CommitInfo
		for _, c := range commits {
			info := describe(c)
			info.Local = remote != nil && complete && !remote[c.Hash]
			if !r.cutOff(c) {
				if err := r.count(&info, c, ""); err != nil {
					return nil, false, err
				}
			}
			out = append(out, info)
		}
		return out, more, nil
	}
	if onlyFrom, moreFrom, err = list(a.Hash, b.Hash); err != nil {
		return nil, nil, false, false, err
	}
	onlyTo, moreTo, err = list(b.Hash, a.Hash)
	return onlyFrom, onlyTo, moreFrom, moreTo, err
}

// CompareFile compares a file between two versions line by line; oldPath
// is its path in from when it was renamed or moved between them.
func (r *Repo) CompareFile(from, to, file, oldPath string, whole bool) (Change, []Line, error) {
	defer r.lock()()
	a, err := r.version(from)
	if err != nil {
		return Change{}, nil, err
	}
	b, err := r.version(to)
	if err != nil {
		return Change{}, nil, err
	}
	if oldPath == "" {
		oldPath = file
	}
	before, errBefore := a.File(oldPath)
	after, errAfter := b.File(file)
	if errBefore != nil && errAfter != nil {
		return Change{}, nil, fmt.Errorf("%s: %w", file, ErrNotChanged)
	}
	d := Change{Path: file, Kind: Modified}
	var beforeText, afterText string
	if errBefore == nil {
		d.from = before.Hash
		if beforeText, err = before.Contents(); err != nil {
			return d, nil, err
		}
	} else {
		d.Kind = Added
	}
	if errAfter == nil {
		d.to = after.Hash
		if afterText, err = after.Contents(); err != nil {
			return d, nil, err
		}
	} else {
		d.Kind = Deleted
	}
	if d.Kind == Modified && oldPath != file {
		d.Kind, d.OldPath = Renamed, oldPath
	}
	if !text([]byte(beforeText)) || !text([]byte(afterText)) {
		d.Binary = true
		return d, nil, nil
	}
	lines := diffLines(beforeText, afterText, whole)
	for _, l := range diffLines(beforeText, afterText, true) {
		switch l.Kind {
		case Add:
			d.Additions++
		case Remove:
			d.Deletions++
		}
	}
	return d, lines, nil
}

func (r *Repo) diffCommits(a, b *object.Commit) (object.Changes, error) {
	ta, err := a.Tree()
	if err != nil {
		return nil, err
	}
	tb, err := b.Tree()
	if err != nil {
		return nil, err
	}
	opts := *object.DefaultDiffTreeOptions
	opts.RenameScore = 50
	return object.DiffTreeWithOptions(context.Background(), ta, tb, &opts)
}

// described is describe with whether the commit is only here.
func (r *Repo) described(c *object.Commit) CommitInfo {
	info := describe(c)
	if r.RemoteURL() != "" {
		remote, complete := r.onRemote()
		info.Local = complete && !remote[c.Hash]
	}
	return info
}
