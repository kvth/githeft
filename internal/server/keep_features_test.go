package server

import (
	"archive/zip"
	"bytes"
	"context"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/gen/githeft/v1/githeftv1connect"
	"github.com/kvth/githeft/internal/service"
)

func localNotebook(t *testing.T) (githeftv1connect.GitheftClient, *v1.Notebook) {
	t.Helper()
	c := client(t, t.TempDir())
	nb, err := c.CreateNotebook(context.Background(), connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "n", Source: &v1.CreateNotebookRequest_Empty{Empty: true},
	}))
	if err != nil {
		t.Fatal(err)
	}
	return c, nb.Msg
}

func save(t *testing.T, c githeftv1connect.GitheftClient, id, folder, text string) string {
	t.Helper()
	res, err := c.SaveNote(context.Background(), connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Folder: folder, Content: text}))
	if err != nil {
		t.Fatal(err)
	}
	return res.Msg.Note.Summary.Path
}

func list(t *testing.T, c githeftv1connect.GitheftClient, req *v1.ListNotesRequest) []string {
	t.Helper()
	req.Recursive = true
	res, err := c.ListNotes(context.Background(), connect.NewRequest(req))
	if err != nil {
		t.Fatal(err)
	}
	var paths []string
	for _, n := range res.Msg.Notes {
		paths = append(paths, n.Path)
	}
	slices.Sort(paths)
	return paths
}

func TestArchiveAndColor(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "", "# A\n")
	b := save(t, c, nb.Id, "", "# B\n")
	archived, colour := true, "Red"
	note, err := c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{NotebookId: nb.Id, Path: a, Archived: &archived, Color: &colour}))
	if err != nil {
		t.Fatal(err)
	}
	if !note.Msg.Summary.Archived || note.Msg.Summary.Color != "red" || !strings.Contains(note.Msg.Raw, "archived: true\ncolor: red\n") {
		t.Fatalf("%+v\n%s", note.Msg.Summary, note.Msg.Raw)
	}
	if got := list(t, c, &v1.ListNotesRequest{NotebookId: nb.Id}); !slices.Equal(got, []string{b}) {
		t.Fatalf("default list %v", got)
	}
	if got := list(t, c, &v1.ListNotesRequest{NotebookId: nb.Id, Archived: v1.ArchiveFilter_ARCHIVE_FILTER_ONLY}); !slices.Equal(got, []string{a}) {
		t.Fatalf("archive %v", got)
	}
	if got := list(t, c, &v1.ListNotesRequest{NotebookId: nb.Id, Archived: v1.ArchiveFilter_ARCHIVE_FILTER_INCLUDE}); len(got) != 2 {
		t.Fatalf("all %v", got)
	}
	bad := "red: x"
	if _, err := c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{NotebookId: nb.Id, Path: a, Color: &bad})); err == nil {
		t.Fatal("took a colour that is no name")
	}
	archived, colour = false, ""
	note, err = c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{NotebookId: nb.Id, Path: a, Archived: &archived, Color: &colour}))
	if err != nil || note.Msg.Summary.Archived || strings.Contains(note.Msg.Raw, "color") {
		t.Fatalf("%v\n%s", err, note.Msg.Raw)
	}
}

func TestTags(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "", "# A\n\n#work and #work/ideas\n")
	b, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: nb.Id, Content: "# B\n", Tags: &v1.TagList{Tags: []string{"Work", "job"}}}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := c.SetTagColor(ctx, connect.NewRequest(&v1.SetTagColorRequest{NotebookId: nb.Id, Tag: "work", Color: "blue"})); err != nil {
		t.Fatal(err)
	}
	// Merging work into job: the colour goes along, job keeps the name.
	res, err := c.RenameTag(ctx, connect.NewRequest(&v1.RenameTagRequest{NotebookId: nb.Id, Tag: "#Work", NewName: "job"}))
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Msg.Paths) != 2 {
		t.Fatalf("changed %v", res.Msg.Paths)
	}
	tags, err := c.ListTags(ctx, connect.NewRequest(&v1.ListTagsRequest{NotebookId: nb.Id}))
	if err != nil {
		t.Fatal(err)
	}
	got := map[string]string{}
	for _, t := range tags.Msg.Tags {
		got[t.Name] = t.Color
	}
	if len(got) != 2 || got["job"] != "blue" || got["job/ideas"] != "" {
		t.Fatalf("tags %v", got)
	}
	nbB, _ := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: b.Msg.Note.Summary.Path}))
	if !slices.Equal(nbB.Msg.FrontMatterTags, []string{"job"}) {
		t.Fatalf("front matter %v", nbB.Msg.FrontMatterTags)
	}
	if _, err := c.RenameTag(ctx, connect.NewRequest(&v1.RenameTagRequest{NotebookId: nb.Id, Tag: "job", NewName: "two words"})); err == nil {
		t.Fatal("renamed to a tag with a space")
	}
	if _, err := c.DeleteTag(ctx, connect.NewRequest(&v1.DeleteTagRequest{NotebookId: nb.Id, Tag: "job"})); err != nil {
		t.Fatal(err)
	}
	na, _ := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: a}))
	if na.Msg.Body != "\n# A\n\njob and job/ideas\n" {
		t.Fatalf("body %q", na.Msg.Body)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, ".githeft", "tags.yaml")); !os.IsNotExist(err) {
		t.Fatalf("tags.yaml left: %v", err)
	}
	st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
	if st.Msg.PendingChanges != 0 {
		t.Fatalf("%d changes not committed", st.Msg.PendingChanges)
	}
}

