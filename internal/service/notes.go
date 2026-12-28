package service

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path"
	"path/filepath"
	"runtime"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/notes"
)

// noteCache keeps the parsed summary of each note until its file changes, so
// listing a notebook only reads the files that changed.
type noteCache struct {
	mu      sync.Mutex
	entries map[string]cacheEntry
}

type cacheEntry struct {
	modTime time.Time
	size    int64
	opts    notes.Options
	info    notes.Info
}

// reset forgets every note, for when many files changed at once.
func (c *noteCache) reset() {
	c.mu.Lock()
	c.entries = nil
	c.mu.Unlock()
}

func (c *noteCache) get(rel, full string, fi fs.FileInfo, o notes.Options) (notes.Info, error) {
	c.mu.Lock()
	e, ok := c.entries[rel]
	c.mu.Unlock()
	if ok && e.modTime.Equal(fi.ModTime()) && e.size == fi.Size() && e.opts == o {
		return e.info, nil
	}
	data, err := os.ReadFile(full)
	if err != nil {
		return notes.Info{}, err
	}
	info := notes.Describe(rel, string(data), fi.ModTime(), o)
	c.mu.Lock()
	if c.entries == nil {
		c.entries = map[string]cacheEntry{}
	}
	c.entries[rel] = cacheEntry{fi.ModTime(), fi.Size(), o, info}
	c.mu.Unlock()
	return info, nil
}

// noteFile is a note found walking a notebook, with how it is read.
type noteFile struct {
	rel, full string
	fi        fs.FileInfo
	opts      notes.Options
	ignored   bool
}

// described is a note's summary, or why it could not be read.
type described struct {
	info notes.Info
	err  error
}

// describe summarises files, in their order: from the cache where it has
// them, the others read on several goroutines, as opening a notebook reads
// all of its notes.
func (c *noteCache) describe(files []noteFile) []described {
	out := make([]described, len(files))
	var next atomic.Int64
	var wg sync.WaitGroup
	for range min(runtime.GOMAXPROCS(0), len(files)) {
		wg.Go(func() {
			for {
				i := int(next.Add(1) - 1)
				if i >= len(files) {
					return
				}
				f := files[i]
				out[i].info, out[i].err = c.get(f.rel, f.full, f.fi, f.opts)
			}
		})
	}
	wg.Wait()
	return out
}

// notes lists the notes of a notebook, without the hidden and ignored ones.
func (b *book) notes(nb config.Notebook) ([]noteFile, error) {
	var files []noteFile
	opts := noteOptions(nb)
	err := walk(nb.Path, extensions(nb), func(rel, full string, fi fs.FileInfo) {
		files = append(files, noteFile{rel: rel, full: full, fi: fi, opts: opts(rel)})
	}, nil)
	return files, err
}

// noteOptions returns how the notes of a notebook are read and written, by
// their paths: the folders they are in may have their own settings.
func noteOptions(nb config.Notebook) func(rel string) notes.Options {
	return newSettingsTree(nb).options
}

// noteOptionsOf is how notes with the note settings of nb are read and
// written.
func noteOptionsOf(nb config.Notebook) notes.Options {
	fm := nb.FrontMatter
	return notes.Options{
		TitleFrom:     nb.TitleFrom,
		CreatedKey:    fm.CreatedKey,
		ModifiedKey:   fm.ModifiedKey,
		TagsKey:       fm.TagsKey,
		DateLayout:    dateLayouts[fm.DateFormat],
		NoFrontMatter: fm.Disabled,
		Extra:         fm.Extra,
	}
}

// dateLayouts maps the date formats of the config to notes.FormatTime
// layouts.
var dateLayouts = map[string]string{
	"":            "",
	"iso8601":     "",
	"iso8601zone": time.RFC3339,
	"unix":        "unix",
	"unixms":      "unixms",
	"date":        "2006-01-02",
	"none":        notes.DateNone,
}

// extensions are the extensions of a notebook's notes, the first being the
// one new notes get.
func extensions(nb config.Notebook) []string {
	if len(nb.NoteExtensions) == 0 {
		return notes.Extensions
	}
	return nb.NoteExtensions
}

