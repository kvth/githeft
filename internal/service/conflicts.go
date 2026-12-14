package service

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"strings"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
)

// copyName matches the names sync and save give conflict copies:
// note.conflict-20261210-142233.md, numbered when taken.
var copyName = regexp.MustCompile(`^(.*)` + regexp.QuoteMeta(notes.ConflictMarker) + `\d{8}-\d{6}(?:[ _]\d+)?(\.[^./]*)?$`)

// conflictOf returns the note a conflict copy belongs to.
func conflictOf(rel string) (string, bool) {
	m := copyName.FindStringSubmatch(rel)
	if m == nil {
		return "", false
	}
	return m[1] + m[2], true
}

// conflictCopies returns the conflict copies next to a note.
func conflictCopies(root, rel string) []string {
	if _, isCopy := conflictOf(rel); isCopy {
		return nil
	}
	dir := path.Dir(rel)
	entries, err := os.ReadDir(filepath.Join(root, filepath.FromSlash(dir)))
	if err != nil {
		return nil
	}
	var copies []string
	for _, e := range entries {
		name := e.Name()
		if !strings.HasPrefix(name, strings.TrimSuffix(path.Base(rel), path.Ext(rel))+notes.ConflictMarker) {
			continue
		}
		if of, ok := conflictOf(name); ok && of == path.Base(rel) {
			copies = append(copies, path.Join(dir, name))
		}
	}
	return copies
}

func (s *Service) CompareNotes(ctx context.Context, req *connect.Request[v1.CompareNotesRequest]) (*connect.Response[v1.CompareNotesResponse], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	var texts [2]string
	for i, p := range []string{req.Msg.Path, req.Msg.OtherPath} {
		rel, err := cleanPath(p, false)
		if err != nil {
			return nil, err
		}
		data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
		if errors.Is(err, os.ErrNotExist) {
			return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no note %s", rel))
		} else if err != nil {
			return nil, err
		}
		texts[i] = string(data)
	}
	// Both nearly always have another modified date; the later one stays.
	ours, theirs := notes.AlignModified(texts[0], texts[1], noteOptions(nb)(req.Msg.Path).ModifiedKey)
	res := &v1.CompareNotesResponse{}
	for _, l := range gitsync.CompareText(ours, theirs) {
		res.Lines = append(res.Lines, &v1.DiffLine{
			Kind:    lineKinds[l.Kind],
			OldLine: int32(l.OldLine),
			NewLine: int32(l.NewLine),
			Text:    l.Text,
		})
	}
	return ok(res)
}

func (s *Service) ResolveConflict(ctx context.Context, req *connect.Request[v1.ResolveConflictRequest]) (*connect.Response[v1.Note], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(m.Path, false)
	if err != nil {
		return nil, err
	}
	paths := []string{rel}
	if m.CopyPath != "" {
		cp, err := cleanPath(m.CopyPath, false)
		if err != nil {
			return nil, err
		}
		if of, ok := conflictOf(cp); !ok || of != rel {
			return nil, invalid("%s is no conflict copy of %s", cp, rel)
		}
		if err := os.Remove(filepath.Join(nb.Path, filepath.FromSlash(cp))); err != nil && !errors.Is(err, os.ErrNotExist) {
			return nil, err
		}
		paths = append(paths, cp)
	}
	if err := writeFile(nb.Path, rel, []byte(m.Content)); err != nil {
		return nil, err
	}
	if err := b.repo.Commit("Resolved conflict in "+rel, signature(nb), paths...); err != nil {
		return nil, err
	}
	note, _, err := s.readNote(nb, rel)
	if err != nil {
		return nil, err
	}
	return ok(note)
}
