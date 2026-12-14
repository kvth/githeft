package server

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing/object"
	"google.golang.org/protobuf/proto"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestFolderSettings(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	write := func(rel, text string) {
		t.Helper()
		full := filepath.Join(nb.Path, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	read := func(rel string) string {
		data, _ := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
		return string(data)
	}
	get := func(rel string) *v1.Note {
		t.Helper()
		res, err := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: rel}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	folder := func(dir string) *v1.GetFolderSettingsResponse {
		t.Helper()
		res, err := c.GetFolderSettings(ctx, connect.NewRequest(&v1.GetFolderSettingsRequest{NotebookId: nb.Id, Folder: dir}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	set := func(dir string, s *v1.FolderSettings) *v1.GetFolderSettingsResponse {
		t.Helper()
		res, err := c.SetFolderSettings(ctx, connect.NewRequest(&v1.SetFolderSettingsRequest{NotebookId: nb.Id, Folder: dir, Settings: s}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	clean := func(what string) {
		t.Helper()
		st, err := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
		if err != nil || st.Msg.PendingChanges != 0 {
			t.Errorf("%s left uncommitted changes: %v %v", what, st, err)
		}
	}

	// The notebook takes titles from the front matter; the journal names
	// new notes by date and time and takes titles from the file names.
	nb.TitleFrom = v1.TitleFrom_TITLE_FROM_FRONT_MATTER
	if _, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: nb})); err != nil {
		t.Fatal(err)
	}
	if _, err := c.CreateFolder(ctx, connect.NewRequest(&v1.CreateFolderRequest{NotebookId: nb.Id, Path: "journal/work"})); err != nil {
		t.Fatal(err)
	}
	res := set("journal", &v1.FolderSettings{
		NewNoteName: v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME.Enum(),
		TitleFrom:   v1.TitleFrom_TITLE_FROM_FILE_NAME.Enum(),
		DateFormat:  v1.DateFormat_DATE_FORMAT_DATE.Enum(),
		Editor:      &v1.EditorSettings{FormatOnSave: proto.Bool(true), ListMarker: proto.String("*")},
	})
	clean("setting a folder's settings")
	want := "# Settings for the notes in this folder and its subfolders, set in Githeft.\n\n" +
		"version: 2\nnewNoteName: datetime\ntitleFrom: filename\nfrontMatter:\n  dateFormat: date\neditor:\n  formatOnSave: true\n  listMarker: '*'\n"
	if got := read("journal/.githeft.yaml"); got != want {
		t.Errorf("journal/.githeft.yaml:\n%s", got)
	}
	if res.Own.GetNewNoteName() != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME || res.Own.TitleFrom == nil || res.Own.CreatedKey != nil ||
		res.Own.Editor.GetListMarker() != "*" || res.Own.Editor.AlignTables != nil {
		t.Errorf("own: %v", res.Own)
	}
	if res.Inherited.GetTitleFrom() != v1.TitleFrom_TITLE_FROM_FRONT_MATTER || res.InheritedFrom["titleFrom"] != ".githeft.yaml" ||
		res.Inherited.GetNewNoteName() != v1.NewNoteName_NEW_NOTE_NAME_TITLE || res.InheritedFrom["newNoteName"] != "" ||
		!res.Inherited.Editor.GetAlignTables() || res.Inherited.Editor.GetIndentSize() != 4 {
		t.Errorf("inherited: %v %v", res.Inherited, res.InheritedFrom)
	}

	// The subfolder inherits from the journal.
	sub := folder("journal/work")
	if sub.Inherited.GetTitleFrom() != v1.TitleFrom_TITLE_FROM_FILE_NAME || sub.InheritedFrom["titleFrom"] != "journal/.githeft.yaml" ||
		sub.InheritedFrom["editor.listMarker"] != "journal/.githeft.yaml" || !sub.Inherited.Editor.GetFormatOnSave() {
		t.Errorf("subfolder: %v %v", sub.Inherited, sub.InheritedFrom)
	}

	top := save(t, c, nb.Id, "", "# Heading\n")
	deep := save(t, c, nb.Id, "journal/work", "# Heading\n")
	if top != "heading.md" || strings.Contains(deep, "eading") {
		t.Errorf("new notes: %s %s", top, deep)
	}
	write(top, "---\ntitle: Top title\n---\n# Heading\n")
	if got := get(top).Summary.Title; got != "Top title" {
		t.Errorf("title in the root: %q", got)
	}
	if got := get(deep).Summary.Title; got != strings.TrimSuffix(filepath.Base(deep), ".md") {
		t.Errorf("title in the journal: %q", got)
	}
	if raw := get(deep).Raw; !strings.Contains(raw, "created: "+time.Now().Format("2006-01-02")+"\n") {
		t.Errorf("dates in the journal:\n%s", raw)
	}
	titles := map[string]string{}
	notes, err := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: nb.Id, Recursive: true}))
	if err != nil {
		t.Fatal(err)
	}
	for _, n := range notes.Msg.Notes {
		titles[n.Path] = n.Title
	}
	if titles[top] != "Top title" || titles[deep] != strings.TrimSuffix(filepath.Base(deep), ".md") {
		t.Errorf("listed titles: %v", titles)
	}

	// Editor settings: .editorconfig, then the settings files, then the
	// note's front matter.
	write(".editorconfig", "root = true\n[*.md]\nindent_style = tab\ntrim_trailing_whitespace = true\nindent_size = 2\n")
	set("", &v1.FolderSettings{Editor: &v1.EditorSettings{TrimTrailingWhitespace: proto.Bool(false), FinalNewline: proto.Bool(true)}})
	if f := read(".githeft.yaml"); !strings.Contains(f, "titleFrom: frontmatter") || !strings.Contains(f, "editor:\n  trimTrailingWhitespace: false\n  finalNewline: true\n") {
		t.Errorf(".githeft.yaml:\n%s", f)
	}
	e := get(top).Editor
	if !e.GetIndentWithTabs() || e.GetIndentSize() != 2 || e.GetTrimTrailingWhitespace() || !e.GetFinalNewline() ||
		!e.GetAlignTables() || e.GetFormatOnSave() || e.ListMarker != nil {
		t.Errorf("editor in the root: %v", e)
	}
	e = get(deep).Editor
	if !e.GetFormatOnSave() || e.GetListMarker() != "*" || !e.GetIndentWithTabs() {
		t.Errorf("editor in the journal: %v", e)
	}
	write(deep, "---\ngithheft: no\ngithEFT: no\ngitheft:\n  alignTables: false\n  listMarker: '-'\n  indentSize: 99\n---\n# Heading\n")
	e = get(deep).Editor
	if e.GetAlignTables() || e.GetListMarker() != "-" || e.GetIndentSize() != 2 {
		t.Errorf("editor with front matter: %v", e)
	}
	root := folder("")
	if root.Own.NewNoteName != nil || root.Own.TitleFrom != nil || root.Own.Editor.GetTrimTrailingWhitespace() || root.Own.Editor.TrimTrailingWhitespace == nil ||
		!root.Inherited.Editor.GetTrimTrailingWhitespace() || root.InheritedFrom["editor.trimTrailingWhitespace"] != ".editorconfig" {
		t.Errorf("root: %v %v %v", root.Own, root.Inherited, root.InheritedFrom)
	}

	// Comments and unknown keys stay when the app changes a file; invalid
	// values count as unset.
	write("journal/.githeft.yaml", "# Mine.\nversion: 2\nnewNoteName: datetime # keep\nfuture: kept\ntitleFrom: bogus\neditor:\n  indentSize: lots\n")
	res = folder("journal")
	if res.Own.TitleFrom != nil || res.Own.Editor.IndentSize != nil || res.Own.GetNewNoteName() != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME {
		t.Errorf("with invalid values: %v", res.Own)
	}
	res.Own.TitleFrom = v1.TitleFrom_TITLE_FROM_HEADING.Enum()
	set("journal", res.Own)
	if got, want := read("journal/.githeft.yaml"), "# Mine.\nversion: 2\nnewNoteName: datetime # keep\nfuture: kept\ntitleFrom: heading\n"; got != want {
		t.Errorf("rewritten:\n%s", got)
	}
	// Setting nothing removes the file, but not what it has that the app
	// does not know.
	set("journal", &v1.FolderSettings{})
	if got := read("journal/.githeft.yaml"); got != "# Mine.\nversion: 2\nfuture: kept\n" {
		t.Errorf("cleared:\n%s", got)
	}
	write("journal/.githeft.yaml", "titleFrom: filename\n")
	set("journal", &v1.FolderSettings{})
	if _, err := os.Stat(filepath.Join(nb.Path, "journal", ".githeft.yaml")); !os.IsNotExist(err) {
		t.Errorf("file left: %v", err)
	}

	if _, err := c.SetFolderSettings(ctx, connect.NewRequest(&v1.SetFolderSettingsRequest{NotebookId: nb.Id, Folder: "nope"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("settings of a missing folder: %v", err)
	}
	if _, err := c.SetFolderSettings(ctx, connect.NewRequest(&v1.SetFolderSettingsRequest{
		NotebookId: nb.Id, Folder: "journal", Settings: &v1.FolderSettings{Editor: &v1.EditorSettings{ListMarker: proto.String("x")}},
	})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("invalid list marker: %v", err)
	}
}

// The settings in .githeft/ of notebooks from before version 2 move into
// .githeft.yaml, comments and all.
func TestSettingsMigration(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	repo, err := git.PlainOpen(nb.Path)
	if err != nil {
		t.Fatal(err)
	}
	commitLegacy := func(files map[string]string) {
		t.Helper()
		wt, _ := repo.Worktree()
		for rel, text := range files {
			full := filepath.Join(nb.Path, filepath.FromSlash(rel))
			os.MkdirAll(filepath.Dir(full), 0o755)
			if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
				t.Fatal(err)
			}
			if _, err := wt.Add(rel); err != nil {
				t.Fatal(err)
			}
		}
		sig := &object.Signature{Name: "old", Email: "old@example.com", When: time.Now()}
		if _, err := wt.Commit("old app", &git.CommitOptions{Author: sig}); err != nil {
			t.Fatal(err)
		}
	}
	commitLegacy(map[string]string{
		".githeft/config.yaml": "# Notebook settings, set in Githeft. They apply on every device that syncs\n# this notebook.\nversion: 1\n# Mine.\ntitleFrom: filename\nfuture: kept\n",
		".githeft/tags.yaml":   "# Tag colours, set in Githeft.\ncolors:\n  work: blue\n",
	})

	list, err := c.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if got := list.Msg.Notebooks[0]; got.TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME || !got.HasSharedSettings {
		t.Errorf("before moving: %v", got)
	}
	// Opening the notebook moves them.
	tags, err := c.ListTags(ctx, connect.NewRequest(&v1.ListTagsRequest{NotebookId: nb.Id}))
	if err != nil {
		t.Fatal(err)
	}
	if len(tags.Msg.Tags) != 0 {
		t.Errorf("tags: %v", tags.Msg.Tags)
	}
	data, _ := os.ReadFile(filepath.Join(nb.Path, ".githeft.yaml"))
	if got, want := string(data), "# Notebook settings, set in Githeft. They apply on every device that syncs\n"+
		"# this notebook; a .githeft.yaml in a folder changes them for the notes in it.\n\n"+
		"version: 2\n# Mine.\ntitleFrom: filename\nfuture: kept\ntags:\n  colors:\n    work: blue\n"; got != want {
		t.Errorf(".githeft.yaml:\n%s", got)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, ".githeft")); !os.IsNotExist(err) {
		t.Errorf(".githeft/ left: %v", err)
	}
	st, err := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
	if err != nil || st.Msg.PendingChanges != 0 {
		t.Errorf("uncommitted: %v %v", st, err)
	}
	head, _ := repo.Head()
	if commit, _ := repo.CommitObject(head.Hash()); !strings.HasPrefix(commit.Message, "Moved the notebook settings") {
		t.Errorf("last commit: %q", commit.Message)
	}
	got, _ := c.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if got.Msg.Notebooks[0].TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME {
		t.Errorf("after moving: %v", got.Msg.Notebooks[0])
	}

	// An older app brings the folder back: the new file wins.
	commitLegacy(map[string]string{".githeft/config.yaml": "version: 1\ntitleFrom: frontmatter\n"})
	if _, err := c.ListTags(ctx, connect.NewRequest(&v1.ListTagsRequest{NotebookId: nb.Id})); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, ".githeft")); !os.IsNotExist(err) {
		t.Errorf(".githeft/ back: %v", err)
	}
	got, _ = c.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if got.Msg.Notebooks[0].TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME {
		t.Errorf("after the older app: %v", got.Msg.Notebooks[0])
	}
}

