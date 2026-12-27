package server

import (
	"context"
	"path/filepath"
	"testing"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/gen/githeft/v1/githeftv1connect"
)

func TestBranchesOverGRPC(t *testing.T) {
	ctx := context.Background()
	bare := filepath.Join(t.TempDir(), "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	remote := &v1.Remote{Url: "file://" + bare, AuthType: v1.AuthType_AUTH_TYPE_NONE}
	clone := func() (githeftv1connect.GitheftClient, string) {
		api := client(t, t.TempDir())
		nb, err := api.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
			Name: "Notes", Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: remote},
		}))
		if err != nil {
			t.Fatal(err)
		}
		return api, nb.Msg.Id
	}
	phone, id := clone()
	save := func(api githeftv1connect.GitheftClient, id, path, text string) {
		t.Helper()
		if _, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Path: path, Content: text, Raw: true})); err != nil {
			t.Fatal(err)
		}
	}
	sync := func(api githeftv1connect.GitheftClient, id string) *v1.SyncStatus {
		t.Helper()
		st, err := api.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id}))
		if err != nil || st.Msg.Error != "" {
			t.Fatalf("sync %v %v", st, err)
		}
		return st.Msg
	}
	save(phone, id, "", "# A\n")
	if st := sync(phone, id); st.Branch != "main" {
		t.Errorf("status branch %q", st.Branch)
	}

	if _, err := phone.SwitchBranch(ctx, connect.NewRequest(&v1.SwitchBranchRequest{NotebookId: id, Name: "work"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("missing branch: %v", err)
	}
	if _, err := phone.SwitchBranch(ctx, connect.NewRequest(&v1.SwitchBranchRequest{NotebookId: id, Name: "a b", CreateMissing: true})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("bad name: %v", err)
	}
	sw, err := phone.SwitchBranch(ctx, connect.NewRequest(&v1.SwitchBranchRequest{NotebookId: id, Name: "work", CreateMissing: true}))
	if err != nil || sw.Msg.Status.Branch != "work" {
		t.Fatalf("switch %v %v", sw, err)
	}
	save(phone, id, "", "# Work\n")
	sync(phone, id)
	nbs, _ := phone.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if b := nbs.Msg.Notebooks[0].Remote.Branch; b != "work" {
		t.Errorf("stored branch %q", b)
	}

	// Another device: the branch shows up after a fetch, and choosing it in
	// the notebook settings switches to it.
	laptop, lid := clone()
	list, err := laptop.ListBranches(ctx, connect.NewRequest(&v1.ListBranchesRequest{NotebookId: lid, Fetch: true}))
	if err != nil || list.Msg.FetchError != "" || len(list.Msg.Branches) != 2 {
		t.Fatalf("branches %v %v", list, err)
	}
	if w := list.Msg.Branches[1]; w.Name != "work" || w.Local || !w.Remote || w.Tip.Subject == "" {
		t.Errorf("work %+v", w)
	}
	nb := nbs.Msg.Notebooks[0]
	nb.Id = lid
	if _, err := laptop.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: nb})); err != nil {
		t.Fatal(err)
	}
	if _, err := laptop.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: lid, Path: "work.md"})); err != nil {
		t.Errorf("work note after switching in settings: %v", err)
	}

	// Back on main, merge work in, then delete it everywhere.
	if _, err := phone.SwitchBranch(ctx, connect.NewRequest(&v1.SwitchBranchRequest{NotebookId: id, Name: "main"})); err != nil {
		t.Fatal(err)
	}
	if _, err := phone.GetNote(ctx, connect.NewRequest(&v1.GetNoteRequest{NotebookId: id, Path: "work.md"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Errorf("work note on main: %v", err)
	}
	merged, err := phone.MergeBranch(ctx, connect.NewRequest(&v1.MergeBranchRequest{NotebookId: id, Name: "work"}))
	if err != nil || len(merged.Msg.ChangedPaths) != 1 || merged.Msg.Status.Branch != "main" {
		t.Fatalf("merge %v %v", merged, err)
	}
	if _, err := phone.DeleteBranch(ctx, connect.NewRequest(&v1.DeleteBranchRequest{NotebookId: id, Name: "main"})); connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Errorf("delete current: %v", err)
	}
	if _, err := phone.DeleteBranch(ctx, connect.NewRequest(&v1.DeleteBranchRequest{NotebookId: id, Name: "work", Remote: true})); err != nil {
		t.Fatal(err)
	}
	list, _ = phone.ListBranches(ctx, connect.NewRequest(&v1.ListBranchesRequest{NotebookId: id}))
	if len(list.Msg.Branches) != 1 || list.Msg.Branches[0].Name != "main" {
		t.Errorf("after delete %v", list.Msg.Branches)
	}
}

