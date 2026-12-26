package service

import (
	"context"
	"fmt"
	"io/fs"
	"log"
	"path/filepath"
	"time"

	"connectrpc.com/connect"
	"google.golang.org/protobuf/proto"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
)

func signature(nb config.Notebook) gitsync.Signature {
	return gitsync.Signature{Name: nb.Author.Name, Email: nb.Author.Email}
}

func (b *book) currentStatus() *v1.SyncStatus {
	b.statusMu.Lock()
	defer b.statusMu.Unlock()
	if b.status == nil {
		return &v1.SyncStatus{State: v1.SyncState_SYNC_STATE_IDLE}
	}
	return proto.Clone(b.status).(*v1.SyncStatus)
}

func (b *book) setStatus(update func(*v1.SyncStatus)) {
	b.statusMu.Lock()
	defer b.statusMu.Unlock()
	if b.status == nil {
		b.status = &v1.SyncStatus{State: v1.SyncState_SYNC_STATE_IDLE}
	}
	update(b.status)
}

// fill adds the counts that come from the repository itself.
func (b *book) fill(st *v1.SyncStatus, nb config.Notebook) *v1.SyncStatus {
	if nb.Remote == nil && st.State != v1.SyncState_SYNC_STATE_SYNCING {
		st.State = v1.SyncState_SYNC_STATE_LOCAL_ONLY
	}
	st.Branch = b.repo.Branch()
	st.CheckedOut = nil
	if c, ok := b.repo.CheckedOut(); ok {
		st.CheckedOut = commitToProto(c, nb)
	}
	if pending, err := b.repo.Pending(); err == nil {
		st.PendingChanges = int32(len(pending))
	}
	if nb.Remote != nil {
		st.Ahead = int32(b.repo.Ahead())
		st.Behind = int32(b.repo.Behind())
	}
	st.Mirrors = nil
	b.statusMu.Lock()
	for _, m := range nb.Mirrors {
		ms := &v1.MirrorStatus{Url: m.URL}
		if state := b.mirrors[m.URL]; state != nil {
			ms.LastPush, ms.Error = state.at, state.err
		}
		st.Mirrors = append(st.Mirrors, ms)
	}
	b.statusMu.Unlock()
	return st
}

// mirrorState is how pushing to a mirror went.
type mirrorState struct {
	// The commit pushed last, and when; the error of the last push.
	pushed string
	at     int64
	err    string
}

// pushMirrors pushes the branch to the notebook's mirrors that do not have
// its latest commit yet.
func (s *Service) pushMirrors(ctx context.Context, nb config.Notebook, b *book) {
	head := b.repo.HeadHash()
	for _, m := range nb.Mirrors {
		b.statusMu.Lock()
		if b.mirrors == nil {
			b.mirrors = map[string]*mirrorState{}
		}
		state := b.mirrors[m.URL]
		if state == nil {
			state = &mirrorState{}
			b.mirrors[m.URL] = state
		}
		done := state.err == "" && state.pushed == head
		b.statusMu.Unlock()
		if done {
			continue
		}
		pushed, err := "", error(nil)
		if remote, rerr := s.remote(&m); rerr != nil {
			err = rerr
		} else {
			pushed, err = b.repo.PushTo(ctx, remote)
		}
		b.statusMu.Lock()
		if err != nil {
			state.err = gitError(err).Error()
			log.Printf("push %s to %s: %v", nb.Name, m.URL, err)
		} else {
			state.pushed, state.at, state.err = pushed, time.Now().Unix(), ""
		}
		b.statusMu.Unlock()
	}
}

func (s *Service) Sync(ctx context.Context, req *connect.Request[v1.SyncRequest]) (*connect.Response[v1.SyncStatus], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	if b.repo.Detached() {
		// Waits until the latest version is checked out again.
		return ok(b.fill(b.currentStatus(), nb))
	}
	if nb.Remote == nil {
		if _, err := b.repo.CommitAll("", signature(nb)); err != nil {
			return nil, err
		}
		s.pushMirrors(ctx, nb, b)
		return ok(b.fill(b.currentStatus(), nb))
	}
	remote, err := s.remote(nb.Remote)
	if err != nil {
		return nil, err
	}
	b.setStatus(func(st *v1.SyncStatus) { st.State = v1.SyncState_SYNC_STATE_SYNCING })

	// A sync that started keeps going when the app stops waiting for it.
	ctx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 5*time.Minute)
	defer cancel()
	start := time.Now()
	res, err := b.repo.SyncWith(ctx, remote, signature(nb), gitsync.SyncOptions{Squash: nb.SquashCommits})
	b.setStatus(func(st *v1.SyncStatus) {
		st.ChangedPaths, st.Conflicts = res.Changed, res.Conflicts
		if err != nil {
			st.State, st.Error = v1.SyncState_SYNC_STATE_ERROR, gitError(err).Error()
			return
		}
		st.State, st.Error, st.LastSync = v1.SyncState_SYNC_STATE_IDLE, "", time.Now().Unix()
	})
	if err != nil {
		log.Printf("sync %s failed after %s: %v", nb.Name, time.Since(start).Round(time.Millisecond), err)
	} else {
		log.Printf("sync %s: %d changed, %d conflicts, %s", nb.Name, len(res.Changed), len(res.Conflicts), time.Since(start).Round(time.Millisecond))
		s.pushMirrors(ctx, nb, b)
		b.compactSoon(nb)
	}
	// The status carries the error; the call itself succeeds so the app can
	// show what happened.
	return ok(b.fill(b.currentStatus(), nb))
}

