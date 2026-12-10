package gitsync

import (
	"context"
	"errors"
	"fmt"
	"io"
	"sort"
	"strings"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/config"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// ErrNoBranch is returned for branches that are neither here nor on the
// remote; ErrCurrentBranch for deleting or merging the checked out one.
var (
	ErrNoBranch      = errors.New("no such branch")
	ErrCurrentBranch = errors.New("that is the current branch")
)

// Branch is a branch of the notebook, here, on the remote or both.
type Branch struct {
	Name    string
	Current bool
	// Local branches are here; Remote ones on the remote, as of the last
	// fetch.
	Local, Remote bool
	// Tip is the latest commit, the local one when the branch is here. A
	// new branch without commits has none.
	Tip *CommitInfo
	// For branches that are here and on the remote: commits only here, and
	// commits only on the remote.
	Ahead, Behind int
}

// ValidBranch checks that name can be a branch.
func ValidBranch(name string) error {
	ref := plumbing.NewBranchReferenceName(name)
	if name == "" || name == "HEAD" || strings.HasPrefix(name, "-") || ref.Validate() != nil {
		return fmt.Errorf("%q cannot be a branch name", name)
	}
	return nil
}

// Branches lists the branches here and on the remote, sorted by name.
func (r *Repo) Branches() ([]Branch, error) {
	defer r.lock()()
	byName := map[string]*Branch{}
	get := func(name string) *Branch {
		if b := byName[name]; b != nil {
			return b
		}
		b := &Branch{Name: name}
		byName[name] = b
		return b
	}
	refs, err := r.repo.References()
	if err != nil {
		return nil, err
	}
	err = refs.ForEach(func(ref *plumbing.Reference) error {
		switch name := ref.Name(); {
		case ref.Type() != plumbing.HashReference:
		case name.IsBranch():
			get(name.Short()).Local = true
		case name.IsRemote():
			if b, ok := strings.CutPrefix(name.Short(), remoteName+"/"); ok && b != "HEAD" {
				get(b).Remote = true
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	// A new branch has no commits, so no reference yet.
	current := get(r.Branch())
	current.Current, current.Local = true, true

	out := make([]Branch, 0, len(byName))
	for _, b := range byName {
		var local, remote plumbing.Hash
		if ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(b.Name), true); err == nil {
			local = ref.Hash()
		}
		if ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, b.Name), true); err == nil {
			remote = ref.Hash()
		}
		tip := local
		if tip.IsZero() {
			tip = remote
		}
		if c, err := r.repo.CommitObject(tip); err == nil {
			info := describe(c)
			b.Tip = &info
		}
		if !local.IsZero() && !remote.IsZero() && local != remote {
			b.Ahead, b.Behind = r.aheadBehind(local, remote)
		}
		out = append(out, *b)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Name < out[j].Name })
	return out, nil
}

// aheadBehind counts the commits only a has and only b has, looking at the
// latest few thousand of each.
func (r *Repo) aheadBehind(a, b plumbing.Hash) (ahead, behind int) {
	inA, inB := r.reachable(a), r.reachable(b)
	for h := range inA {
		if !inB[h] {
			ahead++
		}
	}
	for h := range inB {
		if !inA[h] {
			behind++
		}
	}
	return ahead, behind
}

func (r *Repo) reachable(from plumbing.Hash) map[plumbing.Hash]bool {
	seen := map[plumbing.Hash]bool{}
	iter, err := r.repo.Log(&git.LogOptions{From: from})
	if err != nil {
		return seen
	}
	iter.ForEach(func(c *object.Commit) error {
		seen[c.Hash] = true
		if len(seen) >= 5000 {
			return io.EOF
		}
		return nil
	})
	return seen
}

// Fetch updates the remote's branches as seen here, without changing the
// notebook.
func (r *Repo) Fetch(ctx context.Context, remote Remote) error {
	defer r.lock()()
	auth, err := remote.Auth.method(remote.URL, r.Hosts)
	if err != nil {
		return err
	}
	return r.fetch(ctx, auth, remote.Auth)
}

// SwitchBranch makes the working tree show another branch. Changes are
// committed to the current branch first, and a checked out older commit is
// left. A branch that is only on the remote gets a local branch that
// follows it; with create, a branch that is nowhere yet starts at the
// current commit. It returns the files that changed.
func (r *Repo) SwitchBranch(name string, create bool, author Signature) ([]string, error) {
	if err := ValidBranch(name); err != nil {
		return nil, err
	}
	defer r.lock()()
	if err := r.checkoutBranch(); err != nil {
		return nil, err
	}
	if _, err := r.commitAll("", author); err != nil {
		return nil, fmt.Errorf("commit: %w", err)
	}
	if name == r.Branch() {
		return nil, nil
	}
	ref := plumbing.NewBranchReferenceName(name)
	var from, to plumbing.Hash
	if head, err := r.repo.Head(); err == nil {
		from = head.Hash()
	}
	if t, err := r.repo.Reference(ref, true); err == nil {
		to = t.Hash()
	} else if t, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, name), true); err == nil {
		to = t.Hash()
		if err := r.repo.Storer.SetReference(plumbing.NewHashReference(ref, to)); err != nil {
			return nil, err
		}
		r.track(name)
	} else if create {
		to = from
		if !to.IsZero() {
			if err := r.repo.Storer.SetReference(plumbing.NewHashReference(ref, to)); err != nil {
				return nil, err
			}
		}
	} else {
		return nil, fmt.Errorf("%s: %w", name, ErrNoBranch)
	}
	if to.IsZero() {
		// Nothing committed yet: the first commit starts the branch.
		return nil, r.repo.Storer.SetReference(plumbing.NewSymbolicReference(plumbing.HEAD, ref))
	}
	if err := r.switchTo(&git.CheckoutOptions{Branch: ref, Force: true}, to); err != nil {
		return nil, err
	}
	return r.changedFiles(from, to)
}