// cleanPath checks a path from the app: relative, inside the notebook, not
// in .git. folder allows the empty path for the root.
func cleanPath(p string, folder bool) (string, error) {
	p = strings.Trim(strings.ReplaceAll(p, "\\", "/"), "/")
	if p == "" {
		if folder {
			return "", nil
		}
		return "", invalid("empty path")
	}
	c := path.Clean(p)
	if c == "." || c == ".." || strings.HasPrefix(c, "../") {
		return "", invalid("%q is outside the notebook", p)
	}
	for _, part := range strings.Split(c, "/") {
		if part == ".git" {
			return "", invalid("%q is inside .git", p)
		}
	}
	return c, nil
}

func revision(data []byte) string {
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:8])
}

func summary(rel string, info notes.Info) *v1.NoteSummary {
	return &v1.NoteSummary{
		Path:     rel,
		Title:    info.Title,
		Excerpt:  info.Excerpt,
		Tags:     info.Tags,
		Created:  info.Created.Unix(),
		Modified: info.Modified.Unix(),
		Conflict: info.Conflict,
		Pinned:   info.Pinned,
		Type:     typeToProto(info.Type),
		Archived: info.Archived,
		Color:    info.Color,
		Reminder: reminderToProto(info.Reminder),
	}
}

func reminderToProto(r *notes.Reminder) *v1.Reminder {
	if r == nil {
		return nil
	}
	return &v1.Reminder{
		Text:      r.Text,
		Year:      int32(r.Year),
		Month:     int32(r.Month),
		Day:       int32(r.Day),
		Hour:      int32(r.Hour),
		Minute:    int32(r.Minute),
		HasZone:   r.HasZone,
		UtcOffset: int32(r.Zone),
		Every:     int32(r.Every),
		Unit:      r.Unit,
		Weekdays:  r.Weekdays,
	}
}

func typeToProto(t string) v1.NoteType {
	switch t {
	case notes.TypeChecklist:
		return v1.NoteType_NOTE_TYPE_CHECKLIST
	case notes.TypeJournal:
		return v1.NoteType_NOTE_TYPE_JOURNAL
	}
	return v1.NoteType_NOTE_TYPE_MARKDOWN
}

func typeFromProto(t v1.NoteType) string {
	switch t {
	case v1.NoteType_NOTE_TYPE_CHECKLIST:
		return notes.TypeChecklist
	case v1.NoteType_NOTE_TYPE_JOURNAL:
		return notes.TypeJournal
	}
	return ""
}

// walk calls fn for every note (a file with one of the extensions exts),
// skipping hidden files and folders, and those git ignores.
func walk(root string, exts []string, fn func(rel, full string, fi fs.FileInfo), dir func(rel string)) error {
	var inDir func(string, bool)
	if dir != nil {
		inDir = func(rel string, _ bool) { dir(rel) }
	}
	return walkNotes(root, exts, false, func(rel, full string, fi fs.FileInfo, _ bool) { fn(rel, full, fi) }, inDir)
}

// hiddenName tells whether a file or folder is hidden: its name starts with
// a dot.
func hiddenName(name string) bool { return strings.HasPrefix(name, ".") }

// neverShown are the hidden folders that stay hidden even when hidden files
// are shown: git's own, and the trash, which has a place of its own.
func neverShown(name string) bool { return name == ".git" || name == trashDir }

// walkNotes is walk, with the hidden files and folders too when hidden is
// true, except those neverShown, and the ignored ones, which it says.
func walkNotes(
	root string,
	exts []string,
	hidden bool,
	fn func(rel, full string, fi fs.FileInfo, ignored bool),
	dir func(rel string, ignored bool),
) error {
	ig := newIgnores(root)
	return filepath.WalkDir(root, func(full string, d fs.DirEntry, err error) error {
		if err != nil {
			if full == root {
				return err
			}
			return nil
		}
		rel, _ := filepath.Rel(root, full)
		rel = filepath.ToSlash(rel)
		if rel == "." {
			return nil
		}
		if hiddenName(d.Name()) && (!hidden || neverShown(d.Name())) {
			if d.IsDir() {
				return filepath.SkipDir
			}
			return nil
		}
		ignored := ig.match(rel, d.IsDir())
		if ignored && !hidden {
			if d.IsDir() {
				return filepath.SkipDir
			}
			return nil
		}
		if d.IsDir() {
			ig.enter(rel)
			if dir != nil {
				dir(rel, ignored)
			}
			return nil
		}
		if !notes.IsNote(d.Name(), exts) {
			return nil
		}
		fi, err := d.Info()
		if err == nil {
			fn(rel, full, fi, ignored)
		}
		return nil
	})
}

