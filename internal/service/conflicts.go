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
	"github.com/kvth/githeft/internal/merge"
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
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	var rels [2]string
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
		rels[i], texts[i] = rel, string(data)
	}
	// Knowing what both started from tells apart the lines only one side
	// changed, which merge by themselves, from the real conflicts.
	var base string
	res := &v1.CompareNotesResponse{}
	if of, ok := conflictOf(rels[1]); ok && of == rels[0] {
		if data, ok := b.repo.ConflictBase(rels[1], rels[0]); ok && len(data) > 0 {
			base, res.HasBase = string(data), true
		}
	}
	ours, theirs := notes.Align(base, texts[0], texts[1], noteOptions(nb)(rels[0]))
	var chunks []merge.Chunk
	if res.HasBase {
		chunks = merge.Chunks(base, ours, theirs)
	} else {
		chunks = merge.Compare(ours, theirs)
	}
	for _, c := range chunks {
		res.Chunks = append(res.Chunks, &v1.ConflictChunk{
			Kind:   chunkKinds[c.Kind],
			Base:   trimLines(c.Base),
			Ours:   trimLines(c.Ours),
			Theirs: trimLines(c.Theirs),
		})
	}
	return ok(res)
}

var chunkKinds = map[merge.Kind]v1.ConflictChunkKind{
	merge.Same:     v1.ConflictChunkKind_CONFLICT_CHUNK_KIND_SAME,
	merge.Ours:     v1.ConflictChunkKind_CONFLICT_CHUNK_KIND_OURS,
	merge.Theirs:   v1.ConflictChunkKind_CONFLICT_CHUNK_KIND_THEIRS,
	merge.Conflict: v1.ConflictChunkKind_CONFLICT_CHUNK_KIND_CONFLICT,
}

// trimLines takes the line breaks off lines.
func trimLines(lines []string) []string {
	out := make([]string, len(lines))
	for i, l := range lines {
		out[i] = strings.TrimSuffix(l, "\n")
	}
	return out
}

// conflictCommit is the message of the commit that adds a conflict copy of
// rel, naming the version both edits started from when it is in the
// history (its revision is baseRevision).
func conflictCommit(b *book, copyRel, rel, baseRevision string) string {
	msg := "Added conflict copy " + copyRel
	if blob, ok := b.repo.FindVersion(rel, func(data []byte) bool { return revision(data) == baseRevision }); ok {
		msg += "\n\n" + gitsync.BaseTrailer + blob
	}
	return msg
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
