package service

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"mime"
	"net/url"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/merge"
	"github.com/kvth/githeft/internal/notes"
)

type indexed struct {
	rel  string
	info notes.Info
}

// index describes every note of a notebook, from the cache where possible.
func (b *book) index(nb config.Notebook) ([]indexed, error) {
	var all []indexed
	opts := noteOptions(nb)
	err := walk(nb.Path, extensions(nb), func(rel, full string, fi fs.FileInfo) {
		if info, err := b.cache.get(rel, full, fi, opts(rel)); err == nil {
			all = append(all, indexed{rel, info})
		}
	}, nil)
	return all, err
}

// resolve finds the note a link in the note from points to. target is a
// Markdown link href (relative to from's folder, URL-escaped) or the text of
// a [[wiki link]]: a path, a file name without extension or a title. Notes
// in from's own folder win when names repeat.
func resolve(all []indexed, from, target string, exts []string) string {
	p, _ := newTargets(all, nil, exts).resolve(from, target)
	return p
}

func (s *Service) ResolveLink(ctx context.Context, req *connect.Request[v1.ResolveLinkRequest]) (*connect.Response[v1.ResolveLinkResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	from, err := cleanPath(req.Msg.FromPath, true)
	if err != nil {
		return nil, err
	}
	all, err := b.index(nb)
	if err != nil {
		return nil, err
	}
	res := &v1.ResolveLinkResponse{Path: resolve(all, from, req.Msg.Target, extensions(nb))}
	if res.Path == "" {
		res.File = linkedFile(nb.Path, from, req.Msg.Target)
	}
	return ok(res)
}

// linkedFile finds the file that is no note a Markdown link href in the
// note from points to, like ./paper.pdf, or returns "".
func linkedFile(root, from, target string) string {
	target = strings.TrimSpace(target)
	if !notes.LocalLink(target) {
		return ""
	}
	if i := strings.IndexAny(target, "#?"); i > 0 {
		target = target[:i]
	}
	if u, err := url.PathUnescape(target); err == nil {
		target = u
	}
	var candidates []string
	if strings.HasPrefix(target, "/") {
		candidates = append(candidates, strings.TrimPrefix(target, "/"))
	} else {
		candidates = append(candidates, path.Join(path.Dir(from), target), target)
	}
	for _, c := range candidates {
		rel, err := cleanPath(c, false)
		if err != nil {
			continue
		}
		if fi, err := os.Stat(filepath.Join(root, filepath.FromSlash(rel))); err == nil && fi.Mode().IsRegular() {
			return rel
		}
	}
	return ""
}

func (s *Service) GetBacklinks(ctx context.Context, req *connect.Request[v1.GetBacklinksRequest]) (*connect.Response[v1.GetBacklinksResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	target, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	all, err := b.index(nb)
	if err != nil {
		return nil, err
	}
	res := &v1.GetBacklinksResponse{}
	targets := newTargets(all, nil, extensions(nb))
	for _, n := range all {
		if n.rel == target {
			continue
		}
		for _, l := range n.info.Links {
			if p, _ := targets.resolve(n.rel, l); p == target {
				res.Notes = append(res.Notes, summary(n.rel, n.info))
				break
			}
		}
	}
	sortNotes(res.Notes, v1.SortOrder_SORT_ORDER_MODIFIED_DESC, false)
	return ok(res)
}

func (s *Service) GetLinkGraph(ctx context.Context, req *connect.Request[v1.GetLinkGraphRequest]) (*connect.Response[v1.LinkGraph], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	all, err := b.index(nb)
	if err != nil {
		return nil, err
	}
	sort.Slice(all, func(i, j int) bool { return all[i].rel < all[j].rel })
	res := &v1.LinkGraph{}
	at := map[string]int32{}
	for i, n := range all {
		at[n.rel] = int32(i)
		res.Notes = append(res.Notes, summary(n.rel, n.info))
	}
	targets := newTargets(all, nil, extensions(nb))
	seen := map[[2]int32]bool{}
	for i, n := range all {
		for _, l := range n.info.Links {
			p, _ := targets.resolve(n.rel, l)
			to, found := at[p]
			if !found || to == int32(i) || seen[[2]int32{int32(i), to}] {
				continue
			}
			seen[[2]int32{int32(i), to}] = true
			res.Links = append(res.Links, &v1.GraphLink{From: int32(i), To: to})
		}
	}
	return ok(res)
}

// maxAttachment keeps a single file from filling the phone or the gRPC
// connection.
const maxAttachment = 50 << 20

var unsafeName = regexp.MustCompile(`[^\p{L}\p{N}._-]+`)

func attachmentName(original string, now time.Time) string {
	ext := strings.ToLower(path.Ext(original))
	if len(ext) > 10 || unsafeName.MatchString(ext[min(1, len(ext)):]) {
		ext = ""
	}
	stem := strings.Trim(unsafeName.ReplaceAllString(strings.TrimSuffix(path.Base(original), path.Ext(original)), "-"), "-.")
	if len(stem) > 40 {
		stem = stem[:40]
	}
	if stem == "" {
		stem = "file"
	}
	return fmt.Sprintf("%s-%s%s", stem, now.Format("20060102-150405"), ext)
}

// keptName is the original name of a dropped file, or "" when it would be
// hidden or is no name at all.
func keptName(original string) string {
	name := strings.TrimSpace(path.Base(strings.ReplaceAll(original, "\\", "/")))
	if name == "" || name == "." || name == "/" || strings.HasPrefix(name, ".") || strings.HasSuffix(name, tmpSuffix) {
		return ""
	}
	return name
}

func (s *Service) AddAttachment(ctx context.Context, req *connect.Request[v1.AddAttachmentRequest]) (*connect.Response[v1.AddAttachmentResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	if len(m.Data) == 0 {
		return nil, invalid("the file is empty")
	}
	if len(m.Data) > maxAttachment {
		return nil, invalid("the file is larger than %d MB", maxAttachment>>20)
	}
	folder := m.Folder
	if m.KeepName {
		// Exactly the folder asked for, the root included.
	} else if m.NotePath != "" {
		notePath, err := cleanPath(m.NotePath, false)
		if err != nil {
			return nil, err
		}
		folder = strings.TrimPrefix(path.Dir(notePath), ".")
	} else if folder == "" {
		folder = nb.DefaultFolder
	}
	if folder, err = cleanPath(folder, true); err != nil {
		return nil, err
	}
	name := attachmentName(m.FileName, time.Now())
	if m.KeepName {
		if name = keptName(m.FileName); name == "" {
			return nil, invalid("%q is not a usable file name", m.FileName)
		}
	}
	rel := unique(nb.Path, path.Join(folder, name), " ")
	if err := writeFile(nb.Path, rel, m.Data); err != nil {
		return nil, err
	}
	if err := b.repo.Commit("Added "+rel, signature(nb), rel); err != nil {
		return nil, err
	}
	link := "./" + (&url.URL{Path: path.Base(rel)}).EscapedPath()
	md := fmt.Sprintf("[%s](%s)", path.Base(rel), link)
	switch {
	case notes.IsImage(rel):
		md = fmt.Sprintf("![Image](%s)", link)
	case notes.IsAudio(rel):
		// Embedded, the preview plays it.
		md = fmt.Sprintf("![Audio](%s)", link)
	}
	return ok(&v1.AddAttachmentResponse{Path: rel, Markdown: md})
}

func (s *Service) GetFile(ctx context.Context, req *connect.Request[v1.GetFileRequest]) (*connect.Response[v1.GetFileResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	mimeType := mime.TypeByExtension(path.Ext(rel))
	if c := req.Msg.Commit; c != "" {
		data, err := b.repo.FileAt(c, rel)
		if err != nil {
			return nil, historyError(err)
		}
		return ok(&v1.GetFileResponse{Data: data, MimeType: mimeType})
	}
	full := filepath.Join(nb.Path, filepath.FromSlash(rel))
	fi, err := os.Stat(full)
	if errors.Is(err, os.ErrNotExist) {
		return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no file %s", rel))
	} else if err != nil {
		return nil, err
	}
	if fi.IsDir() || fi.Size() > maxAttachment {
		return nil, invalid("%s is not a file that can be shown", rel)
	}
	data, err := os.ReadFile(full)
	if err != nil {
		return nil, err
	}
	res := &v1.GetFileResponse{Data: data, MimeType: mimeType, Revision: revision(data)}
	if req.Msg.Editor {
		ec, _ := editorconfigKeys(nb.Path, rel)
		res.Editor = editorToProto(ec, false)
	}
	return ok(res)
}

// maxTextFile is the largest text file SaveFile takes; the app edits
// smaller ones only.
const maxTextFile = 8 << 20

func (s *Service) SaveFile(ctx context.Context, req *connect.Request[v1.SaveFileRequest]) (*connect.Response[v1.SaveFileResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(m.Path, false)
	if err != nil {
		return nil, err
	}
	if notes.IsNote(rel, extensions(nb)) {
		return nil, invalid("%s is a note", rel)
	}
	if len(m.Text) > maxTextFile {
		return nil, invalid("the text is larger than %d MB", maxTextFile>>20)
	}
	full := filepath.Join(nb.Path, filepath.FromSlash(rel))
	fi, err := os.Stat(full)
	if errors.Is(err, os.ErrNotExist) {
		return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no file %s", rel))
	} else if err != nil {
		return nil, err
	}
	if fi.IsDir() {
		return nil, invalid("%s is a folder", rel)
	}
	data, err := os.ReadFile(full)
	if err != nil {
		return nil, err
	}
	author := signature(nb)
	res := &v1.SaveFileResponse{}
	text := m.Text
	if m.BaseRevision != "" && m.BaseRevision != revision(data) {
		// Changed by a sync while it was open: merge both edits, or keep
		// ours and save theirs aside, as for notes.
		if merged, okMerge := merge.Lines(m.BaseText, text, string(data)); okMerge {
			text = merged
		} else {
			ext := path.Ext(rel)
			copyRel := unique(nb.Path, strings.TrimSuffix(rel, ext)+notes.ConflictMarker+time.Now().Format("20060102-150405")+ext, " ")
			if err := writeFile(nb.Path, copyRel, data); err != nil {
				return nil, err
			}
			if err := b.repo.Commit(conflictCommit(b, copyRel, rel, m.BaseRevision), author, copyRel); err != nil {
				return nil, err
			}
			res.ConflictCopy = copyRel
		}
	}
	if text != string(data) {
		if err := writeFile(nb.Path, rel, []byte(text)); err != nil {
			return nil, err
		}
		if err := b.repo.Commit("Updated "+rel, author, rel); err != nil {
			return nil, err
		}
	}
	res.Text, res.Revision = text, revision([]byte(text))
	return ok(res)
}
