package service

import (
	"archive/zip"
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"

	"connectrpc.com/connect"
	"gopkg.in/yaml.v3"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/keep"
	"github.com/kvth/githeft/internal/notes"
)

// keepExport is the files of a Keep export: the notes' .json files and
// everything else by base name, for the attachments.
type keepExport struct {
	notes []keepFile
	other map[string][]byte
	html  int
}

type keepFile struct {
	name string
	data []byte
}

func (e *keepExport) add(name string, data []byte) {
	base := path.Base(strings.ReplaceAll(name, "\\", "/"))
	switch strings.ToLower(path.Ext(base)) {
	case ".json":
		e.notes = append(e.notes, keepFile{name, data})
	case ".html":
		e.html++
	default:
		e.other[base] = data
	}
}

func (e *keepExport) addZip(data []byte) error {
	zr, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		return err
	}
	for _, f := range zr.File {
		if f.FileInfo().IsDir() {
			continue
		}
		rc, err := f.Open()
		if err != nil {
			return fmt.Errorf("%s: %w", f.Name, err)
		}
		data, err := io.ReadAll(io.LimitReader(rc, maxAttachment+1))
		rc.Close()
		if err != nil {
			return fmt.Errorf("%s: %w", f.Name, err)
		}
		if len(data) > maxAttachment {
			continue
		}
		e.add(f.Name, data)
	}
	return nil
}

// attachment finds a file a note attaches. Keep's .json sometimes names an
// image .jpeg that the export has as .jpg, or the other way round.
func (e *keepExport) attachment(name string) (string, []byte, bool) {
	base := path.Base(name)
	if data, ok := e.other[base]; ok {
		return base, data, true
	}
	stem := strings.TrimSuffix(base, path.Ext(base))
	for _, ext := range []string{".jpg", ".jpeg", ".png", ".gif", ".webp", ".3gp", ".m4a", ".mp4"} {
		if data, ok := e.other[stem+ext]; ok {
			return stem + ext, data, true
		}
	}
	return "", nil, false
}

func (s *Service) ImportKeep(ctx context.Context, req *connect.Request[v1.ImportKeepRequest]) (*connect.Response[v1.ImportKeepResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(m.Folder, true)
	if err != nil {
		return nil, err
	}
	export := &keepExport{other: map[string][]byte{}}
	for _, f := range m.Files {
		if strings.EqualFold(path.Ext(f.Name), ".zip") {
			if err := export.addZip(f.Data); err != nil {
				return nil, invalid("%s is no readable ZIP file: %v", f.Name, err)
			}
			continue
		}
		export.add(f.Name, f.Data)
	}
	if len(export.notes) == 0 {
		if export.html > 0 {
			return nil, invalid("the export has the notes only as HTML; export Keep again from Google Takeout, which now adds a .json file for each note")
		}
		return nil, invalid("no Keep notes found: choose the .zip from Google Takeout, or the .json files in its Keep folder")
	}
	sort.Slice(export.notes, func(i, j int) bool { return export.notes[i].name < export.notes[j].name })

	opts := noteOptions(nb)(path.Join(folder, "note"))
	ext := extensions(nb)[0]
	res := &v1.ImportKeepResponse{}
	var written []string
	used := map[string]string{} // attachment name in the export to its path here
	for _, f := range export.notes {
		n, err := keep.Parse(f.data)
		if errors.Is(err, keep.ErrNotKeep) {
			continue // Takeout puts other .json files next to the notes
		} else if err != nil {
			res.Problems = append(res.Problems, fmt.Sprintf("%s: %v", path.Base(f.name), err))
			continue
		}
		if n.Trashed {
			res.Trashed++
			continue
		}
		var links []string
		for _, a := range n.Attachments {
			name, data, found := export.attachment(a)
			if !found {
				res.Problems = append(res.Problems, fmt.Sprintf("%s: the attached %s is not in the export", path.Base(f.name), a))
				continue
			}
			rel, done := used[name]
			if !done {
				rel = unique(nb.Path, path.Join(folder, name), " ")
				if err := writeFile(nb.Path, rel, data); err != nil {
					return nil, s.keepFailed(nb, b, written, err)
				}
				used[name] = rel
				written = append(written, rel)
				res.Attachments++
			}
			links = append(links, path.Base(rel))
		}
		body := n.Body(links)
		text := notes.NewDated(body, n.Labels, n.Created, n.Edited, opts)
		doc := notes.Parse(text)
		if n.Pinned {
			doc.Set("pinned", "true")
		}
		if n.Archived {
			doc.Set("archived", "true")
		}
		if n.Color != "" {
			doc.Set("color", n.Color)
		}
		if n.Items != nil {
			doc.Set("type", notes.TypeChecklist)
		}
		if title := untitled(n); title != "" {
			doc.Set("title", title)
		}
		// A blank line after front matter that was added here.
		if !notes.Parse(text).HasFront && doc.Body != "" {
			doc.Body = "\n" + doc.Body
		}
		rel := unique(nb.Path, path.Join(folder, notes.FileName(body, true, n.Created, ext)), "_")
		if err := writeFile(nb.Path, rel, []byte(doc.String())); err != nil {
			return nil, s.keepFailed(nb, b, written, err)
		}
		// Without dates in the front matter the file's time stands in.
		os.Chtimes(filepath.Join(nb.Path, filepath.FromSlash(rel)), n.Edited, n.Edited)
		written = append(written, rel)
		res.Imported++
	}
	if len(written) > 0 {
		msg := fmt.Sprintf("Imported %d Notes from Google Keep", res.Imported)
		if err := b.repo.Commit(msg, signature(nb), written...); err != nil {
			return nil, err
		}
	}
	if res.Imported == 0 && res.Trashed == 0 && len(res.Problems) == 0 {
		return nil, invalid("no Keep notes found in the .json files")
	}
	return ok(res)
}

// untitled gives a note without a title one for the list, from the start of
// its text, as YAML; "" for notes with a title.
func untitled(n keep.Note) string {
	if n.Title != "" {
		return ""
	}
	first := n.Text
	if first == "" && len(n.Items) > 0 {
		first = n.Items[0].Text
	}
	first, _, _ = strings.Cut(strings.TrimSpace(first), "\n")
	if first = strings.TrimSpace(first); first == "" {
		return ""
	}
	if r := []rune(first); len(r) > 60 {
		first = strings.TrimSpace(string(r[:60])) + "…"
	}
	out, err := yaml.Marshal(first)
	if err != nil {
		return ""
	}
	return strings.TrimSpace(string(out))
}

// keepFailed commits what an import wrote before failing, so the notebook
// has no loose files, and returns err.
func (s *Service) keepFailed(nb config.Notebook, b *book, written []string, err error) error {
	if len(written) > 0 {
		b.repo.Commit("Imported Notes from Google Keep (incomplete)", signature(nb), written...)
	}
	return err
}
