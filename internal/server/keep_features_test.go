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
	resA, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: nb.Id, Content: "# A\n\nsee #work\n", Tags: &v1.TagList{Tags: []string{"work", "work/ideas"}}}))
	if err != nil {
		t.Fatal(err)
	}
	a := resA.Msg.Note.Summary.Path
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
	// #work in the text is no tag and stays.
	if len(na.Msg.FrontMatterTags) != 0 || !strings.HasSuffix(na.Msg.Body, "see #work\n") {
		t.Fatalf("tags %v, body %q", na.Msg.FrontMatterTags, na.Msg.Body)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, ".githeft.yaml")); !os.IsNotExist(err) {
		t.Fatalf(".githeft.yaml left with no colours: %v", err)
	}
	st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
	if st.Msg.PendingChanges != 0 {
		t.Fatalf("%d changes not committed", st.Msg.PendingChanges)
	}
}

func TestTrash(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "f", "# A\n")
	// A change made outside the app goes to the trash too.
	os.WriteFile(filepath.Join(nb.Path, a), []byte("# A\n\nedited outside\n"), 0o644)
	del, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: nb.Id, Paths: []string{a}}))
	if err != nil {
		t.Fatal(err)
	}
	if !slices.Equal(del.Msg.TrashPaths, []string{a}) {
		t.Fatalf("trash paths %v", del.Msg.TrashPaths)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, a)); !os.IsNotExist(err) {
		t.Fatalf("note still there: %v", err)
	}
	list, _ := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: nb.Id, Recursive: true, Archived: v1.ArchiveFilter_ARCHIVE_FILTER_INCLUDE}))
	if len(list.Msg.Notes) != 0 {
		t.Fatalf("trashed note listed: %v", list.Msg.Notes)
	}
	trash, err := c.ListTrash(ctx, connect.NewRequest(&v1.ListTrashRequest{NotebookId: nb.Id}))
	if err != nil || len(trash.Msg.Items) != 1 || trash.Msg.Items[0].Title != "A" || !trash.Msg.Items[0].Note {
		t.Fatalf("trash %v %v", trash.Msg.Items, err)
	}

	// Undo, or restore from the trash.
	back, err := c.RestoreTrash(ctx, connect.NewRequest(&v1.RestoreTrashRequest{NotebookId: nb.Id, Paths: del.Msg.TrashPaths}))
	if err != nil || !slices.Equal(back.Msg.Paths, []string{a}) {
		t.Fatalf("restored to %v %v", back.Msg.Paths, err)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, a)); string(data) != "# A\n\nedited outside\n" {
		t.Fatalf("restored %q", data)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, ".trash")); !os.IsNotExist(err) {
		t.Fatalf("empty trash folder left: %v", err)
	}

	// The same path twice in the trash, and restoring next to a new note of
	// that name.
	c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: nb.Id, Path: a}))
	os.MkdirAll(filepath.Join(nb.Path, "f"), 0o755)
	os.WriteFile(filepath.Join(nb.Path, a), []byte("# A again\n"), 0o644)
	second, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: nb.Id, Path: a}))
	if err != nil || second.Msg.TrashPaths[0] != strings.TrimSuffix(a, ".md")+"_2.md" {
		t.Fatalf("second %v %v", second.Msg.TrashPaths, err)
	}
	os.WriteFile(filepath.Join(nb.Path, a), []byte("# A third\n"), 0o644)
	back, err = c.RestoreTrash(ctx, connect.NewRequest(&v1.RestoreTrashRequest{NotebookId: nb.Id, Paths: []string{a}}))
	if err != nil || back.Msg.Paths[0] == a {
		t.Fatalf("restored over the new note: %v %v", back.Msg.Paths, err)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, a)); string(data) != "# A third\n" {
		t.Fatalf("new note became %q", data)
	}

	// Folders go to the trash with everything in it.
	folder, err := c.DeleteFolder(ctx, connect.NewRequest(&v1.DeleteFolderRequest{NotebookId: nb.Id, Path: "f"}))
	if err != nil {
		t.Fatal(err)
	}
	if len(folder.Msg.TrashPaths) != len(folder.Msg.Paths) || len(folder.Msg.Paths) < 2 {
		t.Fatalf("folder %v -> %v", folder.Msg.Paths, folder.Msg.TrashPaths)
	}
	if _, err := os.Stat(filepath.Join(nb.Path, "f")); !os.IsNotExist(err) {
		t.Fatalf("folder still there: %v", err)
	}
	trash, _ = c.ListTrash(ctx, connect.NewRequest(&v1.ListTrashRequest{NotebookId: nb.Id}))
	if len(trash.Msg.Items) != 3 {
		t.Fatalf("trash %v", trash.Msg.Items)
	}

	// Deleting for good, one and then all.
	if _, err := c.DeleteTrash(ctx, connect.NewRequest(&v1.DeleteTrashRequest{NotebookId: nb.Id, Paths: []string{trash.Msg.Items[0].Path}})); err != nil {
		t.Fatal(err)
	}
	trash, _ = c.ListTrash(ctx, connect.NewRequest(&v1.ListTrashRequest{NotebookId: nb.Id}))
	if len(trash.Msg.Items) != 2 {
		t.Fatalf("trash after deleting one %v", trash.Msg.Items)
	}
	if _, err := c.DeleteTrash(ctx, connect.NewRequest(&v1.DeleteTrashRequest{NotebookId: nb.Id, All: true})); err != nil {
		t.Fatal(err)
	}
	trash, _ = c.ListTrash(ctx, connect.NewRequest(&v1.ListTrashRequest{NotebookId: nb.Id}))
	if len(trash.Msg.Items) != 0 {
		t.Fatalf("trash after emptying %v", trash.Msg.Items)
	}
	st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
	if st.Msg.PendingChanges != 0 {
		t.Fatalf("%d changes not committed", st.Msg.PendingChanges)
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
	// The copy was not made by the app, so there is no base: every
	// difference is a conflict.
	if kinds := chunkKinds(cmp.Msg); cmp.Msg.HasBase || !slices.Equal(kinds, []string{"SAME", "CONFLICT:mine|theirs", "SAME"}) {
		t.Fatalf("chunks %v base=%v", kinds, cmp.Msg.HasBase)
	}
	if same := cmp.Msg.Chunks[0].Ours; same[len(same)-2] != "# A" {
		t.Fatalf("front matter differs: %v", same)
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

// chunkKinds describes the chunks of a comparison, the lines of those that
// differ as ours|theirs.
func chunkKinds(res *v1.CompareNotesResponse) []string {
	var kinds []string
	for _, c := range res.Chunks {
		k := strings.TrimPrefix(c.Kind.String(), "CONFLICT_CHUNK_KIND_")
		if c.Kind != v1.ConflictChunkKind_CONFLICT_CHUNK_KIND_SAME {
			k += ":" + strings.Join(c.Ours, "/") + "|" + strings.Join(c.Theirs, "/")
		}
		kinds = append(kinds, k)
	}
	return kinds
}

// A note saved over a newer version gets a conflict copy whose commit names
// the version the editor had, so the comparison tells which side changed
// what.
func TestCompareWithBase(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	a := save(t, c, nb.Id, "", "# A\n\none\ntwo\nthree\nfour\nfive\n")
	open, err := c.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb.Id, Path: a}))
	if err != nil {
		t.Fatal(err)
	}
	// Another device changed the file meanwhile, and its tags.
	full := filepath.Join(nb.Path, a)
	theirs := strings.Replace(strings.Replace(open.Msg.Raw, "two\n", "two (theirs)\n", 1), "four\n", "4 theirs\n", 1)
	theirs = strings.Replace(theirs, "---\n", "---\ntags: [x]\n", 1)
	if err := os.WriteFile(full, []byte(theirs), 0o644); err != nil {
		t.Fatal(err)
	}
	saved, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{
		NotebookId: nb.Id, Path: a, Raw: true,
		Content:      strings.Replace(strings.Replace(open.Msg.Raw, "four\n", "4 mine\n", 1), "five\n", "five (mine)\n", 1),
		BaseRevision: open.Msg.Revision, BaseContent: open.Msg.Raw,
	}))
	if err != nil {
		t.Fatal(err)
	}
	cp := saved.Msg.ConflictCopy
	if cp == "" {
		t.Fatal("no conflict copy")
	}
	cmp, err := c.CompareNotes(ctx, connect.NewRequest(&v1.CompareNotesRequest{NotebookId: nb.Id, Path: a, OtherPath: cp}))
	if err != nil {
		t.Fatal(err)
	}
	want := []string{"SAME", "THEIRS:two|two (theirs)", "SAME", "CONFLICT:4 mine/five (mine)|4 theirs/five"}
	if kinds := chunkKinds(cmp.Msg); !cmp.Msg.HasBase || !slices.Equal(kinds, want) {
		t.Fatalf("chunks %v base=%v", kinds, cmp.Msg.HasBase)
	}
	// Theirs' tag is in both already.
	if !slices.Contains(cmp.Msg.Chunks[0].Ours, "tags: [x]") {
		t.Fatalf("tags not merged: %v", cmp.Msg.Chunks[0].Ours)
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