func (s *Service) ListNotes(ctx context.Context, req *connect.Request[v1.ListNotesRequest]) (*connect.Response[v1.ListNotesResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(m.Folder, true)
	if err != nil {
		return nil, err
	}
	query := strings.TrimSpace(m.Query)
	find, err := parseSearch(query)
	if err != nil {
		return nil, err
	}
	tag := strings.ToLower(strings.TrimPrefix(strings.TrimSpace(m.Tag), "#"))

	res := &v1.ListNotesResponse{}
	folders := map[string]*v1.Folder{}
	inFolder := func(rel string) bool {
		dir := path.Dir(rel)
		if dir == "." {
			dir = ""
		}
		if m.Recursive {
			return folder == "" || dir == folder || strings.HasPrefix(dir, folder+"/")
		}
		return dir == folder
	}
	exts, opts := extensions(nb), noteOptions(nb)
	var files []noteFile
	err = walkNotes(nb.Path, exts, m.Hidden, func(rel, full string, fi fs.FileInfo, ignored bool) {
		// Count notes for every folder they are in, for the folder list.
		for dir := path.Dir(rel); dir != "."; dir = path.Dir(dir) {
			if f := folders[dir]; f != nil {
				f.NoteCount++
			}
		}
		if inFolder(rel) {
			files = append(files, noteFile{rel, full, fi, opts(rel), ignored})
		}
	}, func(rel string, ignored bool) {
		folders[rel] = &v1.Folder{Path: rel, Ignored: ignored}
	})
	if err != nil {
		return nil, err
	}
	for i, d := range b.cache.describe(files) {
		rel, full, info := files[i].rel, files[i].full, d.info
		if d.err != nil {
			continue
		}
		if tag != "" && !hasTag(info.Tags, tag) {
			continue
		}
		switch m.Archived {
		case v1.ArchiveFilter_ARCHIVE_FILTER_UNSPECIFIED:
			if info.Archived {
				continue
			}
		case v1.ArchiveFilter_ARCHIVE_FILTER_ONLY:
			if !info.Archived {
				continue
			}
		}
		if find != nil && !find.match(&searchDoc{rel: rel, full: full, info: info}) {
			continue
		}
		s := summary(rel, info)
		s.Ignored = files[i].ignored
		res.Notes = append(res.Notes, s)
	}
	for rel, f := range folders {
		parent := path.Dir(rel)
		if parent == "." {
			parent = ""
		}
		if m.Recursive || parent == folder {
			res.Folders = append(res.Folders, f)
		}
	}
	sort.Slice(res.Folders, func(i, j int) bool { return res.Folders[i].Path < res.Folders[j].Path })
	sortNotes(res.Notes, m.Sort, m.Reverse)
	if !m.Recursive && query == "" && tag == "" {
		res.Files = listFiles(nb.Path, folder, exts, m.Hidden)
		res.FolderNote = folderNote(nb.Path, folder, exts)
	}
	return ok(res)
}

// folderNote finds the note that describes a folder, as git hosts show it
// below the files: README.md (any case, any note extension), else index.md.
func folderNote(root, folder string, exts []string) string {
	entries, _ := os.ReadDir(filepath.Join(root, filepath.FromSlash(folder)))
	for _, stem := range []string{"readme", "index"} {
		for _, e := range entries {
			name := e.Name()
			if e.Type().IsRegular() && notes.IsNote(name, exts) && strings.EqualFold(strings.TrimSuffix(name, path.Ext(name)), stem) {
				return path.Join(folder, name)
			}
		}
	}
	return ""
}

// listFiles returns the files in one folder that are not notes, sorted by
// name; hidden and ignored ones only when hidden is true.
func listFiles(root, folder string, exts []string, hidden bool) []*v1.FileInfo {
	entries, _ := os.ReadDir(filepath.Join(root, filepath.FromSlash(folder)))
	ig := ignoresFor(root, folder)
	var files []*v1.FileInfo
	for _, e := range entries {
		name := e.Name()
		if !e.Type().IsRegular() || (hiddenName(name) && !hidden) || strings.HasSuffix(name, tmpSuffix) || notes.IsNote(name, exts) {
			continue
		}
		rel := path.Join(folder, name)
		ignored := ig.match(rel, false)
		if ignored && !hidden {
			continue
		}
		fi, err := e.Info()
		if err != nil {
			continue
		}
		files = append(files, &v1.FileInfo{Path: rel, Size: fi.Size(), Ignored: ignored})
	}
	return files
}

func hasTag(tags []string, tag string) bool {
	for _, t := range tags {
		if notes.TagMatches(t, tag) {
			return true
		}
	}
	return false
}

func sortNotes(list []*v1.NoteSummary, order v1.SortOrder, reverse bool) {
	sort.SliceStable(list, func(i, j int) bool {
		a, b := list[i], list[j]
		if reverse {
			a, b = b, a
		}
		switch order {
		case v1.SortOrder_SORT_ORDER_CREATED_DESC:
			if a.Created != b.Created {
				return a.Created > b.Created
			}
		case v1.SortOrder_SORT_ORDER_TITLE_ASC:
			if at, bt := strings.ToLower(a.Title), strings.ToLower(b.Title); at != bt {
				return at < bt
			}
		case v1.SortOrder_SORT_ORDER_PATH_ASC:
		default:
			if a.Modified != b.Modified {
				return a.Modified > b.Modified
			}
		}
		return a.Path < b.Path
	})
}

func (s *Service) readNote(nb config.Notebook, rel string) (*v1.Note, []byte, error) {
	full := filepath.Join(nb.Path, filepath.FromSlash(rel))
	fi, err := os.Stat(full)
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no note %s", rel))
	} else if err != nil {
		return nil, nil, err
	}
	data, err := os.ReadFile(full)
	if err != nil {
		return nil, nil, err
	}
	raw := string(data)
	settings := newSettingsTree(nb)
	opts := settings.options(rel)
	doc := notes.Parse(raw)
	note := &v1.Note{
		Summary:         summary(rel, notes.Describe(rel, raw, fi.ModTime(), opts)),
		Body:            doc.Body,
		Raw:             raw,
		Revision:        revision(data),
		FrontMatterTags: doc.Tags(opts.Tags()),
		ConflictCopies:  conflictCopies(nb.Path, rel),
		Editor:          settings.editor(rel, doc),
	}
	if of, ok := conflictOf(rel); ok {
		if _, err := os.Stat(filepath.Join(nb.Path, filepath.FromSlash(of))); err == nil {
			note.ConflictOf = of
		}
	}
	return note, data, nil
}

