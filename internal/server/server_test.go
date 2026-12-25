package server

import (
	"bytes"
	"context"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"
	"google.golang.org/protobuf/proto"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/gen/githeft/v1/githeftv1connect"
	"github.com/kvth/githeft/internal/service"
)

// client starts a core on a Unix socket and connects to it with the gRPC
// protocol over HTTP/2 without TLS, like the app does.
func client(t *testing.T, dataDir string) githeftv1connect.GitheftClient {
	t.Helper()
	svc, err := service.New(dataDir)
	if err != nil {
		t.Fatal(err)
	}
	sock := filepath.Join(t.TempDir(), "g.sock")
	l, err := ListenUnix(sock)
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	go Serve(ctx, l, Handler(svc, Options{}))

	var protocols http.Protocols
	protocols.SetUnencryptedHTTP2(true)
	httpClient := &http.Client{Transport: &http.Transport{
		Protocols: &protocols,
		DialContext: func(ctx context.Context, _, _ string) (net.Conn, error) {
			return (&net.Dialer{}).DialContext(ctx, "unix", sock)
		},
	}}
	return githeftv1connect.NewGitheftClient(httpClient, "http://githeft", connect.WithGRPC())
}

func TestNotebookOverGRPC(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	bare := filepath.Join(dir, "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	remote := &v1.Remote{Url: "file://" + bare, AuthType: v1.AuthType_AUTH_TYPE_NONE}

	phone := client(t, filepath.Join(dir, "phone"))
	nb, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: remote},
		Author: &v1.Author{Name: "Phone"},
	}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	if nb.Msg.Name != "remote" {
		t.Errorf("name %q", nb.Msg.Name)
	}

	saved, err := phone.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{
		NotebookId: id, Folder: "ideas", Content: "# Shopping list\n\n- milk #todo\n", Tags: &v1.TagList{Tags: []string{"todo"}},
	}))
	if err != nil {
		t.Fatal(err)
	}
	note := saved.Msg.Note
	if note.Summary.Path != "ideas/shopping_list.md" || note.Summary.Title != "Shopping list" ||
		strings.Join(note.Summary.Tags, ",") != "todo" || !strings.HasPrefix(note.Raw, "---\ncreated: ") {
		t.Fatalf("saved %+v", note)
	}

	list, err := phone.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id, Recursive: true, Query: "MILK"}))
	if err != nil || len(list.Msg.Notes) != 1 || len(list.Msg.Folders) != 1 || list.Msg.Folders[0].NoteCount != 1 {
		t.Fatalf("list %v %v", list, err)
	}
	st, err := phone.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id}))
	if err != nil || st.Msg.State != v1.SyncState_SYNC_STATE_IDLE || st.Msg.Ahead != 0 {
		t.Fatalf("sync %v %v", st, err)
	}

	// A second device edits the same note while the phone has it open.
	laptop := client(t, filepath.Join(dir, "laptop"))
	nb2, err := laptop.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: remote}}))
	if err != nil {
		t.Fatal(err)
	}
	open, err := laptop.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: nb2.Msg.Id, Path: note.Summary.Path}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := laptop.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{
		NotebookId: nb2.Msg.Id, Path: note.Summary.Path,
		Content:      strings.Replace(open.Msg.Body, "# Shopping list", "# Shopping list for Saturday", 1),
		BaseRevision: open.Msg.Revision, BaseContent: open.Msg.Body,
	})); err != nil {
		t.Fatal(err)
	}
	if st, err := laptop.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: nb2.Msg.Id})); err != nil || st.Msg.Error != "" {
		t.Fatalf("laptop sync %v %v", st, err)
	}

	// The phone syncs in the background, then saves the editor it had open.
	if st, err := phone.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id})); err != nil || len(st.Msg.ChangedPaths) != 1 {
		t.Fatalf("phone sync %v %v", st, err)
	}
	merged, err := phone.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{
		NotebookId: id, Path: note.Summary.Path,
		Content:      note.Body + "- eggs\n",
		BaseRevision: note.Revision, BaseContent: note.Body,
	}))
	if err != nil {
		t.Fatal(err)
	}
	if b := merged.Msg.Note.Body; merged.Msg.ConflictCopy != "" || !strings.Contains(b, "for Saturday") || !strings.Contains(b, "- eggs") {
		t.Errorf("open editor not merged: copy=%q\n%s", merged.Msg.ConflictCopy, b)
	}

	tags, err := phone.ListTags(ctx, connect.NewRequest(&v1.ListTagsRequest{NotebookId: id}))
	if err != nil || len(tags.Msg.Tags) != 1 || tags.Msg.Tags[0].Name != "todo" {
		t.Errorf("tags %v %v", tags, err)
	}
	if _, err := phone.RenameNote(ctx, connect.NewRequest(&v1.RenameNoteRequest{NotebookId: id, Path: note.Summary.Path, NewPath: "shopping"})); err != nil {
		t.Fatal(err)
	}
	if _, err := phone.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: "shopping.md"})); err != nil {
		t.Errorf("renamed note: %v", err)
	}
	if _, err := phone.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: "../secret"})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("path outside the notebook: %v", err)
	}
	if _, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_ExistingPath{ExistingPath: dir}})); connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Errorf("existing path allowed: %v", err)
	}
}

