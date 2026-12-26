package server

import (
	"context"
	"path/filepath"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestIgnoredFiles(t *testing.T) {
	ctx := context.Background()
	c := client(t, filepath.Join(t.TempDir(), "data"))
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "n", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	// New notebooks start with a .gitignore, committed.
	gi, err := c.GetFile(ctx, connect.NewRequest(&v1.GetFileRequest{NotebookId: id, Path: ".gitignore"}))
	if err != nil {
		t.Fatal(err)
	}
	if st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: id})); st.Msg.PendingChanges != 0 {
		t.Errorf("pending after creating: %d", st.Msg.PendingChanges)
	}
	if _, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{
		NotebookId: id, Path: ".gitignore", Text: string(gi.Msg.Data) + "private/\n*.log\n",
		BaseRevision: gi.Msg.Revision, BaseText: string(gi.Msg.Data),
	})); err != nil {
		t.Fatal(err)
	}
	for _, folder := range []string{"", "private"} {
		if _, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{
			NotebookId: id, Folder: folder, Content: "# In " + folder + "\n", Tags: &v1.TagList{Tags: []string{"in" + folder}},
		})); err != nil {
			t.Fatal(err)
		}
	}
	for _, name := range []string{"debug.log", "kept.pdf"} {
		if _, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{NotebookId: id, FileName: name, Data: []byte("x"), KeepName: true})); err != nil {
			t.Fatal(err)
		}
	}

	list := func(hidden bool, folder string, recursive bool) *v1.ListNotesResponse {
		t.Helper()
		res, err := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id, Folder: folder, Recursive: recursive, Hidden: hidden}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	all := list(false, "", true)
	if len(all.Notes) != 1 || all.Notes[0].Path != "in.md" || all.Notes[0].Ignored || len(all.Folders) != 0 {
		t.Errorf("without hidden files: %v %v", all.Notes, all.Folders)
	}
	if search, _ := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id, Query: "private", Recursive: true})); len(search.Msg.Notes) != 0 {
		t.Errorf("search found an ignored note: %v", search.Msg.Notes)
	}
	all = list(true, "", true)
	ignored := map[string]bool{}
	for _, n := range all.Notes {
		ignored[n.Path] = n.Ignored
	}
	if len(ignored) != 2 || ignored["in.md"] || !ignored["private/in_private.md"] {
		t.Errorf("with hidden files: %v", ignored)
	}
	if len(all.Folders) != 1 || !all.Folders[0].Ignored {
		t.Errorf("folders %v", all.Folders)
	}
	files := func(hidden bool) map[string]bool {
		out := map[string]bool{}
		for _, f := range list(hidden, "", false).Files {
			out[f.Path] = f.Ignored
		}
		return out
	}
	if got := files(false); len(got) != 1 || got["kept.pdf"] {
		t.Errorf("files %v", got)
	}
	if got := files(true); !got["debug.log"] || got["kept.pdf"] || got[".gitignore"] {
		t.Errorf("files with hidden ones %v", got)
	}
	// Only what is not ignored is committed.
	st, _ := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: id}))
	if st.Msg.PendingChanges != 0 {
		t.Errorf("pending %d", st.Msg.PendingChanges)
	}
	// As in git, a file tracked already is not ignored, nor its folder.
	gi, _ = c.GetFile(ctx, connect.NewRequest(&v1.GetFileRequest{NotebookId: id, Path: ".gitignore"}))
	if _, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{
		NotebookId: id, Path: ".gitignore", Text: string(gi.Msg.Data) + "kept.pdf\nin.md\n",
		BaseRevision: gi.Msg.Revision, BaseText: string(gi.Msg.Data),
	})); err != nil {
		t.Fatal(err)
	}
	if got := files(false); len(got) != 1 || got["kept.pdf"] {
		t.Errorf("tracked file ignored: %v", got)
	}
	if all := list(false, "", true); len(all.Notes) != 1 || all.Notes[0].Ignored {
		t.Errorf("tracked note ignored: %v", all.Notes)
	}
	tags, _ := c.ListTags(ctx, connect.NewRequest(&v1.ListTagsRequest{NotebookId: id}))
	if len(tags.Msg.Tags) != 1 || tags.Msg.Tags[0].Name != "in" {
		t.Errorf("tags of ignored notes: %v", tags.Msg.Tags)
	}
}

func TestStorage(t *testing.T) {
	ctx := context.Background()
	c := client(t, filepath.Join(t.TempDir(), "data"))
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "n", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	for i := range 5 {
		if _, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "# Note " + string(rune('a'+i)) + "\n"})); err != nil {
			t.Fatal(err)
		}
	}
	st, err := c.GetStorage(ctx, connect.NewRequest(&v1.GetStorageRequest{NotebookId: id}))
	if err != nil || st.Msg.Files == 0 || st.Msg.History == 0 || st.Msg.LooseObjects < 15 || st.Msg.Packs != 0 {
		t.Fatalf("storage %v %v", st, err)
	}
	after, err := c.CompactNotebook(ctx, connect.NewRequest(&v1.CompactNotebookRequest{NotebookId: id}))
	if err != nil || after.Msg.LooseObjects != 0 || after.Msg.Packs != 1 || after.Msg.Compact || after.Msg.Files != st.Msg.Files {
		t.Errorf("compacted %v %v", after, err)
	}
	if notes, _ := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id})); len(notes.Msg.Notes) != 5 {
		t.Errorf("notes after compacting %d", len(notes.Msg.Notes))
	}
}
