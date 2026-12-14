package service

import (
	"archive/zip"
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path"
	"path/filepath"
	"slices"
	"strings"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/notes"
)

// filesIn returns every file below the folder rel, hidden ones included,
// as paths relative to root.
func filesIn(root, rel string) ([]string, error) {
	var files []string
	err := filepath.WalkDir(filepath.Join(root, filepath.FromSlash(rel)), func(full string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() && d.Name() == ".git" {
			return filepath.SkipDir
		}
		if !d.IsDir() {
			r, _ := filepath.Rel(root, full)
			files = append(files, filepath.ToSlash(r))
		}
		return nil
	})
	return files, err
}

// folderPath checks that rel is an existing folder of the notebook.
func folderPath(root, rel string) (string, error) {
	full := filepath.Join(root, filepath.FromSlash(rel))
	fi, err := os.Stat(full)
	if errors.Is(err, os.ErrNotExist) {
		return "", connect.NewError(connect.CodeNotFound, fmt.Errorf("no folder %s", rel))
	} else if err != nil {
		return "", err
	}
	if !fi.IsDir() {
		return "", invalid("%s is no folder", rel)
	}
	return full, nil
}

func (s *Service) RenameFolder(ctx context.Context, req *connect.Request[v1.RenameFolderRequest]) (*connect.Response[v1.RenameFolderResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	from, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	to, err := cleanPath(req.Msg.NewPath, false)
	if err != nil {
		return nil, err
	}
	if from == to {
		return ok(&v1.RenameFolderResponse{})
	}
	if strings.HasPrefix(to, from+"/") {
		return nil, invalid("%s cannot move into itself", from)
	}
	fromFull, err := folderPath(nb.Path, from)
	if err != nil {
		return nil, err
	}
	toFull := filepath.Join(nb.Path, filepath.FromSlash(to))
	if _, err := os.Lstat(toFull); err == nil {
		return nil, connect.NewError(connect.CodeAlreadyExists, fmt.Errorf("%s already exists", to))
	}
	files, err := filesIn(nb.Path, from)
	if err != nil {
		return nil, err
	}
	links, err := b.linkState(nb)
	if err != nil {
		return nil, err
	}
	if err := os.MkdirAll(filepath.Dir(toFull), 0o755); err != nil {
		return nil, err
	}
	if err := os.Rename(fromFull, toFull); err != nil {
		return nil, err
	}
	paths := make([]string, 0, 2*len(files))
	moved := make(map[string]string, len(files))
	for _, f := range files {
		moved[f] = to + strings.TrimPrefix(f, from)
		paths = append(paths, f, moved[f])
	}
	relinked, relinkErr := relink(nb.Path, links, moved)
	msg := fmt.Sprintf("Renamed Folder %s to %s", from, to)
	if path.Dir(from) != path.Dir(to) {
		msg = fmt.Sprintf("Moved Folder %s to %s", from, to)
	}
	if err := b.repo.Commit(relinkMessage(msg, relinked), signature(nb), append(paths, relinked...)...); err != nil {
		return nil, err
	}
	if relinkErr != nil {
		return nil, relinkErr
	}
	return ok(&v1.RenameFolderResponse{Relinked: relinked})
}

func (s *Service) DeleteFolder(ctx context.Context, req *connect.Request[v1.DeleteFolderRequest]) (*connect.Response[v1.DeleteFolderResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	full, err := folderPath(nb.Path, rel)
	if err != nil {
		return nil, err
	}
	files, err := filesIn(nb.Path, rel)
	if err != nil {
		return nil, err
	}
	res := &v1.DeleteFolderResponse{Paths: files}
	changed := slices.Clone(files)
	exts := extensions(nb)
	for _, f := range files {
		to, err := moveToTrash(nb.Path, f, exts)
		if err != nil {
			return nil, err
		}
		res.TrashPaths = append(res.TrashPaths, to)
		if to != "" {
			changed = append(changed, path.Join(trashDir, to))
		}
	}
	if err := os.RemoveAll(full); err != nil {
		return nil, err
	}
	if err := b.repo.Commit("Moved Folder "+rel+" to the trash", signature(nb), changed...); err != nil {
		return nil, err
	}
	return ok(res)
}

func (s *Service) MoveNotes(ctx context.Context, req *connect.Request[v1.MoveNotesRequest]) (*connect.Response[v1.MoveNotesResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(m.Folder, true)
	if err != nil {
		return nil, err
	}
	if folder != "" {
		if _, err := folderPath(nb.Path, folder); err != nil {
			return nil, err
		}
	}
	links, err := b.linkState(nb)
	if err != nil {
		return nil, err
	}
	res := &v1.MoveNotesResponse{}
	var changed []string
	var moveErr error
	exts := extensions(nb)
	for _, p := range m.Paths {
		from, err := cleanPath(p, false)
		if err != nil {
			moveErr = err
			break
		}
		to := path.Join(folder, path.Base(from))
		if to == from {
			res.Paths = append(res.Paths, from)
			continue
		}
		sep := " "
		if notes.IsNote(from, exts) {
			sep = "_"
		}
		to = unique(nb.Path, to, sep)
		if err := os.Rename(filepath.Join(nb.Path, filepath.FromSlash(from)), filepath.Join(nb.Path, filepath.FromSlash(to))); err != nil {
			moveErr = err
			if errors.Is(err, os.ErrNotExist) {
				moveErr = connect.NewError(connect.CodeNotFound, fmt.Errorf("no note %s", from))
			}
			break
		}
		changed = append(changed, from, to)
		res.Paths = append(res.Paths, to)
	}
	// What was moved before an error is committed too.
	if len(changed) > 0 {
		moved := make(map[string]string, len(changed)/2)
		for i := 0; i < len(changed); i += 2 {
			moved[changed[i]] = changed[i+1]
		}
		var relinkErr error
		res.Relinked, relinkErr = relink(nb.Path, links, moved)
		if moveErr == nil {
			moveErr = relinkErr
		}
		msg := fmt.Sprintf("Moved %d Notes to %s", len(changed)/2, folderName(folder))
		if len(changed) == 2 {
			msg = fmt.Sprintf("Moved Note %s to %s", changed[0], changed[1])
		}
		if err := b.repo.Commit(relinkMessage(msg, res.Relinked), signature(nb), append(changed, res.Relinked...)...); err != nil {
			return nil, err
		}
	}
	if moveErr != nil {
		return nil, moveErr
	}
	return ok(res)
}

func folderName(folder string) string {
	if folder == "" {
		return "the top folder"
	}
	return folder
}

func (s *Service) ExportZip(ctx context.Context, req *connect.Request[v1.ExportZipRequest]) (*connect.Response[v1.ExportZipResponse], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	name := strings.Map(func(r rune) rune {
		if strings.ContainsRune(`/\:*?"<>|`, r) || r < ' ' {
			return '_'
		}
		return r
	}, strings.TrimSpace(nb.Name))
	if name == "" || name == "." || name == ".." {
		name = "notes"
	}
	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	err = filepath.WalkDir(nb.Path, func(full string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			if d.Name() == ".git" {
				return filepath.SkipDir
			}
			return nil
		}
		if !d.Type().IsRegular() || strings.HasSuffix(d.Name(), tmpSuffix) {
			return nil
		}
		fi, err := d.Info()
		if err != nil {
			return err
		}
		rel, _ := filepath.Rel(nb.Path, full)
		h, err := zip.FileInfoHeader(fi)
		if err != nil {
			return err
		}
		h.Name = name + "/" + filepath.ToSlash(rel)
		h.Method = zip.Deflate
		w, err := zw.CreateHeader(h)
		if err != nil {
			return err
		}
		f, err := os.Open(full)
		if err != nil {
			return err
		}
		defer f.Close()
		_, err = io.Copy(w, f)
		return err
	})
	if err == nil {
		err = zw.Close()
	}
	if err != nil {
		return nil, err
	}
	return ok(&v1.ExportZipResponse{
		Data:     buf.Bytes(),
		FileName: name + "-" + time.Now().Format("20060102") + ".zip",
	})
}
