package gitsync

import (
	"context"
	"errors"
	"strings"
	"testing"
	"time"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
)

// byHand commits every change the way git on the command line does.
func (d *device) byHand(msg string, when time.Time) {
	d.t.Helper()
	wt, err := d.repo.repo.Worktree()
	if err != nil {
		d.t.Fatal(err)
	}
	if err := wt.AddWithOptions(&git.AddOptions{All: true}); err != nil {
		d.t.Fatal(err)
	}
	sig := &object.Signature{Name: "Me", Email: "me@example.com", When: when}
	if _, err := wt.Commit(msg, &git.CommitOptions{Author: sig, Committer: sig}); err != nil {
		d.t.Fatal(err)
	}
}

func TestCommitOrigin(t *testing.T) {
	a, _ := setup(t)
	a.write("note.md", "by hand\n")
	a.byHand("Added notes by hand", marked.Add(time.Hour))
	a.write("note.md", "by the app\n")
	a.commit("Updated Note note.md", "note.md")
	// From before Githeft named itself the committer: told by the message.
	a.write("old.md", "old\n")
	a.byHand("Updated Note old.md", marked.Add(-time.Hour))
	a.write("old.md", "older\n")
	a.byHand("Typo", marked.Add(-time.Hour))

	type c struct {
		subject string
		app     bool
	}
	var got []c
	for _, info := range a.log("") {
		got = append(got, c{info.Subject, info.ByApp})
	}
	want := []c{{"Typo", false}, {"Updated Note old.md", true}, {"Updated Note note.md", true}, {"Added notes by hand", false}, {"Added notes", true}}
	if len(got) != len(want) {
		t.Fatalf("log %+v", got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("commit %d %+v, want %+v", i, got[i], want[i])
		}
	}
	if l := a.log(""); l[2].Committer.Name != AppCommitter || l[2].Author.Name != "Test" || l[0].Committer.Name != "Me" {
		t.Errorf("committers %+v %+v", l[2], l[0])
	}

	manual, _, err := a.repo.Log("", ManualOrigin, 0, 10)
	if err != nil || len(manual) != 2 || manual[0].Subject != "Typo" || manual[1].Subject != "Added notes by hand" {
		t.Errorf("by hand %+v %v", subjects(manual), err)
	}
	page, more, err := a.repo.Log("", AppOrigin, 1, 1)
	if err != nil || len(page) != 1 || page[0].Subject != "Updated Note note.md" || !more {
		t.Errorf("by the app, second page %+v %v %v", subjects(page), more, err)
	}
	if only, _, err := a.repo.Log("note.md", ManualOrigin, 0, 10); err != nil || len(only) != 1 || only[0].Subject != "Added notes by hand" {
		t.Errorf("file by hand %+v %v", subjects(only), err)
	}
}

func TestSquashKeepsCommitsMadeByHand(t *testing.T) {
	a, b := setup(t)
	a.write("one.md", "1\n")
	a.commit("Added Note one.md", "one.md")
	a.write("two.md", "2\n")
	a.commit("Added Note two.md", "two.md")
	a.write("hand.md", "by hand\n")
	a.byHand("Wrote this myself", marked.Add(time.Hour))
	a.write("three.md", "3\n")
	a.commit("Added Note three.md", "three.md")
	a.write("four.md", "4\n")
	a.commit("Added Note four.md", "four.md")
	if _, err := a.repo.SyncWith(context.Background(), a.rem, Signature{Name: "Test"}, SyncOptions{Squash: true}); err != nil {
		t.Fatal(err)
	}
	b.sync()
	got := subjects(b.log(""))
	want := []string{"Changes to four.md, three.md", "Wrote this myself", "Added Note one.md", "Added Note two.md", "Added notes"}
	if len(got) != 5 || got[0] != want[0] || got[1] != want[1] || got[4] != want[4] {
		t.Fatalf("history %q, want %q", got, want)
	}
	if l := b.log(""); !l[0].ByApp || l[0].Committer.Name != AppCommitter || l[1].ByApp {
		t.Errorf("origins %+v %+v", l[0], l[1])
	}
}

