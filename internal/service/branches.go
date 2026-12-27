package service

import (
	"context"
	"errors"
	"slices"
	"strings"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
)

// branchError tells missing branches and refused operations from other
// errors.
func branchError(err error) error {
	switch {
	case errors.Is(err, gitsync.ErrNoBranch):
		return connect.NewError(connect.CodeNotFound, err)
	case errors.Is(err, gitsync.ErrCurrentBranch), errors.Is(err, gitsync.ErrDetached), errors.Is(err, gitsync.ErrDefaultBranch):
		return connect.NewError(connect.CodeFailedPrecondition, err)
	case errors.Is(err, gitsync.ErrBranchExists):
		return connect.NewError(connect.CodeAlreadyExists, err)
	}
	return err
}

func (s *Service) ListBranches(ctx context.Context, req *connect.Request[v1.ListBranchesRequest]) (*connect.Response[v1.ListBranchesResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	res := &v1.ListBranchesResponse{}
	if req.Msg.Fetch && nb.Remote != nil {
		if err := s.fetch(ctx, nb, b); err != nil {
			res.FetchError = gitError(err).Error()
		}
	}
	branches, err := b.repo.Branches()
	if err != nil {
		return nil, err
	}
	for _, br := range branches {
		p := &v1.Branch{
			Name:    br.Name,
			Current: br.Current,
			Local:   br.Local,
			Remote:  br.Remote,
			Ahead:   int32(br.Ahead),
			Behind:  int32(br.Behind),
		}
		if br.Tip != nil {
			p.Tip = commitToProto(*br.Tip, nb)
		}
		res.Branches = append(res.Branches, p)
	}
	return ok(res)
}

func (s *Service) fetch(ctx context.Context, nb config.Notebook, b *book) error {
	remote, err := s.remote(nb.Remote)
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(ctx, 2*time.Minute)
	defer cancel()
	return b.repo.Fetch(ctx, remote)
}

func (s *Service) SwitchBranch(ctx context.Context, req *connect.Request[v1.SwitchBranchRequest]) (*connect.Response[v1.SwitchBranchResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	name := strings.TrimSpace(m.Name)
	changed, err := s.switchBranch(ctx, nb, b, name, m.CreateMissing)
	if err != nil {
		return nil, err
	}
	s.mu.Lock()
	if stored, ok := s.cfg.Find(nb.ID); ok && stored.Remote != nil && stored.Remote.Branch != name {
		stored.Remote.Branch = name
		err = s.saveConfig()
	}
	s.mu.Unlock()
	if err != nil {
		return nil, err
	}
	nb, _, _ = s.notebook(nb.ID)
	return ok(&v1.SwitchBranchResponse{Paths: changed, Status: b.fill(b.currentStatus(), nb)})
}

// switchBranch checks out the branch name. Before creating a branch that is
// not here, the remote is asked for it, so a branch someone else made is
// followed instead of started anew.
func (s *Service) switchBranch(ctx context.Context, nb config.Notebook, b *book, name string, create bool) ([]string, error) {
	if err := gitsync.ValidBranch(name); err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	if create && nb.Remote != nil {
		branches, err := b.repo.Branches()
		if err != nil {
			return nil, err
		}
		if !slices.ContainsFunc(branches, func(br gitsync.Branch) bool { return br.Name == name }) {
			if err := s.fetch(ctx, nb, b); err != nil {
				return nil, gitError(err)
			}
		}
	}
	changed, err := b.repo.SwitchBranch(name, create, signature(nb))
	if err != nil {
		return nil, branchError(err)
	}
	b.cache.reset()
	return changed, nil
}

func (s *Service) MergeBranch(ctx context.Context, req *connect.Request[v1.MergeBranchRequest]) (*connect.Response[v1.MergeBranchResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	res, err := b.repo.MergeBranch(strings.TrimSpace(req.Msg.Name), signature(nb))
	if err != nil {
		return nil, branchError(err)
	}
	return ok(&v1.MergeBranchResponse{
		ChangedPaths: res.Changed,
		Conflicts:    res.Conflicts,
		Status:       b.fill(b.currentStatus(), nb),
	})
}

func (s *Service) RenameBranch(ctx context.Context, req *connect.Request[v1.RenameBranchRequest]) (*connect.Response[v1.RenameBranchResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	name, newName := strings.TrimSpace(m.Name), strings.TrimSpace(m.NewName)
	if err := gitsync.ValidBranch(newName); err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}
	var remote *gitsync.Remote
	if m.Remote && nb.Remote != nil {
		r, err := s.remote(nb.Remote)
		if err != nil {
			return nil, err
		}
		remote = &r
		// The remote's branches as they are now: the new name may be taken
		// there, and the branch gets its latest commits.
		if err := s.fetch(ctx, nb, b); err != nil {
			return nil, gitError(err)
		}
	}
	current := name == b.repo.Branch()
	ctx, cancel := context.WithTimeout(ctx, 2*time.Minute)
	defer cancel()
	if err := b.repo.RenameBranch(ctx, name, newName, remote); err != nil {
		if errors.Is(err, gitsync.ErrNoBranch) || errors.Is(err, gitsync.ErrBranchExists) || errors.Is(err, gitsync.ErrDefaultBranch) {
			return nil, branchError(err)
		}
		return nil, gitError(err)
	}
	if current {
		s.mu.Lock()
		if stored, ok := s.cfg.Find(nb.ID); ok && stored.Remote != nil {
			stored.Remote.Branch = newName
			err = s.saveConfig()
		}
		s.mu.Unlock()
		if err != nil {
			return nil, err
		}
		nb, _, _ = s.notebook(nb.ID)
	}
	return ok(&v1.RenameBranchResponse{Status: b.fill(b.currentStatus(), nb)})
}

func (s *Service) DeleteBranch(ctx context.Context, req *connect.Request[v1.DeleteBranchRequest]) (*connect.Response[v1.DeleteBranchResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	var remote *gitsync.Remote
	if m.Remote {
		if nb.Remote == nil {
			return nil, invalid("the notebook has no remote")
		}
		r, err := s.remote(nb.Remote)
		if err != nil {
			return nil, err
		}
		remote = &r
	}
	ctx, cancel := context.WithTimeout(ctx, 2*time.Minute)
	defer cancel()
	if err := b.repo.DeleteBranch(ctx, strings.TrimSpace(m.Name), remote); err != nil {
		if !errors.Is(err, gitsync.ErrNoBranch) && !errors.Is(err, gitsync.ErrCurrentBranch) {
			return nil, gitError(err)
		}
		return nil, branchError(err)
	}
	return ok(&v1.DeleteBranchResponse{})
}
