package server

import (
	"context"
	"os"
	"path/filepath"
	"testing"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestMirrors(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	var urls []string
	for _, name := range []string{"remote.git", "backup.git"} {
		bare := filepath.Join(dir, name)
		if _, err := git.PlainInit(bare, true); err != nil {
			t.Fatal(err)
		}
		urls = append(urls, "file://"+bare)
	}
	c := client(t, filepath.Join(dir, "data"))
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: &v1.Remote{Url: urls[0], AuthType: v1.AuthType_AUTH_TYPE_NONE}},
	}))
	if err != nil {
		t.Fatal(err)
	}
	p := nb.Msg
	p.Mirrors = []*v1.Remote{{Url: urls[1], AuthType: v1.AuthType_AUTH_TYPE_NONE}}
	updated, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: p}))
	if err != nil || len(updated.Msg.Mirrors) != 1 {
		t.Fatalf("update %v %v", updated, err)
	}
	p.Mirrors = append(p.Mirrors, &v1.Remote{Url: urls[0]})
	if _, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: p})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("the remote as its own mirror: %v", err)
	}

	if _, err := c.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: p.Id, Content: "# Backed up\n"})); err != nil {
		t.Fatal(err)
	}
	st, err := c.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: p.Id}))
	if err != nil || st.Msg.Error != "" || len(st.Msg.Mirrors) != 1 || st.Msg.Mirrors[0].Error != "" || st.Msg.Mirrors[0].LastPush == 0 {
		t.Fatalf("sync %v %v", st, err)
	}
	copyDir := filepath.Join(dir, "copy")
	if _, err := git.PlainClone(copyDir, false, &git.CloneOptions{URL: urls[1], ReferenceName: plumbing.NewBranchReferenceName("main")}); err != nil {
		t.Fatal(err)
	}
	if data, err := os.ReadFile(filepath.Join(copyDir, "backed_up.md")); err != nil || len(data) == 0 {
		t.Errorf("the backup lacks the note: %v", err)
	}

	// A mirror that does not work is reported; the sync itself is fine.
	p.Mirrors = []*v1.Remote{{Url: "file://" + filepath.Join(dir, "nowhere.git")}}
	if _, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: p})); err != nil {
		t.Fatal(err)
	}
	st, _ = c.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: p.Id}))
	if st.Msg.Error != "" || len(st.Msg.Mirrors) != 1 || st.Msg.Mirrors[0].Error == "" {
		t.Errorf("broken mirror %v", st.Msg)
	}
}