func (s *Service) GetSyncStatus(ctx context.Context, req *connect.Request[v1.GetSyncStatusRequest]) (*connect.Response[v1.SyncStatus], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	return ok(b.fill(b.currentStatus(), nb))
}

// compactSoon compacts the history in the background when many objects
// piled up, as git gc --auto does.
func (b *book) compactSoon(nb config.Notebook) {
	st, err := b.repo.Storage()
	if err != nil || st.LooseObjects < gitsync.CompactAt {
		return
	}
	go func() {
		start := time.Now()
		if err := b.repo.Compact(); err != nil {
			log.Printf("compact %s: %v", nb.Name, err)
			return
		}
		log.Printf("compacted %s: %d loose objects, %s", nb.Name, st.LooseObjects, time.Since(start).Round(time.Millisecond))
	}()
}

func (s *Service) storage(nb config.Notebook, b *book) (*v1.NotebookStorage, error) {
	st, err := b.repo.Storage()
	if err != nil {
		return nil, err
	}
	res := &v1.NotebookStorage{
		History:      st.Total,
		Loose:        st.Loose,
		LooseObjects: int32(st.LooseObjects),
		Packed:       st.Packed,
		Packs:        int32(st.Packs),
		Compact:      st.LooseObjects >= 100 || st.Packs > 1,
	}
	filepath.WalkDir(nb.Path, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return nil
		}
		if d.IsDir() && d.Name() == ".git" {
			return filepath.SkipDir
		}
		if fi, err := d.Info(); err == nil && !d.IsDir() {
			res.Files += fi.Size()
		}
		return nil
	})
	return res, nil
}

func (s *Service) GetStorage(ctx context.Context, req *connect.Request[v1.GetStorageRequest]) (*connect.Response[v1.NotebookStorage], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	res, err := s.storage(nb, b)
	if err != nil {
		return nil, err
	}
	return ok(res)
}

func (s *Service) CompactNotebook(ctx context.Context, req *connect.Request[v1.CompactNotebookRequest]) (*connect.Response[v1.NotebookStorage], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	if err := b.repo.Compact(); err != nil {
		return nil, fmt.Errorf("compact: %w", err)
	}
	res, err := s.storage(nb, b)
	if err != nil {
		return nil, err
	}
	return ok(res)
}

// GetSyncPreview tells what a sync would send and bring in. A failed fetch
// is reported with what the last fetch saw.
func (s *Service) GetSyncPreview(ctx context.Context, req *connect.Request[v1.GetSyncPreviewRequest]) (*connect.Response[v1.SyncPreview], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	res := &v1.SyncPreview{}
	if req.Msg.Fetch && nb.Remote != nil && !b.repo.Detached() {
		remote, err := s.remote(nb.Remote)
		if err == nil {
			ctx, cancel := context.WithTimeout(ctx, time.Minute)
			err = b.repo.Fetch(ctx, remote)
			cancel()
		}
		if err != nil {
			res.FetchError = gitError(err).Error()
		}
	}
	out, err := b.repo.Outlook(200)
	if err != nil {
		return nil, err
	}
	for _, ch := range out.Pending {
		res.Pending = append(res.Pending, &v1.FileChange{Path: ch.Path, Type: changeTypes[ch.Kind]})
	}
	if nb.Remote == nil {
		// Commits have nowhere to go.
		return ok(res)
	}
	for _, c := range out.Outgoing {
		res.Outgoing = append(res.Outgoing, commitToProto(c, nb))
	}
	for _, c := range out.Incoming {
		res.Incoming = append(res.Incoming, commitToProto(c, nb))
	}
	res.MoreOutgoing, res.MoreIncoming = out.MoreOutgoing, out.MoreIncoming
	return ok(res)
}

// SyncAll syncs every notebook with a remote and automatic sync, one after
// the other. The background job (Android WorkManager, systemd timer) uses it.
func (s *Service) SyncAll(ctx context.Context, req *connect.Request[v1.SyncAllRequest]) (*connect.Response[v1.SyncAllResponse], error) {
	s.mu.Lock()
	var ids []string
	for _, nb := range s.cfg.Notebooks {
		if nb.AutoSync && nb.Remote != nil {
			ids = append(ids, nb.ID)
		}
	}
	s.mu.Unlock()
	res := &v1.SyncAllResponse{Statuses: map[string]*v1.SyncStatus{}}
	for _, id := range ids {
		st, err := s.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id}))
		if err != nil {
			res.Statuses[id] = &v1.SyncStatus{State: v1.SyncState_SYNC_STATE_ERROR, Error: err.Error()}
			continue
		}
		res.Statuses[id] = st.Msg
	}
	return ok(res)
}
