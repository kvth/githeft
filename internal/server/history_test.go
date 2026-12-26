package server

import (
	"context"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestHistoryOverGRPC(t *testing.T) {
	ctx := context.Background()
	api := client(t, t.TempDir())
	nb, err := api.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "Notes", Source: &v1.CreateNotebookRequest_Empty{Empty: true},
		Remote: &v1.Remote{Url: "git@github.com:me/notes.git", AuthType: v1.AuthType_AUTH_TYPE_SSH, SshKeyId: "x"},
	}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	if nb.Msg.WebUrl != "https://github.com/me/notes" || nb.Msg.WebName != "GitHub" {
		t.Errorf("web %q %q", nb.Msg.WebUrl, nb.Msg.WebName)
	}
	save := func(path, text string) *v1.Note {
		t.Helper()
		res, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Path: path, Content: text, Raw: true}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg.Note
	}
	note := save("", "# First\n")
	save(note.Summary.Path, "# First\n\nmore\n")

	log, err := api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id, Path: note.Summary.Path}))
	if err != nil || len(log.Msg.Commits) != 2 || log.Msg.More {
		t.Fatalf("log %v %v", log, err)
	}
	latest, first := log.Msg.Commits[0], log.Msg.Commits[1]
	if !latest.Local || latest.WebUrl != "" {
		t.Errorf("an unsynced commit has no page on the host: %+v", latest)
	}
	commit, err := api.GetCommit(ctx, connect.NewRequest(&v1.GetCommitRequest{NotebookId: id, Hash: latest.Hash}))
	if err != nil || len(commit.Msg.Files) != 1 || commit.Msg.Files[0].Additions != 2 || commit.Msg.Files[0].Type != v1.ChangeType_CHANGE_TYPE_MODIFIED {
		t.Fatalf("commit %v %v", commit, err)
	}
	diff, err := api.GetFileDiff(ctx, connect.NewRequest(&v1.GetFileDiffRequest{NotebookId: id, Hash: latest.Hash, Path: note.Summary.Path}))
	if err != nil || len(diff.Msg.Lines) != 3 || diff.Msg.Lines[2].Text != "more" || diff.Msg.Lines[2].Kind != v1.DiffLineKind_DIFF_LINE_KIND_ADDED {
		t.Fatalf("diff %v %v", diff, err)
	}
	old, err := api.GetFile(ctx, connect.NewRequest(&v1.GetFileRequest{NotebookId: id, Path: note.Summary.Path, Commit: first.Hash}))
	if err != nil || string(old.Msg.Data) != "# First\n" {
		t.Fatalf("old file %q %v", old.Msg.GetData(), err)
	}
	if _, err := api.GetCommit(ctx, connect.NewRequest(&v1.GetCommitRequest{NotebookId: id, Hash: strings.Repeat("ab", 20)})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("unknown commit: %v", err)
	}

	// Looking at the older version: read only, no sync.
	co, err := api.Checkout(ctx, connect.NewRequest(&v1.CheckoutRequest{NotebookId: id, Hash: first.Hash}))
	if err != nil || co.Msg.Status.CheckedOut.GetHash() != first.Hash {
		t.Fatalf("checkout %v %v", co, err)
	}
	got, err := api.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: note.Summary.Path}))
	if err != nil || got.Msg.Raw != "# First\n" {
		t.Fatalf("note at the old commit %v %v", got, err)
	}
	if _, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "new"})); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("save while checked out: %v", err)
	}
	if st, err := api.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id})); err != nil || st.Msg.CheckedOut == nil || st.Msg.Error != "" {
		t.Errorf("sync while checked out %v %v", st, err)
	}

	// Keeping it brings the old version back as a new commit.
	restored, err := api.Restore(ctx, connect.NewRequest(&v1.RestoreRequest{NotebookId: id, Hash: first.Hash}))
	if err != nil || len(restored.Msg.Paths) != 1 {
		t.Fatalf("restore %v %v", restored, err)
	}
	st, _ := api.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: id}))
	if st.Msg.CheckedOut != nil || st.Msg.PendingChanges != 0 {
		t.Errorf("status after restore %v", st.Msg)
	}
	got, _ = api.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: note.Summary.Path}))
	if got.Msg.Raw != "# First\n" || got.Msg.WebUrl != "https://github.com/me/notes/blob/main/"+note.Summary.Path {
		t.Errorf("restored note %q %q", got.Msg.Raw, got.Msg.WebUrl)
	}
	log, _ = api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id}))
	// The note's three, and the .gitignore the notebook started with.
	if len(log.Msg.Commits) != 4 || !strings.HasPrefix(log.Msg.Commits[0].Subject, "Restored "+filepath.ToSlash(note.Summary.Path)) {
		t.Errorf("log after restore %v", log.Msg.Commits)
	}
}