func (s *Service) GetNote(ctx context.Context, req *connect.Request[v1.GetNoteRequest]) (*connect.Response[v1.Note], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	note, _, err := s.readNote(nb, rel)
	if err != nil {
		return nil, err
	}
	if w, ok := web(nb); ok && !b.repo.Detached() {
		note.WebUrl = w.File(b.repo.Branch(), rel)
	}
	return ok(note)
}

func (s *Service) SaveNote(ctx context.Context, req *connect.Request[v1.SaveNoteRequest]) (*connect.Response[v1.SaveNoteResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	author := signature(nb)
	now := time.Now()
	res := &v1.SaveNoteResponse{}
	settings := newSettingsTree(nb)

	if m.Path == "" {
		folder := m.Folder
		if folder == "" {
			folder = nb.DefaultFolder
		}
		if folder, err = cleanPath(folder, true); err != nil {
			return nil, err
		}
		here := settings.at(folder).nb
		byTitle := here.NewNoteName != "datetime" && m.Type != v1.NoteType_NOTE_TYPE_JOURNAL
		body := m.Content
		if m.Raw {
			body = notes.Parse(m.Content).Body
		}
		name := notes.FileName(body, byTitle, now, extensions(nb)[0])
		rel := unique(nb.Path, path.Join(folder, name), "_")
		text := m.Content
		if !m.Raw {
			var tags []string
			if m.Tags != nil {
				tags = m.Tags.Tags
			}
			text = notes.New(m.Content, tags, now, noteOptionsOf(here))
			if t := typeFromProto(m.Type); t != "" {
				doc := notes.Parse(text)
				doc.Set("type", t)
				text = doc.String()
			}
		}
		if err := writeFile(nb.Path, rel, []byte(text)); err != nil {
			return nil, err
		}
		if err := b.repo.Commit("Added Note "+rel, author, rel); err != nil {
			return nil, err
		}
		if res.Note, _, err = s.readNote(nb, rel); err != nil {
			return nil, err
		}
		return ok(res)
	}

	rel, err := cleanPath(m.Path, false)
	if err != nil {
		return nil, err
	}
	current, data, err := s.readNote(nb, rel)
	if err != nil {
		return nil, err
	}
	content := m.Content
	if m.BaseRevision != "" && m.BaseRevision != current.Revision {
		// The file changed while the note was open, by a sync or another
		// editor: merge both edits, or keep ours and save theirs aside.
		theirs := current.Body
		if m.Raw {
			theirs = current.Raw
		}
		if merged, okMerge := notes.Merge(m.BaseContent, content, theirs, settings.options(rel)); okMerge {
			content = merged
		} else {
			ext := path.Ext(rel)
			copyRel := unique(nb.Path, strings.TrimSuffix(rel, ext)+notes.ConflictMarker+now.Format("20060102-150405")+ext, " ")
			if err := writeFile(nb.Path, copyRel, data); err != nil {
				return nil, err
			}
			if err := b.repo.Commit(conflictCommit(b, copyRel, rel, m.BaseRevision), author, copyRel); err != nil {
				return nil, err
			}
			res.ConflictCopy = copyRel
		}
	}

	var text string
	if m.Raw {
		text = content
	} else {
		opts := settings.options(rel)
		doc := notes.Parse(current.Raw)
		doc.Body = content
		if m.Tags != nil {
			doc.SetTags(opts.Tags(), m.Tags.Tags)
		}
		if doc.String() != current.Raw {
			doc.Touch(now, opts)
		}
		text = doc.String()
	}
	if text != current.Raw {
		if err := writeFile(nb.Path, rel, []byte(text)); err != nil {
			return nil, err
		}
		if err := b.repo.Commit("Updated Note "+rel, author, rel); err != nil {
			return nil, err
		}
	}
	if res.Note, _, err = s.readNote(nb, rel); err != nil {
		return nil, err
	}
	return ok(res)
}

// unique appends sep and 2, 3, … to the name until no file has it.
func unique(root, rel, sep string) string {
	ext := path.Ext(rel)
	stem := strings.TrimSuffix(rel, ext)
	for i := 2; ; i++ {
		if _, err := os.Lstat(filepath.Join(root, filepath.FromSlash(rel))); errors.Is(err, os.ErrNotExist) {
			return rel
		}
		rel = fmt.Sprintf("%s%s%d%s", stem, sep, i, ext)
	}
}

// tmpSuffix marks a file while it is written.
const tmpSuffix = ".githeft-tmp"

func writeFile(root, rel string, data []byte) error {
	full := filepath.Join(root, filepath.FromSlash(rel))
	if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
		return err
	}
	tmp := full + tmpSuffix
	if err := os.WriteFile(tmp, data, 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, full)
}

