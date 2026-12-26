package gitsync

import (
	"context"
	"fmt"
	"path/filepath"
	"testing"
)

func TestShallow(t *testing.T) {
	a, _ := setup(t)
	for i := range 5 {
		a.write("note.md", fmt.Sprintf("version %d\n", i))
		a.commit(fmt.Sprintf("v%d", i), "note.md")
	}
	a.sync()
	if a.repo.Shallow() {
		t.Error("a full clone is shallow")
	}
	rem := a.rem
	rem.Depth = 2
	r, err := Clone(context.Background(), filepath.Join(t.TempDir(), "s"), rem, a.repo.Hosts)
	if err != nil {
		t.Fatal(err)
	}
	s := &device{t: t, repo: r, rem: a.rem}
	if !s.repo.Shallow() {
		t.Fatal("not shallow")
	}
	// The history ends where it was cut off, without an error.
	commits := s.log("")
	if got := subjects(commits); len(got) != 2 || got[0] != "v4" || got[1] != "v3" {
		t.Errorf("log %v", got)
	}
	if commits[1].Files != 0 {
		t.Errorf("the first commit here counts as adding everything: %+v", commits[1])
	}
	if got := subjects(s.log("note.md")); len(got) != 2 {
		t.Errorf("file log %v", got)
	}
	if _, _, _, err := s.repo.Search("version", "", 0, 10, 100); err != nil {
		t.Errorf("search %v", err)
	}

	// Syncing both ways works.
	a.write("a.md", "from a\n")
	a.commit("A", "a.md")
	a.sync()
	s.write("s.md", "from s\n")
	s.commit("S", "s.md")
	s.sync()
	a.sync()
	if a.read("s.md") != "from s\n" || s.read("a.md") != "from a\n" {
		t.Errorf("synced %q %q", a.read("s.md"), s.read("a.md"))
	}
	s.write("s.md", "again\n")
	s.commit("S again", "s.md")
	s.sync()
	a.sync()
	if a.read("s.md") != "again\n" {
		t.Errorf("fast forward %q", a.read("s.md"))
	}

	// Older history comes on request, a few commits or all of it.
	before := len(s.log(""))
	if err := s.repo.FetchHistory(context.Background(), s.rem, 2); err != nil {
		t.Fatal(err)
	}
	if got := len(s.log("")); got <= before || !s.repo.Shallow() {
		t.Errorf("after fetching 2 more: %d commits (was %d), shallow %v", got, before, s.repo.Shallow())
	}
	if err := s.repo.FetchHistory(context.Background(), s.rem, 0); err != nil {
		t.Fatal(err)
	}
	if s.repo.Shallow() {
		t.Error("still shallow after fetching all")
	}
	if got, want := len(s.log("")), len(a.log("")); got != want {
		t.Errorf("%d commits, a has %d", got, want)
	}
	s.write("s.md", "full\n")
	s.commit("Full", "s.md")
	s.sync()
}
