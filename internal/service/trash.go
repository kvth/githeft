package service

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/notes"
)

// trashDir holds deleted files under the paths they had, as Obsidian keeps
// its trash. Being hidden, the notes in it are left out of lists, search,
// tags and links.
const trashDir = ".trash"

// inTrash tells whether rel is in the trash.
func inTrash(rel string) bool {
	return rel == trashDir || strings.HasPrefix(rel, trashDir+"/")
}

// nameSep is what unique puts before the number of a second file of the
// same name: note_2.md, but "photo 2.jpg" as file managers do.
func nameSep(rel string, exts []string) string {
	if notes.IsNote(rel, exts) {
		return "_"
	}
	return " "
}

// moveToTrash moves the file rel into the trash and returns its path there,
// relative to the trash; another name when that path is taken. A file that
// is in the trash already is deleted for good, and "" returned.
func moveToTrash(root, rel string, exts []string) (string, error) {
	from := filepath.Join(root, filepath.FromSlash(rel))
	if _, err := os.Lstat(from); err != nil {
		return "", err
	}
	if inTrash(rel) {
		if err := os.Remove(from); err != nil {
			return "", err
		}
		removeEmptyDirs(root, path.Dir(rel))
		return "", nil
	}
	to := unique(root, path.Join(trashDir, rel), nameSep(rel, exts))
	full := filepath.Join(root, filepath.FromSlash(to))
	if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
		return "", err
	}
	if err := os.Rename(from, full); err != nil {
		return "", err
	}
	// The file's time says when it was deleted.
	now := time.Now()
	_ = os.Chtimes(full, now, now)
	return strings.TrimPrefix(to, trashDir+"/"), nil
}

// removeEmptyDirs removes dir and the folders above it while they are
// empty, up to the trash folder itself.
func removeEmptyDirs(root, dir string) {
	for inTrash(dir) {
		if os.Remove(filepath.Join(root, filepath.FromSlash(dir))) != nil {
			return
		}
		dir = path.Dir(dir)
	}
}

// trashPath checks a path in the trash from the app and returns it
// relative to the notebook.
func trashPath(p string) (string, error) {
	rel, err := cleanPath(p, false)
	if err != nil {
		return "", err
	}
	return path.Join(trashDir, rel), nil
}

func (s *Service) ListTrash(ctx context.Context, req *connect.Request[v1.ListTrashRequest]) (*connect.Response[v1.ListTrashResponse], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	root := filepath.Join(nb.Path, trashDir)
	exts, opts := extensions(nb), noteOptions(nb)
	res := &v1.ListTrashResponse{}
	err = filepath.WalkDir(root, func(full string, d fs.DirEntry, err error) error {
		if err != nil {
			if full == root && errors.Is(err, fs.ErrNotExist) {
				return filepath.SkipAll
			}
			return nil
		}
		// .gitkeep of deleted folders and the like.
		if strings.HasPrefix(d.Name(), ".") && full != root {
			if d.IsDir() {
				return filepath.SkipDir
			}
			return nil
		}
		if d.IsDir() || !d.Type().IsRegular() {
			return nil
		}
		fi, err := d.Info()
		if err != nil {
			return nil
		}
		rel, _ := filepath.Rel(root, full)
		rel = filepath.ToSlash(rel)
		item := &v1.TrashItem{Path: rel, Deleted: fi.ModTime().Unix(), Size: fi.Size()}
		if notes.IsNote(d.Name(), exts) {
			if data, err := os.ReadFile(full); err == nil {
				info := notes.Describe(rel, string(data), fi.ModTime(), opts(rel))
				item.Note, item.Title, item.Excerpt = true, info.Title, info.Excerpt
			}
		}
		res.Items = append(res.Items, item)
		return nil
	})
	if err != nil {
		return nil, err
	}
	sort.SliceStable(res.Items, func(i, j int) bool {
		a, b := res.Items[i], res.Items[j]
		if a.Deleted != b.Deleted {
			return a.Deleted > b.Deleted
		}
		return a.Path < b.Path
	})
	return ok(res)
}

func (s *Service) RestoreTrash(ctx context.Context, req *connect.Request[v1.RestoreTrashRequest]) (*connect.Response[v1.RestoreTrashResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	if len(req.Msg.Paths) == 0 {
		return nil, invalid("nothing to restore")
	}
	exts := extensions(nb)
	res := &v1.RestoreTrashResponse{}
	var changed []string
	for _, p := range req.Msg.Paths {
		from, err := trashPath(p)
		if err != nil {
			return nil, err
		}
		rel := strings.TrimPrefix(from, trashDir+"/")
		fromFull := filepath.Join(nb.Path, filepath.FromSlash(from))
		if _, err := os.Lstat(fromFull); errors.Is(err, os.ErrNotExist) {
			return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("%s is not in the trash", rel))
		} else if err != nil {
			return nil, err
		}
		to := unique(nb.Path, rel, nameSep(rel, exts))
		toFull := filepath.Join(nb.Path, filepath.FromSlash(to))
		if err := os.MkdirAll(filepath.Dir(toFull), 0o755); err != nil {
			return nil, err
		}
		if err := os.Rename(fromFull, toFull); err != nil {
			return nil, err
		}
		removeEmptyDirs(nb.Path, path.Dir(from))
		res.Paths = append(res.Paths, to)
		changed = append(changed, from, to)
	}
	msg := fmt.Sprintf("Restored %d files from the trash", len(res.Paths))
	if len(res.Paths) == 1 {
		msg = "Restored " + res.Paths[0] + " from the trash"
	}
	if err := b.repo.Commit(msg, signature(nb), changed...); err != nil {
		return nil, err
	}
	return ok(res)
}

func (s *Service) DeleteTrash(ctx context.Context, req *connect.Request[v1.DeleteTrashRequest]) (*connect.Response[v1.DeleteTrashResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	var gone []string
	msg := "Emptied the trash"
	if req.Msg.All {
		files, err := filesIn(nb.Path, trashDir)
		if err != nil && !errors.Is(err, fs.ErrNotExist) {
			return nil, err
		}
		if err := os.RemoveAll(filepath.Join(nb.Path, trashDir)); err != nil {
			return nil, err
		}
		gone = files
	} else {
		for _, p := range req.Msg.Paths {
			rel, err := trashPath(p)
			if err != nil {
				return nil, err
			}
			if err := os.Remove(filepath.Join(nb.Path, filepath.FromSlash(rel))); err != nil && !errors.Is(err, os.ErrNotExist) {
				return nil, err
			}
			removeEmptyDirs(nb.Path, path.Dir(rel))
			gone = append(gone, rel)
		}
		msg = fmt.Sprintf("Deleted %d files from the trash", len(gone))
		if len(gone) == 1 {
			msg = "Deleted " + strings.TrimPrefix(gone[0], trashDir+"/") + " from the trash"
		}
	}
	if len(gone) > 0 {
		if err := b.repo.Commit(msg, signature(nb), gone...); err != nil {
			return nil, err
		}
	}
	return ok(&v1.DeleteTrashResponse{})
}