func TestRenameAndCompareBranchesOverGRPC(t *testing.T) {
	ctx := context.Background()
	bare := filepath.Join(t.TempDir(), "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	api := client(t, t.TempDir())
	nb, err := api.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name:   "Notes",
		Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: &v1.Remote{Url: "file://" + bare, AuthType: v1.AuthType_AUTH_TYPE_NONE}},
	}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	save := func(path, text string) {
		t.Helper()
		if _, err := api.SaveNote(ctx, connect.NewRequest(&v1.SaveNoteRequest{NotebookId: id, Path: path, Content: text, Raw: true})); err != nil {
			t.Fatal(err)
		}
	}
	save("", "# A\n")
	if _, err := api.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id})); err != nil {
		t.Fatal(err)
	}
	if _, err := api.SwitchBranch(ctx, connect.NewRequest(&v1.SwitchBranchRequest{NotebookId: id, Name: "idea", CreateMissing: true})); err != nil {
		t.Fatal(err)
	}
	save("", "# Idea\n")
	if _, err := api.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: id})); err != nil {
		t.Fatal(err)
	}

	rename := func(name, to string) (*connect.Response[v1.RenameBranchResponse], error) {
		return api.RenameBranch(ctx, connect.NewRequest(&v1.RenameBranchRequest{NotebookId: id, Name: name, NewName: to, Remote: true}))
	}
	if _, err := rename("idea", "main"); connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Errorf("taken name: %v", err)
	}
	if _, err := rename("idea", "a b"); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("bad name: %v", err)
	}
	res, err := rename("idea", "plan")
	if err != nil || res.Msg.Status.Branch != "plan" {
		t.Fatalf("rename %v %v", res, err)
	}
	nbs, _ := api.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if b := nbs.Msg.Notebooks[0].Remote.Branch; b != "plan" {
		t.Errorf("stored branch %q", b)
	}
	list, _ := api.ListBranches(ctx, connect.NewRequest(&v1.ListBranchesRequest{NotebookId: id, Fetch: true}))
	if len(list.Msg.Branches) != 2 || list.Msg.Branches[1].Name != "plan" || !list.Msg.Branches[1].Remote || !list.Msg.Branches[1].Current {
		t.Errorf("branches %v", list.Msg.Branches)
	}

	cmp, err := api.CompareVersions(ctx, connect.NewRequest(&v1.CompareVersionsRequest{NotebookId: id, From: "main", To: "plan"}))
	if err != nil || len(cmp.Msg.Files) != 1 || len(cmp.Msg.OnlyFrom) != 0 || len(cmp.Msg.OnlyTo) != 1 {
		t.Fatalf("compare %v %v", cmp, err)
	}
	if c := cmp.Msg.OnlyTo[0]; c.Origin != v1.CommitOrigin_COMMIT_ORIGIN_APP || c.Files != 1 {
		t.Errorf("commit only on plan %+v", c)
	}
	manual, err := api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id, Origin: v1.CommitOrigin_COMMIT_ORIGIN_MANUAL}))
	if err != nil || len(manual.Msg.Commits) != 0 {
		t.Errorf("by hand %v %v", manual, err)
	}
	app, err := api.ListCommits(ctx, connect.NewRequest(&v1.ListCommitsRequest{NotebookId: id, Origin: v1.CommitOrigin_COMMIT_ORIGIN_APP}))
	if err != nil || len(app.Msg.Commits) == 0 {
		t.Errorf("by the app %v %v", app, err)
	}
}
