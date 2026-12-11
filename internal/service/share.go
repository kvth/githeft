package service

import (
	"context"
	"errors"
	"sync"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

// shareSpool holds what other apps shared with the web app until the app
// takes it: the browser posts a share to /share, which redirects to the
// app with the id.
type shareSpool struct {
	mu     sync.Mutex
	shares map[string]spooledShare
}

type spooledShare struct {
	share *v1.TakeShareResponse
	when  time.Time
}

const shareKeep = 10 * time.Minute

// AddShare keeps a share for the app and returns its id.
func (s *Service) AddShare(share *v1.TakeShareResponse) string {
	sp := &s.shares
	sp.mu.Lock()
	defer sp.mu.Unlock()
	if sp.shares == nil {
		sp.shares = map[string]spooledShare{}
	}
	for id, e := range sp.shares {
		if time.Since(e.when) > shareKeep {
			delete(sp.shares, id)
		}
	}
	id := newID()
	sp.shares[id] = spooledShare{share, time.Now()}
	return id
}

func (s *Service) TakeShare(ctx context.Context, req *connect.Request[v1.TakeShareRequest]) (*connect.Response[v1.TakeShareResponse], error) {
	sp := &s.shares
	sp.mu.Lock()
	e, found := sp.shares[req.Msg.Id]
	delete(sp.shares, req.Msg.Id)
	sp.mu.Unlock()
	if !found || time.Since(e.when) > shareKeep {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("the shared content is gone; share it again"))
	}
	return ok(e.share)
}

func (s *Service) GetLinkPreview(ctx context.Context, req *connect.Request[v1.GetLinkPreviewRequest]) (*connect.Response[v1.LinkPreview], error) {
	p, err := s.previews.Get(ctx, req.Msg.Url)
	if err != nil {
		return nil, connect.NewError(connect.CodeUnavailable, err)
	}
	return ok(&v1.LinkPreview{
		Url:           p.URL,
		Title:         p.Title,
		Description:   p.Description,
		SiteName:      p.SiteName,
		Image:         p.Image,
		ImageMimeType: p.ImageType,
	})
}