func (s *Service) RenameNote(ctx context.Context, req *connect.Request[v1.RenameNoteRequest]) (*connect.Response[v1.RenameNoteResponse], error) {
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
	if !notes.IsNote(to, extensions(nb)) {
		to += path.Ext(from)
	}
	if from == to {
		note, _, err := s.readNote(nb, from)
		if err != nil {
			return nil, err
		}
		return ok(&v1.RenameNoteResponse{Note: note})
	}
	links, err := b.linkState(nb)
	if err != nil {
		return nil, err
	}
	fromFull := filepath.Join(nb.Path, filepath.FromSlash(from))
	toFull := filepath.Join(nb.Path, filepath.FromSlash(to))
	if _, err := os.Lstat(toFull); err == nil {
		return nil, connect.NewError(connect.CodeAlreadyExists, fmt.Errorf("%s already exists", to))
	}
	if err := os.MkdirAll(filepath.Dir(toFull), 0o755); err != nil {
		return nil, err
	}
	if err := os.Rename(fromFull, toFull); err != nil {
		if errors.Is(err, os.ErrNotExist) {
			return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no note %s", from))
		}
		return nil, err
	}
	relinked, relinkErr := relink(nb.Path, links, map[string]string{from: to})
	msg := fmt.Sprintf("Renamed Note %s to %s", from, to)
	if path.Dir(from) != path.Dir(to) {
		msg = fmt.Sprintf("Moved Note %s to %s", from, to)
	}
	if err := b.repo.Commit(relinkMessage(msg, relinked), signature(nb), append([]string{from, to}, relinked...)...); err != nil {
		return nil, err
	}
	if relinkErr != nil {
		return nil, relinkErr
	}
	note, _, err := s.readNote(nb, to)
	if err != nil {
		return nil, err
	}
	return ok(&v1.RenameNoteResponse{Note: note, Relinked: relinked})
}