func TestRemoteValidation(t *testing.T) {
	c := client(t, t.TempDir())
	ctx := context.Background()
	_, err := c.TestRemote(ctx, connect.NewRequest(&v1.TestRemoteRequest{Remote: &v1.Remote{Url: "git@github.com:x/y.git", AuthType: v1.AuthType_AUTH_TYPE_HTTPS}}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("ssh url with https auth: %v", err)
	}
	_, err = c.TestRemote(ctx, connect.NewRequest(&v1.TestRemoteRequest{Remote: &v1.Remote{Url: "git@github.com:x/y.git"}}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument || !strings.Contains(err.Error(), "SSH key") {
		t.Errorf("ssh without key: %v", err)
	}
	key, err := c.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{}))
	if err != nil || !strings.HasPrefix(key.Msg.PublicKey, "ssh-ed25519 ") {
		t.Fatalf("key %v %v", key, err)
	}
	got, err := c.GetSshKey(ctx, connect.NewRequest(&v1.GetSshKeyRequest{Id: key.Msg.Id}))
	if err != nil || got.Msg.Fingerprint != key.Msg.Fingerprint {
		t.Errorf("get key %v %v", got, err)
	}
}

func TestNoteFeaturesOverGRPC(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	c := client(t, filepath.Join(dir, "data"))
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	save := func(folder, content string, typ v1.NoteType) *v1.Note {
		t.Helper()
		res, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Folder: folder, Content: content, Type: typ}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg.Note
	}

	// Journal entries are named by date and get type: Journal.
	journal := save("", "Went for a walk.\n", v1.NoteType_NOTE_TYPE_JOURNAL)
	if !strings.Contains(journal.Raw, "\ntype: Journal\n") || strings.HasPrefix(journal.Summary.Path, "Went") ||
		journal.Summary.Type != v1.NoteType_NOTE_TYPE_JOURNAL {
		t.Errorf("journal %s\n%s", journal.Summary.Path, journal.Raw)
	}
	list := save("", "# Groceries\n\n- [ ] milk\n", v1.NoteType_NOTE_TYPE_CHECKLIST)
	if list.Summary.Type != v1.NoteType_NOTE_TYPE_CHECKLIST {
		t.Errorf("checklist type %v", list.Summary.Type)
	}

	// Pinning writes pinned: true and keeps the rest of the file.
	pinned, err := c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{NotebookId: id, Path: list.Summary.Path, Pinned: proto.Bool(true)}))
	if err != nil || !pinned.Msg.Summary.Pinned || !strings.Contains(pinned.Msg.Raw, "pinned: true\n") || !strings.Contains(pinned.Msg.Raw, "- [ ] milk") {
		t.Fatalf("pin %v\n%v", err, pinned)
	}
	unpinned, _ := c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{
		NotebookId: id, Path: list.Summary.Path, Pinned: proto.Bool(false), Type: v1.NoteType_NOTE_TYPE_MARKDOWN.Enum(),
	}))
	if unpinned.Msg.Summary.Pinned || strings.Contains(unpinned.Msg.Raw, "type:") {
		t.Errorf("unpin/untype\n%s", unpinned.Msg.Raw)
	}

	// Images go next to the note, linked relative to it.
	garden := save("ideas", "# Garden\n\nSee [[Groceries]] and [the walk](../"+journal.Summary.Path+").\n", 0)
	img, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
		NotebookId: id, NotePath: garden.Summary.Path, FileName: "IMG 0001.JPG", Data: []byte("jpeg"),
	}))
	if err != nil || !strings.HasPrefix(img.Msg.Path, "ideas/IMG-0001-") || !strings.HasSuffix(img.Msg.Path, ".jpg") ||
		!strings.HasPrefix(img.Msg.Markdown, "![Image](./IMG-0001-") {
		t.Fatalf("attachment %v %v", img, err)
	}
	file, err := c.GetFile(ctx, connect.NewRequest(&v1.GetFileRequest{NotebookId: id, Path: img.Msg.Path}))
	if err != nil || string(file.Msg.Data) != "jpeg" || file.Msg.MimeType != "image/jpeg" {
		t.Errorf("get file %v %v", file, err)
	}

	// Files dropped into a folder keep their name, the root included, and
	// the folder lists them besides its notes.
	for _, folder := range []string{"ideas", "", "ideas"} {
		res, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
			NotebookId: id, Folder: folder, FileName: "Plan v2.pdf", Data: []byte("pdf"), KeepName: true,
		}))
		if err != nil {
			t.Fatalf("drop into %q: %v", folder, err)
		}
		if folder == "" && (res.Msg.Path != "Plan v2.pdf" || res.Msg.Markdown != "[Plan v2.pdf](./Plan%20v2.pdf)") {
			t.Errorf("drop into the root: %v", res.Msg)
		}
	}
	if _, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
		NotebookId: id, FileName: ".bashrc", Data: []byte("x"), KeepName: true,
	})); err == nil {
		t.Error("hidden file dropped")
	}
	ideas, err := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id, Folder: "ideas"}))
	var names []string
	for _, f := range ideas.Msg.GetFiles() {
		names = append(names, f.Path)
	}
	if err != nil || len(names) != 3 || names[0] != img.Msg.Path || names[1] != "ideas/Plan v2 2.pdf" || names[2] != "ideas/Plan v2.pdf" {
		t.Errorf("files in ideas: %v %v", names, err)
	}
	if _, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: id, Path: "ideas/Plan v2 2.pdf"})); err != nil {
		t.Errorf("delete file: %v", err)
	}

	// Links resolve by file name, title or relative path; backlinks find them.
	for target, want := range map[string]string{
		"Groceries":                     list.Summary.Path,
		"groceries":                     list.Summary.Path,
		"../" + journal.Summary.Path:    journal.Summary.Path,
		"Garden":                        garden.Summary.Path,
		"Nope":                          "",
		"https://example.com/Garden.md": "",
	} {
		res, err := c.ResolveLink(ctx, connect.NewRequest(&v1.ResolveLinkRequest{NotebookId: id, FromPath: garden.Summary.Path, Target: target}))
		if err != nil || res.Msg.Path != want {
			t.Errorf("resolve %q: %q %v", target, res.Msg.GetPath(), err)
		}
	}
	for _, target := range []string{list.Summary.Path, journal.Summary.Path} {
		back, err := c.GetBacklinks(ctx, connect.NewRequest(&v1.GetBacklinksRequest{NotebookId: id, Path: target}))
		if err != nil || len(back.Msg.Notes) != 1 || back.Msg.Notes[0].Path != garden.Summary.Path {
			t.Errorf("backlinks of %s: %v %v", target, back, err)
		}
	}
	graph, err := c.GetLinkGraph(ctx, connect.NewRequest(&v1.GetLinkGraphRequest{NotebookId: id}))
	if err != nil {
		t.Fatal(err)
	}
	from := map[string][]string{}
	pairs := map[[2]int32]bool{}
	for _, l := range graph.Msg.Links {
		if pairs[[2]int32{l.From, l.To}] {
			t.Errorf("link %v twice", l)
		}
		pairs[[2]int32{l.From, l.To}] = true
		from[graph.Msg.Notes[l.From].Path] = append(from[graph.Msg.Notes[l.From].Path], graph.Msg.Notes[l.To].Path)
	}
	if got := from[garden.Summary.Path]; len(got) != 2 || !strings.Contains(strings.Join(got, " "), list.Summary.Path) ||
		!strings.Contains(strings.Join(got, " "), journal.Summary.Path) {
		t.Errorf("graph links from the garden: %v", got)
	}

	// A notebook outside the app's storage needs permission and an empty folder.
	target := filepath.Join(dir, "shared", "Notes")
	_, err = c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_Empty{Empty: true}, TargetPath: target}))
	if connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Errorf("target path without permission: %v", err)
	}

	all, err := c.SyncAll(ctx, connect.NewRequest(&v1.SyncAllRequest{}))
	if err != nil || len(all.Msg.Statuses) != 0 {
		t.Errorf("sync all without remotes: %v %v", all, err)
	}
}

