package gitsync

import (
	"context"
	"errors"
	"slices"
	"strings"
	"testing"
)

func (d *device) branches() map[string]Branch {
	d.t.Helper()
	list, err := d.repo.Branches()
	if err != nil {
		d.t.Fatal(err)
	}
	out := map[string]Branch{}
	for _, b := range list {
		out[b.Name] = b
	}
	return out
}

func (d *device) switchTo(name string, create bool) []string {
	d.t.Helper()
	changed, err := d.repo.SwitchBranch(name, create, Signature{Name: "Test"})
	if err != nil {
		d.t.Fatalf("switch to %s: %v", name, err)
	}
	return changed
}

func TestBranches(t *testing.T) {
	a, b := setup(t)
	if _, err := a.repo.SwitchBranch("drafts", false, Signature{}); !errors.Is(err, ErrNoBranch) {
		t.Fatalf("switch to a missing branch: %v", err)
	}
	if _, err := a.repo.SwitchBranch("bad..name", true, Signature{}); err == nil {
		t.Fatal("invalid name accepted")
	}

	// A new branch starts at the current commit and takes uncommitted
	// changes with it, committed to the branch that had them.
	a.write("note.md", "edited on main\n")
	if changed := a.switchTo("drafts", true); len(changed) != 0 {
		t.Errorf("a new branch changes nothing: %v", changed)
	}
	if got := a.read("note.md"); got != "edited on main\n" {
		t.Errorf("note %q", got)
	}
	if a.repo.Branch() != "drafts" {
		t.Fatalf("branch %s", a.repo.Branch())
	}
	a.write("draft.md", "a draft\n")
	a.sync() // pushes the new branch
	if bs := a.branches(); !bs["drafts"].Current || !bs["drafts"].Remote || !bs["main"].Local || bs["main"].Ahead != 1 {
		t.Errorf("branches %+v", bs)
	}

	// The other device sees the branch after a fetch and can switch to it.
	if err := b.repo.Fetch(context.Background(), b.rem); err != nil {
		t.Fatal(err)
	}
	if d := b.branches()["drafts"]; d.Local || !d.Remote || d.Tip == nil || d.Tip.Subject == "" {
		t.Errorf("remote branch %+v", d)
	}
	changed := b.switchTo("drafts", false)
	if !slices.Contains(changed, "draft.md") || b.read("draft.md") != "a draft\n" {
		t.Errorf("switch to the remote branch: %v %q", changed, b.read("draft.md"))
	}
	b.write("draft.md", "a draft\nfrom b\n")
	b.sync()

	// Back on main the draft is gone, and main syncs on its own.
	changed = a.switchTo("main", false)
	if !slices.Contains(changed, "draft.md") || !strings.HasPrefix(a.read("draft.md"), "<") {
		t.Errorf("draft still there on main: %v", changed)
	}
	if got := a.read("note.md"); got != "edited on main\n" {
		t.Errorf("main's note %q", got)
	}
	a.sync()
	if bs := a.branches(); bs["drafts"].Behind != 1 || bs["main"].Ahead != 0 {
		t.Errorf("after sync %+v", bs)
	}

	// Merging takes the local branch, which does not have b's edit yet.
	res, err := a.repo.MergeBranch("drafts", Signature{Name: "Test"})
	if err != nil {
		t.Fatal(err)
	}
	if a.read("draft.md") != "a draft\n" || a.read("note.md") != "edited on main\n" || len(res.Conflicts) != 0 {
		t.Errorf("merge: %+v draft %q note %q", res, a.read("draft.md"), a.read("note.md"))
	}
	if _, err := a.repo.MergeBranch("main", Signature{}); !errors.Is(err, ErrCurrentBranch) {
		t.Errorf("merge into itself: %v", err)
	}

	// Deleting: never the current branch; the local one only, then on the
	// remote too.
	if err := a.repo.DeleteBranch(context.Background(), "main", nil); !errors.Is(err, ErrCurrentBranch) {
		t.Errorf("delete current: %v", err)
	}
	if err := a.repo.DeleteBranch(context.Background(), "drafts", nil); err != nil {
		t.Fatal(err)
	}
	if d := a.branches()["drafts"]; d.Local || !d.Remote {
		t.Errorf("after local delete %+v", d)
	}
	if err := a.repo.DeleteBranch(context.Background(), "drafts", &a.rem); err != nil {
		t.Fatal(err)
	}
	if _, ok := a.branches()["drafts"]; ok {
		t.Error("drafts still listed")
	}
	// b still has it locally; a fetch drops the remote one.
	if err := b.repo.Fetch(context.Background(), b.rem); err != nil {
		t.Fatal(err)
	}
	if d := b.branches()["drafts"]; !d.Local || d.Remote || !d.Current {
		t.Errorf("b after remote delete %+v", d)
	}
}

func TestBranchInEmptyRepository(t *testing.T) {
	dir := t.TempDir()
	r, err := Init(dir, nil)
	if err != nil {
		t.Fatal(err)
	}
	d := &device{t: t, repo: r}
	d.switchTo("notes", true)
	d.write("a.md", "a\n")
	d.commit("First", "a.md")
	if r.Branch() != "notes" {
		t.Errorf("branch %s", r.Branch())
	}
	if bs := d.branches(); len(bs) != 1 || !bs["notes"].Current {
		t.Errorf("branches %+v", bs)
	}
}

func TestMergeDivergedBranches(t *testing.T) {
	a, _ := setup(t)
	a.switchTo("idea", true)
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1 on idea\nline 2\nline 3\nline 4\n")
	a.write("other.md", "other on idea\n")
	a.commit("Idea", "note.md", "other.md")
	a.switchTo("main", false)
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 2\nline 3\nline 4 on main\n")
	a.write("other.md", "other on main\n")
	a.commit("Main", "note.md", "other.md")

	res, err := a.repo.MergeBranch("idea", Signature{Name: "Test"})
	if err != nil {
		t.Fatal(err)
	}
	if got := a.read("note.md"); !strings.Contains(got, "line 1 on idea") || !strings.Contains(got, "line 4 on main") {
		t.Errorf("lines not merged: %q", got)
	}
	if a.read("other.md") != "other on main\n" || len(res.Conflicts) != 1 || a.read(res.Conflicts[0]) != "other on idea\n" {
		t.Errorf("conflict: %+v other %q", res, a.read("other.md"))
	}
	if log := a.log(""); log[0].Subject != "Merge branch idea into main" || len(log[0].Parents) != 2 {
		t.Errorf("merge commit %+v", log[0])
	}
}
