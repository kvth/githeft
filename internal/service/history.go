package service

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/hosting"
)

// writable is notebook for calls that change notes, which have to wait
// while an older commit is checked out.
func (s *Service) writable(id string) (config.Notebook, *book, error) {
	nb, b, err := s.notebook(id)
	if err == nil && b.repo.Detached() {
		err = connect.NewError(connect.CodeFailedPrecondition, gitsync.ErrDetached)
	}
	return nb, b, err
}

// web returns the notebook's repository on its git host, if it is on one.
func web(nb config.Notebook) (hosting.Web, bool) {
	if nb.Remote == nil {
		return hosting.Web{}, false
	}
	return hosting.WebOf(nb.Remote.URL)
}

func commitToProto(c gitsync.CommitInfo, nb config.Notebook) *v1.Commit {
	p := &v1.Commit{
		Hash:      c.Hash,
		Subject:   c.Subject,
		Body:      c.Body,
		Author:    &v1.Author{Name: c.Author.Name, Email: c.Author.Email},
		Time:      c.When.Unix(),
		Parents:   c.Parents,
		Local:     c.Local,
		Additions: int32(c.Additions),
		Deletions: int32(c.Deletions),
		Files:     int32(c.Files),
		Path:      c.Path,
		Origin:    v1.CommitOrigin_COMMIT_ORIGIN_MANUAL,
	}
	if c.ByApp {
		p.Origin = v1.CommitOrigin_COMMIT_ORIGIN_APP
	}
	if c.Committer != c.Author {
		p.Committer = &v1.Author{Name: c.Committer.Name, Email: c.Committer.Email}
	}
	if w, ok := web(nb); ok && !c.Local {
		p.WebUrl = w.Commit(c.Hash)
	}
	return p
}

var changeTypes = map[gitsync.ChangeKind]v1.ChangeType{
	gitsync.Added:    v1.ChangeType_CHANGE_TYPE_ADDED,
	gitsync.Modified: v1.ChangeType_CHANGE_TYPE_MODIFIED,
	gitsync.Deleted:  v1.ChangeType_CHANGE_TYPE_DELETED,
	gitsync.Renamed:  v1.ChangeType_CHANGE_TYPE_RENAMED,
}

func changeToProto(ch gitsync.Change, c *v1.Commit, nb config.Notebook) *v1.FileChange {
	p := &v1.FileChange{
		Path:      ch.Path,
		OldPath:   ch.OldPath,
		Type:      changeTypes[ch.Kind],
		Additions: int32(ch.Additions),
		Deletions: int32(ch.Deletions),
		Binary:    ch.Binary,
	}
	if w, ok := web(nb); ok && c.WebUrl != "" && ch.Kind != gitsync.Deleted {
		p.WebUrl = w.File(c.Hash, ch.Path)
	}
	return p
}

// historyError tells commits and files that are not there from other
// errors.
func historyError(err error) error {
	if errors.Is(err, os.ErrNotExist) || errors.Is(err, gitsync.ErrNoCommit) || errors.Is(err, gitsync.ErrNotChanged) {
		return connect.NewError(connect.CodeNotFound, err)
	}
	return err
}