func (s *Service) DeleteNote(ctx context.Context, req *connect.Request[v1.DeleteNoteRequest]) (*connect.Response[v1.DeleteNoteResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	paths := req.Msg.Paths
	if len(paths) == 0 {
		paths = []string{req.Msg.Path}
	}
	var rels []string
	for _, p := range paths {
		rel, err := cleanPath(p, false)
		if err != nil {
			return nil, err
		}
		if fi, err := os.Lstat(filepath.Join(nb.Path, filepath.FromSlash(rel))); err == nil && fi.IsDir() {
			return nil, invalid("%s is a folder", rel)
		}
		rels = append(rels, rel)
	}
	res := &v1.DeleteNoteResponse{}
	var changed []string
	for _, rel := range rels {
		to, err := moveToTrash(nb.Path, rel, extensions(nb))
		if errors.Is(err, os.ErrNotExist) {
			if len(paths) == 1 {
				return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no note %s", rel))
			}
			// Gone already, maybe deleted elsewhere: nothing to keep.
			res.TrashPaths = append(res.TrashPaths, "")
			changed = append(changed, rel)
			continue
		} else if err != nil {
			return nil, err
		}
		res.TrashPaths = append(res.TrashPaths, to)
		changed = append(changed, rel)
		if to != "" {
			changed = append(changed, path.Join(trashDir, to))
		}
	}
	var msg string
	switch {
	case len(rels) > 1:
		msg = fmt.Sprintf("Moved %d Notes to the trash", len(rels))
	case notes.IsNote(rels[0], extensions(nb)):
		msg = "Moved Note " + rels[0] + " to the trash"
	default:
		msg = "Moved " + rels[0] + " to the trash"
	}
	if err := b.repo.Commit(msg, signature(nb), changed...); err != nil {
		return nil, err
	}
	return ok(res)
}

func (s *Service) CreateFolder(ctx context.Context, req *connect.Request[v1.CreateFolderRequest]) (*connect.Response[v1.CreateFolderResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(req.Msg.Path, false)
	if err != nil {
		return nil, err
	}
	// git does not keep empty folders; .gitkeep makes the folder reach the
	// other devices.
	keep := path.Join(rel, ".gitkeep")
	if err := writeFile(nb.Path, keep, nil); err != nil {
		return nil, err
	}
	if err := b.repo.Commit("Added Folder "+rel, signature(nb), keep); err != nil {
		return nil, err
	}
	return ok(&v1.CreateFolderResponse{})
}

func (s *Service) UpdateNoteMeta(ctx context.Context, req *connect.Request[v1.UpdateNoteMetaRequest]) (*connect.Response[v1.Note], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(m.Path, false)
	if err != nil {
		return nil, err
	}
	current, _, err := s.readNote(nb, rel)
	if err != nil {
		return nil, err
	}
	doc := notes.Parse(current.Raw)
	var what []string
	if m.Archived != nil {
		if *m.Archived {
			doc.Set("archived", "true")
			what = append(what, "Archived")
		} else {
			doc.Delete("archived")
			what = append(what, "Unarchived")
		}
	}
	if m.Color != nil {
		color := strings.ToLower(strings.TrimSpace(*m.Color))
		if color == "" || color == "default" {
			doc.Delete("color")
		} else if !colorName.MatchString(color) {
			return nil, invalid("%q is no colour", *m.Color)
		} else {
			doc.Set("color", color)
		}
		what = append(what, "Changed colour of")
	}
	if m.Pinned != nil {
		if *m.Pinned {
			doc.Set("pinned", "true")
			what = append(what, "Pinned")
		} else {
			doc.Delete("pinned")
			what = append(what, "Unpinned")
		}
	}
	if m.Remind != nil {
		remind := strings.TrimSpace(*m.Remind)
		if remind == "" {
			doc.Delete(notes.RemindKey)
			what = append(what, "Removed reminder of")
		} else if _, ok := notes.ParseReminder(remind); !ok {
			return nil, invalid("%q is no date to remind on", remind)
		} else {
			doc.Set(notes.RemindKey, remind)
			what = append(what, "Set reminder of")
		}
	}
	if m.Type != nil {
		doc.Delete("editorType")
		if t := typeFromProto(*m.Type); t != "" {
			doc.Set("type", t)
		} else {
			doc.Delete("type")
		}
		what = append(what, "Changed type of")
	}
	if text := doc.String(); text != current.Raw && len(what) > 0 {
		if err := writeFile(nb.Path, rel, []byte(text)); err != nil {
			return nil, err
		}
		if err := b.repo.Commit(strings.Join(what, ", ")+" Note "+rel, signature(nb), rel); err != nil {
			return nil, err
		}
	}
	note, _, err := s.readNote(nb, rel)
	if err != nil {
		return nil, err
	}
	return ok(note)
}