func TestRevertOverGRPC(t *testing.T) {
	ctx := context.Background()
	api := client(t, filepath.Join(t.TempDir(), "data"))
	nb, err := api.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "n", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	save := func(path, text string) string {
		t.Helper()
		res, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Path: path, Content: text, Raw: true}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg.Note.Summary.Path
	}
	latest := func() string {
		log, _ := api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id, Limit: 1}))
		return log.Msg.Commits[0].Hash
	}
	path := save("", "# Note\n\none\ntwo\nthree\nfour\n")
	save(path, "# Note\n\none\nTWO\nthree\nfour\n")
	edit := latest()
	save(path, "# Note\n\none\nTWO\nthree\nfour\nfive\n")
	res, err := api.RevertCommit(ctx, connect.NewRequest(&v1.RevertCommitRequest{NotebookId: id, Hash: edit}))
	if err != nil || len(res.Msg.Paths) != 1 {
		t.Fatalf("revert %v %v", res, err)
	}
	got, _ := api.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: path}))
	if got.Msg.Raw != "# Note\n\none\ntwo\nthree\nfour\nfive\n" {
		t.Errorf("after undo %q", got.Msg.Raw)
	}
	save(path, "# Note\n\none\ntwo\nthree\nFOUR\nfive\n")
	four := latest()
	save(path, "# Note\n\none\ntwo\nthree\n4\nfive\n")
	if _, err := api.RevertCommit(ctx, connect.NewRequest(&v1.RevertCommitRequest{NotebookId: id, Hash: four})); connect.CodeOf(err) != connect.CodeFailedPrecondition || !strings.Contains(err.Error(), path) {
		t.Errorf("conflict %v", err)
	}
}

func TestCompareOverGRPC(t *testing.T) {
	ctx := context.Background()
	api := client(t, filepath.Join(t.TempDir(), "data"))
	nb, err := api.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "n", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	res, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "# Note\n\none\n", Raw: true}))
	if err != nil {
		t.Fatal(err)
	}
	path := res.Msg.Note.Summary.Path
	log, _ := api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id, Limit: 1}))
	then := log.Msg.Commits[0].Hash
	if _, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Path: path, Content: "# Note\n\none\ntwo\n", Raw: true})); err != nil {
		t.Fatal(err)
	}
	cmp, err := api.CompareVersions(ctx, connect.NewRequest(&v1.CompareVersionsRequest{NotebookId: id, From: then}))
	if err != nil || len(cmp.Msg.Files) != 1 || cmp.Msg.Files[0].Additions != 1 || cmp.Msg.From.Hash != then {
		t.Fatalf("compare %v %v", cmp, err)
	}
	diff, err := api.GetFileDiff(ctx, connect.NewRequest(&v1.GetFileDiffRequest{NotebookId: id, From: then, Path: path}))
	if err != nil || diff.Msg.Change.Additions != 1 || len(diff.Msg.Lines) == 0 {
		t.Errorf("file %v %v", diff, err)
	}
	if _, err := api.CompareVersions(ctx, connect.NewRequest(&v1.CompareVersionsRequest{NotebookId: id, From: "nope"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("unknown version %v", err)
	}
}