func (s *Service) ListCommits(ctx context.Context, req *connect.Request[v1.ListCommitsRequest]) (*connect.Response[v1.ListCommitsResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	file := ""
	if m.Path != "" {
		if file, err = cleanPath(m.Path, false); err != nil {
			return nil, err
		}
	}
	limit := int(m.Limit)
	if limit <= 0 || limit > 500 {
		limit = 50
	}
	by := map[v1.CommitOrigin]gitsync.Origin{
		v1.CommitOrigin_COMMIT_ORIGIN_APP:    gitsync.AppOrigin,
		v1.CommitOrigin_COMMIT_ORIGIN_MANUAL: gitsync.ManualOrigin,
	}[m.Origin]
	commits, more, err := b.repo.Log(file, by, max(0, int(m.Offset)), limit)
	if err != nil {
		return nil, err
	}
	res := &v1.ListCommitsResponse{More: more, Shallow: !more && b.repo.Shallow()}
	for _, c := range commits {
		res.Commits = append(res.Commits, commitToProto(c, nb))
	}
	return ok(res)
}

func (s *Service) FetchHistory(ctx context.Context, req *connect.Request[v1.FetchHistoryRequest]) (*connect.Response[v1.FetchHistoryResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	if nb.Remote == nil {
		return ok(&v1.FetchHistoryResponse{})
	}
	remote, err := s.remote(nb.Remote)
	if err != nil {
		return nil, err
	}
	ctx, cancel := context.WithTimeout(ctx, 10*time.Minute)
	defer cancel()
	if err := b.repo.FetchHistory(ctx, remote, max(0, int(req.Msg.Commits))); err != nil {
		return nil, gitError(err)
	}
	return ok(&v1.FetchHistoryResponse{Shallow: b.repo.Shallow()})
}

func (s *Service) GetCommit(ctx context.Context, req *connect.Request[v1.GetCommitRequest]) (*connect.Response[v1.GetCommitResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	info, changes, err := b.repo.Show(req.Msg.Hash)
	if err != nil {
		return nil, historyError(err)
	}
	res := &v1.GetCommitResponse{Commit: commitToProto(info, nb)}
	for _, ch := range changes {
		res.Files = append(res.Files, changeToProto(ch, res.Commit, nb))
	}
	return ok(res)
}

var lineKinds = map[gitsync.LineKind]v1.DiffLineKind{
	gitsync.Same:   v1.DiffLineKind_DIFF_LINE_KIND_SAME,
	gitsync.Add:    v1.DiffLineKind_DIFF_LINE_KIND_ADDED,
	gitsync.Remove: v1.DiffLineKind_DIFF_LINE_KIND_REMOVED,
	gitsync.Skip:   v1.DiffLineKind_DIFF_LINE_KIND_SKIPPED,
}

func (s *Service) GetFileDiff(ctx context.Context, req *connect.Request[v1.GetFileDiffRequest]) (*connect.Response[v1.GetFileDiffResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	file, err := cleanPath(m.Path, false)
	if err != nil {
		return nil, err
	}
	var (
		info  gitsync.CommitInfo
		ch    gitsync.Change
		lines []gitsync.Line
	)
	if m.From != "" {
		oldPath := ""
		if m.OldPath != "" {
			if oldPath, err = cleanPath(m.OldPath, false); err != nil {
				return nil, err
			}
		}
		if info, err = b.repo.Version(m.Hash); err != nil {
			return nil, historyError(err)
		}
		ch, lines, err = b.repo.CompareFile(m.From, m.Hash, file, oldPath, m.WholeFile)
	} else {
		if info, _, err = b.repo.Show(m.Hash); err != nil {
			return nil, historyError(err)
		}
		ch, lines, err = b.repo.FileDiff(m.Hash, file, m.WholeFile)
	}
	if err != nil {
		return nil, historyError(err)
	}
	res := &v1.GetFileDiffResponse{Change: changeToProto(ch, commitToProto(info, nb), nb)}
	for _, l := range lines {
		res.Lines = append(res.Lines, &v1.DiffLine{
			Kind:    lineKinds[l.Kind],
			OldLine: int32(l.OldLine),
			NewLine: int32(l.NewLine),
			Text:    l.Text,
			Skipped: int32(l.Skipped),
		})
	}
	return ok(res)
}

func (s *Service) Checkout(ctx context.Context, req *connect.Request[v1.CheckoutRequest]) (*connect.Response[v1.CheckoutResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	if err := b.repo.Checkout(req.Msg.Hash, signature(nb)); err != nil {
		return nil, historyError(err)
	}
	return ok(&v1.CheckoutResponse{Status: b.fill(b.currentStatus(), nb)})
}

func (s *Service) CompareVersions(ctx context.Context, req *connect.Request[v1.CompareVersionsRequest]) (*connect.Response[v1.CompareVersionsResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	from, to, changes, err := b.repo.Compare(req.Msg.From, req.Msg.To)
	if err != nil {
		return nil, historyError(err)
	}
	res := &v1.CompareVersionsResponse{From: commitToProto(from, nb), To: commitToProto(to, nb)}
	for _, ch := range changes {
		res.Files = append(res.Files, changeToProto(ch, res.To, nb))
	}
	onlyFrom, onlyTo, moreFrom, moreTo, err := b.repo.Between(req.Msg.From, req.Msg.To, 50)
	if err != nil {
		return nil, historyError(err)
	}
	for _, c := range onlyFrom {
		res.OnlyFrom = append(res.OnlyFrom, commitToProto(c, nb))
	}
	for _, c := range onlyTo {
		res.OnlyTo = append(res.OnlyTo, commitToProto(c, nb))
	}
	res.MoreOnlyFrom, res.MoreOnlyTo = moreFrom, moreTo
	return ok(res)
}

func (s *Service) SearchHistory(ctx context.Context, req *connect.Request[v1.SearchHistoryRequest]) (*connect.Response[v1.SearchHistoryResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	file := ""
	if m.Path != "" {
		if file, err = cleanPath(m.Path, false); err != nil {
			return nil, err
		}
	}
	// Enough for a screen, without looking through years of commits at once.
	matches, next, more, err := b.repo.Search(strings.TrimSpace(m.Query), file, max(0, int(m.Offset)), 30, 2000)
	if err != nil {
		return nil, err
	}
	res := &v1.SearchHistoryResponse{NextOffset: int32(next), More: more}
	for _, x := range matches {
		res.Matches = append(res.Matches, &v1.HistoryMatch{
			Commit: commitToProto(x.Commit, nb),
			Path:   x.Path,
			Before: int32(x.Before),
			After:  int32(x.After),
			Line:   x.Line,
		})
	}
	return ok(res)
}

func (s *Service) RevertCommit(ctx context.Context, req *connect.Request[v1.RevertCommitRequest]) (*connect.Response[v1.RevertCommitResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	changed, err := b.repo.Revert(req.Msg.Hash, signature(nb))
	var conflict *gitsync.RevertConflict
	if errors.As(err, &conflict) {
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			fmt.Errorf("it cannot be undone: %s changed again since in the same places", strings.Join(conflict.Paths, ", ")))
	}
	if err != nil {
		return nil, historyError(fmt.Errorf("undo: %w", err))
	}
	return ok(&v1.RevertCommitResponse{Paths: changed})
}

func (s *Service) Restore(ctx context.Context, req *connect.Request[v1.RestoreRequest]) (*connect.Response[v1.RestoreResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	var paths []string
	for _, p := range m.Paths {
		rel, err := cleanPath(p, false)
		if err != nil {
			return nil, err
		}
		paths = append(paths, rel)
	}
	to := ""
	if m.ToPath != "" {
		if to, err = cleanPath(m.ToPath, false); err != nil {
			return nil, err
		}
	}
	changed, err := b.repo.Restore(m.Hash, paths, to, signature(nb))
	if err != nil {
		return nil, historyError(fmt.Errorf("restore: %w", err))
	}
	return ok(&v1.RestoreResponse{Paths: changed})
}

func (s *Service) Blame(ctx context.Context, req *connect.Request[v1.BlameRequest]) (*connect.Response[v1.BlameResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
	if errors.Is(err, os.ErrNotExist) {
		return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no file %s", rel))
	} else if err != nil {
		return nil, err
	}
	if !gitsync.IsText(data) {
		return nil, invalid("%s is no text file", rel)
	}
	blame, err := b.repo.Blame(rel, string(data))
	if err != nil {
		return nil, err
	}
	res := &v1.BlameResponse{Text: string(data), CutOff: blame.CutOff}
	for _, c := range blame.Commits {
		res.Commits = append(res.Commits, commitToProto(c, nb))
	}
	for _, r := range blame.Runs {
		res.Runs = append(res.Runs, &v1.BlameRun{Line: int32(r.Line), Count: int32(r.Count), Commit: int32(r.Commit), Path: r.Path})
	}
	return ok(res)
}