func TestRenameBranch(t *testing.T) {
	a, b := setup(t)
	ctx := context.Background()
	a.switchTo("idea", true)
	a.write("idea.md", "idea\n")
	a.commit("Idea", "idea.md")
	a.sync()

	if err := a.repo.RenameBranch(ctx, "idea", "main", &a.rem); !errors.Is(err, ErrBranchExists) {
		t.Errorf("to a taken name: %v", err)
	}
	if err := a.repo.RenameBranch(ctx, "nope", "other", nil); !errors.Is(err, ErrNoBranch) {
		t.Errorf("missing branch: %v", err)
	}
	if err := a.repo.RenameBranch(ctx, "idea", "bad..name", nil); err == nil {
		t.Error("invalid name accepted")
	}

	// The current branch, here and on the remote: it stays shown and syncs
	// under the new name.
	if err := a.repo.RenameBranch(ctx, "idea", "plan", &a.rem); err != nil {
		t.Fatal(err)
	}
	if a.repo.Branch() != "plan" || a.read("idea.md") != "idea\n" {
		t.Errorf("branch %s, note %q", a.repo.Branch(), a.read("idea.md"))
	}
	bs := a.branches()
	if _, ok := bs["idea"]; ok || !bs["plan"].Current || !bs["plan"].Local || !bs["plan"].Remote || bs["plan"].Ahead != 0 {
		t.Errorf("branches %+v", bs)
	}
	a.write("idea.md", "idea\nmore\n")
	a.sync()
	if err := b.repo.Fetch(ctx, b.rem); err != nil {
		t.Fatal(err)
	}
	bs = b.branches()
	if _, ok := bs["idea"]; ok || !bs["plan"].Remote || bs["plan"].Tip.Subject != "Changes to idea.md" {
		t.Errorf("on the remote %+v", bs)
	}
	if cfg, _ := a.repo.repo.Config(); cfg.Branches["plan"] == nil || cfg.Branches["idea"] != nil {
		t.Errorf("tracking %+v", cfg.Branches)
	}

	// Only here: the remote keeps the old name.
	a.switchTo("main", false)
	if err := a.repo.RenameBranch(ctx, "plan", "mine", nil); err != nil {
		t.Fatal(err)
	}
	if bs := a.branches(); !bs["mine"].Local || bs["mine"].Remote || bs["plan"].Local || !bs["plan"].Remote {
		t.Errorf("renamed here %+v", bs)
	}

	// The remote's default branch stays; nothing changes anywhere.
	bare, err := git.PlainOpen(strings.TrimPrefix(a.rem.URL, "file://"))
	if err != nil {
		t.Fatal(err)
	}
	if err := bare.Storer.SetReference(plumbing.NewSymbolicReference(plumbing.HEAD, plumbing.NewBranchReferenceName("main"))); err != nil {
		t.Fatal(err)
	}
	if err := a.repo.RenameBranch(ctx, "main", "trunk", &a.rem); !errors.Is(err, ErrDefaultBranch) {
		t.Errorf("default branch: %v", err)
	}
	if bs := a.branches(); !bs["main"].Local || !bs["main"].Remote || !bs["main"].Current {
		t.Errorf("after refused rename %+v", bs)
	}
	if _, err := bare.Reference(plumbing.NewBranchReferenceName("trunk"), false); err == nil {
		t.Error("trunk made on the remote")
	}
	// Only here it can.
	if err := a.repo.RenameBranch(ctx, "main", "trunk", nil); err != nil || a.repo.Branch() != "trunk" {
		t.Errorf("rename here %v %s", err, a.repo.Branch())
	}
}

func TestRenameBranchWhileOlderCommitShown(t *testing.T) {
	a, _ := setup(t)
	a.write("note.md", "newer\n")
	a.commit("Newer", "note.md")
	old := a.log("")[1].Hash
	if err := a.repo.Checkout(old, Signature{}); err != nil {
		t.Fatal(err)
	}
	if err := a.repo.RenameBranch(context.Background(), "main", "trunk", nil); err != nil {
		t.Fatal(err)
	}
	if a.repo.Branch() != "trunk" {
		t.Errorf("branch %s", a.repo.Branch())
	}
	if err := a.repo.Checkout("", Signature{}); err != nil {
		t.Fatal(err)
	}
	if a.repo.Branch() != "trunk" || a.read("note.md") != "newer\n" {
		t.Errorf("back on %s with %q", a.repo.Branch(), a.read("note.md"))
	}
}

func TestBetween(t *testing.T) {
	a, _ := setup(t)
	a.switchTo("idea", true)
	a.write("idea.md", "idea\n")
	a.commit("Idea", "idea.md")
	a.write("idea.md", "idea 2\n")
	a.commit("Idea 2", "idea.md")
	a.switchTo("main", false)
	a.write("main.md", "main\n")
	a.commit("Main", "main.md")

	onlyMain, onlyIdea, moreMain, moreIdea, err := a.repo.Between("main", "idea", 1)
	if err != nil || subjects(onlyMain)[0] != "Main" || len(onlyIdea) != 1 || onlyIdea[0].Subject != "Idea 2" || moreMain || !moreIdea {
		t.Errorf("between %q %q %v %v %v", subjects(onlyMain), subjects(onlyIdea), moreMain, moreIdea, err)
	}
	if onlyIdea[0].Additions != 1 || onlyIdea[0].Files != 1 || !onlyIdea[0].ByApp {
		t.Errorf("counts %+v", onlyIdea[0])
	}
	if f, i, _, _, err := a.repo.Between("", "main", 10); err != nil || len(f) != 0 || len(i) != 0 {
		t.Errorf("same %v %v %v", f, i, err)
	}
}