func TestDeleteUndo(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "f", "# A\n")
	// A change made outside the app comes back too.
	os.WriteFile(filepath.Join(nb.Path, a), []byte("# A\n\nedited outside\n"), 0o644)
	del, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: nb.Id, Paths: []string{a}}))
	if err != nil {
		t.Fatal(err)
	}
	if del.Msg.RestoreCommit == "" {
		t.Fatal("no restore commit")
	}
	if _, err := c.Restore(ctx, connect.NewRequest(&v1.RestoreRequest{NotebookId: nb.Id, Hash: del.Msg.RestoreCommit, Paths: []string{a}})); err != nil {
		t.Fatal(err)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, a)); string(data) != "# A\n\nedited outside\n" {
		t.Fatalf("restored %q", data)
	}

	folder, err := c.DeleteFolder(ctx, connect.NewRequest(&v1.DeleteFolderRequest{NotebookId: nb.Id, Path: "f"}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := c.Restore(ctx, connect.NewRequest(&v1.RestoreRequest{NotebookId: nb.Id, Hash: folder.Msg.RestoreCommit, Paths: folder.Msg.Paths})); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, a)); err != nil {
		t.Fatal(err)
	}
}

func TestResolveConflict(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "", "# A\n\nmine\nsame\n")
	cp := strings.TrimSuffix(a, ".md") + ".conflict-20261210-101010.md"
	raw, _ := os.ReadFile(filepath.Join(nb.Path, a))
	front := strings.TrimSuffix(string(raw), "# A\n\nmine\nsame\n")
	// The copy has another modified date, which is no difference worth showing.
	front = regexp.MustCompile(`modified: .*`).ReplaceAllString(front, "modified: 1999-01-01T00:00:00")
	os.WriteFile(filepath.Join(nb.Path, cp), []byte(front+"# A\n\ntheirs\nsame\n"), 0o644)

	note, err := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: a}))
	if err != nil || !slices.Equal(note.Msg.ConflictCopies, []string{cp}) {
		t.Fatalf("copies %v %v", note.Msg.ConflictCopies, err)
	}
	copyNote, err := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: cp}))
	if err != nil || copyNote.Msg.ConflictOf != a || !copyNote.Msg.Summary.Conflict {
		t.Fatalf("copy of %q %v", copyNote.Msg.ConflictOf, err)
	}
	cmp, err := c.CompareNotes(ctx, connect.NewRequest(&v1.CompareNotesRequest{NotebookId: nb.Id, Path: a, OtherPath: cp}))
	if err != nil {
		t.Fatal(err)
	}
	var kinds []string
	for _, l := range cmp.Msg.Lines {
		kinds = append(kinds, strings.TrimPrefix(l.Kind.String(), "DIFF_LINE_KIND_")+":"+l.Text)
	}
	for _, k := range kinds[:len(kinds)-5] {
		if !strings.HasPrefix(k, "SAME:") {
			t.Fatalf("front matter differs: %v", kinds)
		}
	}
	if want := []string{"SAME:# A", "SAME:", "REMOVED:mine", "ADDED:theirs", "SAME:same"}; !slices.Equal(kinds[len(kinds)-5:], want) {
		t.Fatalf("diff %v", kinds)
	}
	if _, err := c.ResolveConflict(ctx, connect.NewRequest(&v1.ResolveConflictRequest{NotebookId: nb.Id, Path: a, CopyPath: "other.md", Content: "x"})); err == nil {
		t.Fatal("deleted a file that is no conflict copy")
	}
	res, err := c.ResolveConflict(ctx, connect.NewRequest(&v1.ResolveConflictRequest{NotebookId: nb.Id, Path: a, CopyPath: cp, Content: "# A\n\nmine\ntheirs\nsame\n"}))
	if err != nil {
		t.Fatal(err)
	}
	if res.Msg.Body != "# A\n\nmine\ntheirs\nsame\n" || len(res.Msg.ConflictCopies) != 0 {
		t.Fatalf("%q %v", res.Msg.Body, res.Msg.ConflictCopies)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, cp)); !os.IsNotExist(err) {
		t.Fatal("copy still there")
	}
}