func TestSettingsFileByHand(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	if _, err := c.CreateFolder(ctx, connect.NewRequest(&v1.CreateFolderRequest{NotebookId: nb.Id, Path: "journal"})); err != nil {
		t.Fatal(err)
	}
	f, err := c.GetSettingsFile(ctx, connect.NewRequest(&v1.GetSettingsFileRequest{NotebookId: nb.Id, Folder: "journal"}))
	if err != nil {
		t.Fatal(err)
	}
	if f.Msg.Exists || f.Msg.Path != "journal/.githeft.yaml" || !strings.Contains(f.Msg.Text, "# newNoteName: datetime") ||
		len(f.Msg.Problems) != 0 || len(f.Msg.Keys) < 20 {
		t.Errorf("new file: %v", f.Msg)
	}

	check, err := c.CheckSettingsFile(ctx, connect.NewRequest(&v1.CheckSettingsFileRequest{NotebookId: nb.Id, Folder: "journal", Text: "titleFrom: nope\n"}))
	if err != nil || len(check.Msg.Problems) != 1 || check.Msg.Problems[0].Line != 1 {
		t.Errorf("check: %v %v", check, err)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, "journal", ".githeft.yaml")); !os.IsNotExist(err) {
		t.Error("checking saved")
	}
	check, _ = c.CheckSettingsFile(ctx, connect.NewRequest(&v1.CheckSettingsFileRequest{NotebookId: nb.Id, Folder: "journal", Text: "a: [\n"}))
	if len(check.Msg.Problems) != 1 || !check.Msg.Problems[0].Fatal {
		t.Errorf("broken YAML: %v", check.Msg.Problems)
	}
	if _, err := c.SaveSettingsFile(ctx, connect.NewRequest(&v1.SaveSettingsFileRequest{NotebookId: nb.Id, Folder: "journal", Text: "a: [\n"})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("saved broken YAML: %v", err)
	}

	text := "# Mine\nversion: 2\nnewNoteName: datetime\nwhatever: 1"
	saved, err := c.SaveSettingsFile(ctx, connect.NewRequest(&v1.SaveSettingsFileRequest{NotebookId: nb.Id, Folder: "journal", Text: text}))
	if err != nil {
		t.Fatal(err)
	}
	if !saved.Msg.Exists || saved.Msg.Text != text+"\n" || len(saved.Msg.Problems) != 1 {
		t.Errorf("saved: %v", saved.Msg)
	}
	res, _ := c.GetFolderSettings(ctx, connect.NewRequest(&v1.GetFolderSettingsRequest{NotebookId: nb.Id, Folder: "journal"}))
	if res.Msg.Own.GetNewNoteName() != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME {
		t.Errorf("not applied: %v", res.Msg.Own)
	}
	st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
	if st.Msg.PendingChanges != 0 {
		t.Errorf("uncommitted: %v", st.Msg)
	}

	// Empty text removes it.
	saved, err = c.SaveSettingsFile(ctx, connect.NewRequest(&v1.SaveSettingsFileRequest{NotebookId: nb.Id, Folder: "journal", Text: " \n"}))
	if err != nil || saved.Msg.Exists {
		t.Errorf("emptied: %v %v", saved, err)
	}
	if _, err := c.GetSettingsFile(ctx, connect.NewRequest(&v1.GetSettingsFileRequest{NotebookId: nb.Id, Folder: "nope"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("missing folder: %v", err)
	}
}