func TestFoldersAndNoteSettingsOverGRPC(t *testing.T) {
	ctx := context.Background()
	c := client(t, filepath.Join(t.TempDir(), "data"))
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "Book", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	save := func(folder, content string) *v1.Note {
		t.Helper()
		res, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Folder: folder, Content: content}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg.Note
	}
	list := func(folder string, reverse bool) []string {
		t.Helper()
		res, err := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{
			NotebookId: id, Folder: folder, Recursive: folder == "", Sort: v1.SortOrder_SORT_ORDER_TITLE_ASC, Reverse: reverse,
		}))
		if err != nil {
			t.Fatal(err)
		}
		var paths []string
		for _, n := range res.Msg.Notes {
			paths = append(paths, n.Path)
		}
		return paths
	}
	clean := func(what string) {
		t.Helper()
		st, err := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: id}))
		if err != nil || st.Msg.PendingChanges != 0 {
			t.Errorf("%s left uncommitted changes: %v %v", what, st, err)
		}
	}

	// Names come from the heading; a second note with the same title is
	// numbered.
	a := save("", "# My Idea\n\none\n")
	b := save("", "# My Idea\n\ntwo\n")
	z := save("", "# Zebra\n")
	if a.Summary.Path != "my_idea.md" || b.Summary.Path != "my_idea_2.md" {
		t.Errorf("names %s %s", a.Summary.Path, b.Summary.Path)
	}
	if got := list("", true); strings.Join(got, ",") != "zebra.md,my_idea_2.md,my_idea.md" {
		t.Errorf("reversed by title: %v", got)
	}

	// Several notes move and are deleted in one go.
	if _, err := c.CreateFolder(ctx, connect.NewRequest(&v1.CreateFolderRequest{NotebookId: id, Path: "old/inner"})); err != nil {
		t.Fatal(err)
	}
	moved, err := c.MoveNotes(ctx, connect.NewRequest(&v1.MoveNotesRequest{NotebookId: id, Paths: []string{a.Summary.Path, b.Summary.Path}, Folder: "old/inner"}))
	if err != nil || strings.Join(moved.Msg.Paths, ",") != "old/inner/my_idea.md,old/inner/my_idea_2.md" {
		t.Fatalf("move %v %v", moved, err)
	}
	clean("move")
	if _, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: id, Paths: []string{z.Summary.Path, moved.Msg.Paths[1]}})); err != nil {
		t.Fatal(err)
	}
	clean("delete")

	// Folders are renamed and deleted with everything in them.
	if _, err := c.RenameFolder(ctx, connect.NewRequest(&v1.RenameFolderRequest{NotebookId: id, Path: "old", NewPath: "new"})); err != nil {
		t.Fatal(err)
	}
	if got := list("", false); strings.Join(got, ",") != "new/inner/my_idea.md" {
		t.Errorf("after folder rename: %v", got)
	}
	clean("folder rename")
	if _, err := c.RenameFolder(ctx, connect.NewRequest(&v1.RenameFolderRequest{NotebookId: id, Path: "new", NewPath: "new/deeper"})); err == nil {
		t.Error("folder moved into itself")
	}
	// Images for a note in the top folder go there.
	img, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{NotebookId: id, NotePath: "new/inner/my_idea.md", FileName: "a.png", Data: []byte("png")}))
	if err != nil || !strings.HasPrefix(img.Msg.Path, "new/inner/a-") {
		t.Errorf("attachment in a folder %v %v", img, err)
	}
	top := save("", "# Top\n")
	img, err = c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{NotebookId: id, NotePath: top.Summary.Path, FileName: "a.png", Data: []byte("png")}))
	if err != nil || strings.Contains(img.Msg.Path, "/") {
		t.Errorf("attachment in the top folder %v %v", img, err)
	}
	if _, err := c.DeleteNote(ctx, connect.NewRequest(&v1.DeleteNoteRequest{NotebookId: id, Paths: []string{top.Summary.Path, img.Msg.Path}})); err != nil {
		t.Fatal(err)
	}
	zip, err := c.ExportZip(ctx, connect.NewRequest(&v1.ExportZipRequest{NotebookId: id}))
	if err != nil || !strings.HasPrefix(zip.Msg.FileName, "Book-") || !bytes.Contains(zip.Msg.Data, []byte("Book/new/inner/my_idea.md")) ||
		bytes.Contains(zip.Msg.Data, []byte(".git/")) {
		t.Errorf("zip %s %v", zip.Msg.GetFileName(), err)
	}
	if _, err := c.DeleteFolder(ctx, connect.NewRequest(&v1.DeleteFolderRequest{NotebookId: id, Path: "new"})); err != nil {
		t.Fatal(err)
	}
	if got := list("", false); len(got) != 0 {
		t.Errorf("after folder delete: %v", got)
	}
	clean("folder delete")

	// Note settings: other extensions, front matter keys and titles.
	p := nb.Msg
	if strings.Join(p.NoteExtensions, ",") != ".md,.markdown,.txt" || p.FrontMatter.TagsKey != "tags" || p.TitleFrom != v1.TitleFrom_TITLE_FROM_HEADING {
		t.Errorf("defaults %v", p)
	}
	p.NoteExtensions = []string{"org", ".MD"}
	p.TitleFrom = v1.TitleFrom_TITLE_FROM_FRONT_MATTER
	p.FrontMatter = &v1.FrontMatter{CreatedKey: "date", TagsKey: "keywords", DateFormat: v1.DateFormat_DATE_FORMAT_DATE, Extra: "author: me"}
	up, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: p}))
	if err != nil || strings.Join(up.Msg.NoteExtensions, ",") != ".org,.md" || up.Msg.FrontMatter.ModifiedKey != "modified" {
		t.Fatalf("update %v %v", up, err)
	}
	p.FrontMatter.Extra = "- not a map"
	if _, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: p})); err == nil {
		t.Error("list accepted as extra front matter")
	}
	res, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "# Heading\n", Tags: &v1.TagList{Tags: []string{"x"}}}))
	if err != nil {
		t.Fatal(err)
	}
	n := res.Msg.Note
	today := time.Now().Format("2006-01-02")
	if n.Summary.Path != "heading.org" || n.Raw != "---\ndate: "+today+"\nmodified: "+today+"\nauthor: me\nkeywords: [x]\n---\n\n# Heading\n" ||
		strings.Join(n.FrontMatterTags, ",") != "x" {
		t.Errorf("note with settings %s\n%s", n.Summary.Path, n.Raw)
	}
	titled, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "---\ntitle: From front\n---\n# Heading\n", Raw: true}))
	if err != nil || titled.Msg.Note.Summary.Title != "From front" || titled.Msg.Note.Summary.Path != "heading_2.org" {
		t.Errorf("title %v %v", titled, err)
	}
	if got := list("", false); len(got) != 2 {
		t.Errorf("notes with .org: %v", got)
	}
}

func TestTargetPath(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	svc, err := service.New(filepath.Join(dir, "data"))
	if err != nil {
		t.Fatal(err)
	}
	svc.AllowExistingPaths = true
	target := filepath.Join(dir, "shared", "Notes")
	nb, err := svc.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_Empty{Empty: true}, TargetPath: target}))
	if err != nil || nb.Msg.Path != target {
		t.Fatalf("create in target: %v %v", nb, err)
	}
	_, err = svc.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_Empty{Empty: true}, TargetPath: target}))
	if connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Errorf("non-empty target: %v", err)
	}
	// Removing it forgets the notebook but keeps the folder.
	if _, err := svc.DeleteNotebook(ctx, connect.NewRequest(&v1.DeleteNotebookRequest{Id: nb.Msg.Id, DeleteFiles: true})); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(target, ".git")); err != nil {
		t.Errorf("shared folder deleted: %v", err)
	}
}
