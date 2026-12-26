package gitsync

import (
	"context"
	"errors"
	"fmt"
	"strings"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/config"
	"github.com/go-git/go-git/v5/plumbing"
)

// ErrMirrorDiverged is returned when another remote has commits the branch
// does not have, so pushing to it would lose them.
var ErrMirrorDiverged = errors.New("it has commits this notebook does not have, so it is no copy of it; nothing was pushed")

// PushTo pushes the branch to another remote, a copy kept as a backup,
// without fetching from it. It returns the commit that is there now.
func (r *Repo) PushTo(ctx context.Context, remote Remote) (string, error) {
	defer r.lock()()
	ref := plumbing.NewBranchReferenceName(r.Branch())
	head, err := r.repo.Reference(ref, true)
	if err != nil {
		// Nothing committed yet.
		return "", nil
	}
	auth, err := remote.Auth.method(remote.URL, r.Hosts)
	if err != nil {
		return "", err
	}
	rem := git.NewRemote(r.repo.Storer, &config.RemoteConfig{Name: "githeft-mirror", URLs: []string{remote.URL}})
	err = rem.PushContext(ctx, &git.PushOptions{
		RemoteName: "githeft-mirror",
		Auth:       auth,
		RefSpecs:   []config.RefSpec{config.RefSpec(ref.String() + ":" + ref.String())},
	})
	switch {
	case err == nil, errors.Is(err, git.NoErrAlreadyUpToDate):
		return head.Hash().String(), nil
	case strings.Contains(err.Error(), "non-fast-forward"), strings.Contains(err.Error(), "fetch first"),
		strings.Contains(err.Error(), "rejected"):
		return "", ErrMirrorDiverged
	default:
		return "", fmt.Errorf("push: %w", explainAuth(err, remote.Auth))
	}
}

// HeadHash is the latest commit of the branch; "" before the first one.
func (r *Repo) HeadHash() string {
	defer r.lock()()
	if ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(r.Branch()), true); err == nil {
		return ref.Hash().String()
	}
	return ""
}