func TestImportKeep(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	add := func(name, data string) {
		w, _ := zw.Create(name)
		w.Write([]byte(data))
	}
	add("Takeout/Keep/Groceries.json", `{"color":"YELLOW","isTrashed":false,"isPinned":true,"isArchived":false,
		"title":"Groceries","userEditedTimestampUsec":1700000000000000,"createdTimestampUsec":1690000000000000,
		"labels":[{"name":"Home"}],"listContent":[{"text":"Milk","isChecked":false},{"text":"Eggs","isChecked":true}],
		"attachments":[{"filePath":"photo.jpeg","mimetype":"image/jpeg"}]}`)
	add("Takeout/Keep/photo.jpg", "JPEGDATA")
	add("Takeout/Keep/Groceries.html", "<html></html>")
	add("Takeout/Keep/Old.json", `{"isTrashed":true,"title":"Old","textContent":"x","userEditedTimestampUsec":1}`)
	add("Takeout/Keep/Idea.json", `{"isTrashed":false,"isArchived":true,"title":"","textContent":"Just a thought","userEditedTimestampUsec":1700000000000000}`)
	add("Takeout/Keep/Labels.txt", "Home\n")
	add("Takeout/archive_browser.json", `{"x": 1}`)
	zw.Close()

	res, err := c.ImportKeep(ctx, connect.NewRequest(&v1.ImportKeepRequest{
		NotebookId: nb.Id, Folder: "Keep", Files: []*v1.NamedFile{{Name: "takeout-1.zip", Data: buf.Bytes()}},
	}))
	if err != nil {
		t.Fatal(err)
	}
	if res.Msg.Imported != 2 || res.Msg.Trashed != 1 || res.Msg.Attachments != 1 || len(res.Msg.Problems) != 0 {
		t.Fatalf("%+v", res.Msg)
	}
	all := list(t, c, &v1.ListNotesRequest{NotebookId: nb.Id, Archived: v1.ArchiveFilter_ARCHIVE_FILTER_INCLUDE})
	if !slices.Equal(all, []string{"Keep/groceries.md", "Keep/just_a_thought.md"}) {
		t.Fatalf("notes %v", all)
	}
	g, _ := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: "Keep/groceries.md"}))
	s := g.Msg.Summary
	if !s.Pinned || s.Color != "yellow" || s.Type != v1.NoteType_NOTE_TYPE_CHECKLIST || !slices.Equal(s.Tags, []string{"Home"}) || s.Created != 1690000000 || s.Modified != 1700000000 {
		t.Fatalf("%+v", s)
	}
	if want := "# Groceries\n\n- [ ] Milk\n- [x] Eggs\n\n![Image](./photo.jpg)\n"; g.Msg.Body != "\n"+want {
		t.Fatalf("body %q\nraw:\n%s", g.Msg.Body, g.Msg.Raw)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, "Keep", "photo.jpg")); string(data) != "JPEGDATA" {
		t.Fatalf("attachment %q", data)
	}
	idea, _ := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: "Keep/just_a_thought.md"}))
	if s := idea.Msg.Summary; !s.Archived || s.Title != "Just a thought" || idea.Msg.Body != "\nJust a thought\n" {
		t.Fatalf("%+v\n%s", s, idea.Msg.Raw)
	}

	if _, err := c.ImportKeep(ctx, connect.NewRequest(&v1.ImportKeepRequest{NotebookId: nb.Id, Files: []*v1.NamedFile{{Name: "x.json", Data: []byte(`{"a":1}`)}}})); err == nil {
		t.Fatal("imported a file that is no Keep note")
	}
}

func TestShareTarget(t *testing.T) {
	svc, err := service.New(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	srv := httptest.NewServer(Handler(svc, Options{WebDir: t.TempDir()}))
	defer srv.Close()

	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	mw.WriteField("title", "Page")
	mw.WriteField("text", "Look at this")
	mw.WriteField("url", "https://example.com/a")
	fw, _ := mw.CreateFormFile("files", "cat.png")
	fw.Write([]byte("PNG"))
	mw.Close()
	noRedirect := &http.Client{CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	res, err := noRedirect.Post(srv.URL+"/share", mw.FormDataContentType(), &body)
	if err != nil {
		t.Fatal(err)
	}
	loc := res.Header.Get("Location")
	if res.StatusCode != http.StatusSeeOther || !strings.HasPrefix(loc, "/?share=") {
		t.Fatalf("%d %q", res.StatusCode, loc)
	}
	c := githeftv1connect.NewGitheftClient(http.DefaultClient, srv.URL)
	share, err := c.TakeShare(context.Background(), connect.NewRequest(&v1.TakeShareRequest{Id: strings.TrimPrefix(loc, "/?share=")}))
	if err != nil {
		t.Fatal(err)
	}
	m := share.Msg
	if m.Title != "Page" || m.Text != "Look at this\n\nhttps://example.com/a" || len(m.Files) != 1 || m.Files[0].Name != "cat.png" {
		t.Fatalf("%+v", m)
	}
	if _, err := c.TakeShare(context.Background(), connect.NewRequest(&v1.TakeShareRequest{Id: strings.TrimPrefix(loc, "/?share=")})); err == nil {
		t.Fatal("took a share twice")
	}
}
