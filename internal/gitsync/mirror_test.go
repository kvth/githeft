package gitsync

import (
	"context"
	"errors"
	"path/filepath"
	"testing"

	"github.com/go-git/go-git/v5"
)

func TestPushTo(t *testing.T) {
	a, _ := setup(t)
	dir := t.TempDir()
	bare := filepath.Join(dir, "backup.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	backup := Remote{URL: "file://" + bare}
	head, err := a.repo.PushTo(context.Background(), backup)
	if err != nil || head != a.repo.HeadHash() {
		t.Fatalf("push %q %v", head, err)
	}
	a.write("note.md", "changed\n")
	a.commit("Changed", "note.md")
	if _, err := a.repo.PushTo(context.Background(), backup); err != nil {
		t.Fatal(err)
	}
	if _, err := a.repo.PushTo(context.Background(), backup); err != nil {
		t.Errorf("again: %v", err)
	}
	c, err := Clone(context.Background(), filepath.Join(dir, "c"), backup, a.repo.Hosts)
	if err != nil {
		t.Fatal(err)
	}
	copyOf := &device{t: t, repo: c, rem: backup}
	if copyOf.read("note.md") != "changed\n" {
		t.Errorf("backup has %q", copyOf.read("note.md"))
	}

	// Someone else pushed there: it is no copy any more.
	copyOf.write("theirs.md", "theirs\n")
	copyOf.commit("Theirs", "theirs.md")
	copyOf.sync()
	a.write("note.md", "changed again\n")
	a.commit("Again", "note.md")
	if _, err := a.repo.PushTo(context.Background(), backup); !errors.Is(err, ErrMirrorDiverged) {
		t.Errorf("diverged: %v", err)
	}
}
