package server

import (
	"context"
	"fmt"
	"path/filepath"
	"testing"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestShallowClone(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	bare := filepath.Join(dir, "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	remote := &v1.Remote{Url: "file://" + bare, AuthType: v1.AuthType_AUTH_TYPE_NONE}
	laptop := client(t, filepath.Join(dir, "laptop"))
	nb, err := laptop.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: remote}}))
	if err != nil {
		t.Fatal(err)
	}
	for i := range 6 {
		if _, err := laptop.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: nb.Msg.Id, Content: fmt.Sprintf("# Note %d\n", i)})); err != nil {
			t.Fatal(err)
		}
	}
	if _, err := laptop.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: nb.Msg.Id})); err != nil {
		t.Fatal(err)
	}

	phone := client(t, filepath.Join(dir, "phone"))
	shallow, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: remote}, CloneDepth: 2,
	}))
	if err != nil {
		t.Fatal(err)
	}
	id := shallow.Msg.Id
	log, err := phone.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id}))
	if err != nil || len(log.Msg.Commits) != 2 || !log.Msg.Shallow {
		t.Fatalf("log %v %v", log, err)
	}
	notes, _ := phone.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{NotebookId: id}))
	if len(notes.Msg.Notes) != 6 {
		t.Errorf("notes %d", len(notes.Msg.Notes))
	}
	if _, err := phone.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Content: "# From the phone\n"})); err != nil {
		t.Fatal(err)
	}
	if st, err := phone.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id})); err != nil || st.Msg.Error != "" {
		t.Fatalf("sync %v %v", st, err)
	}
	res, err := phone.FetchHistory(ctx, connect.NewRequest(&v1.FetchHistoryRequest{NotebookId: id}))
	if err != nil || res.Msg.Shallow {
		t.Fatalf("fetch history %v %v", res, err)
	}
	log, _ = phone.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id}))
	if len(log.Msg.Commits) != 7 || log.Msg.Shallow {
		t.Errorf("full log %d %v", len(log.Msg.Commits), log.Msg.Shallow)
	}
}