// track records that a local branch follows the remote's, as git does, so
// the command line agrees.
func (r *Repo) track(name string) {
	if _, err := r.repo.Remote(remoteName); err != nil {
		return
	}
	r.repo.CreateBranch(&config.Branch{Name: name, Remote: remoteName, Merge: plumbing.NewBranchReferenceName(name)})
}

// MergeBranch merges another branch into the current one the way a sync
// merges the remote's changes: lines are merged, and changes to the same
// lines keep the current branch's version with the other as a conflict
// copy. The other branch's local version is merged, or the remote's when
// it is not here.
func (r *Repo) MergeBranch(name string, author Signature) (SyncResult, error) {
	var res SyncResult
	defer r.lock()()
	if _, detached := r.detached(); detached {
		return res, ErrDetached
	}
	current := r.Branch()
	if name == current {
		return res, ErrCurrentBranch
	}
	var theirs plumbing.Hash
	if ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(name), true); err == nil {
		theirs = ref.Hash()
	} else if ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, name), true); err == nil {
		theirs = ref.Hash()
	} else {
		return res, fmt.Errorf("%s: %w", name, ErrNoBranch)
	}
	if _, err := r.commitAll("", author); err != nil {
		return res, fmt.Errorf("commit: %w", err)
	}
	_, err := r.integrate(plumbing.NewBranchReferenceName(current), theirs, "Merge branch "+name+" into "+current, author, &res)
	return res, err
}

// DeleteBranch deletes a branch here and, with remote set, on the remote
// too. The current branch cannot be deleted.
func (r *Repo) DeleteBranch(ctx context.Context, name string, remote *Remote) error {
	defer r.lock()()
	if name == r.Branch() {
		return ErrCurrentBranch
	}
	ref := plumbing.NewBranchReferenceName(name)
	remoteRef := plumbing.NewRemoteReferenceName(remoteName, name)
	_, errLocal := r.repo.Reference(ref, false)
	_, errRemote := r.repo.Reference(remoteRef, false)
	if errLocal != nil && (remote == nil || errRemote != nil) {
		return fmt.Errorf("%s: %w", name, ErrNoBranch)
	}
	if remote != nil && errRemote == nil {
		auth, err := remote.Auth.method(remote.URL, r.Hosts)
		if err != nil {
			return err
		}
		err = r.repo.PushContext(ctx, &git.PushOptions{
			RemoteName: remoteName,
			Auth:       auth,
			RefSpecs:   []config.RefSpec{config.RefSpec(":" + ref.String())},
		})
		if err != nil && !errors.Is(err, git.NoErrAlreadyUpToDate) {
			return fmt.Errorf("delete on the remote: %w", explainAuth(err, remote.Auth))
		}
		if err := r.repo.Storer.RemoveReference(remoteRef); err != nil {
			return err
		}
	}
	if errLocal == nil {
		if err := r.repo.Storer.RemoveReference(ref); err != nil {
			return err
		}
		if err := r.repo.DeleteBranch(name); err != nil && !errors.Is(err, git.ErrBranchNotFound) {
			return err
		}
	}
	return nil
}
