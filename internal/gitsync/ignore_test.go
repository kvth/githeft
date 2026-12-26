package gitsync

import (
	"strings"
	"testing"
)

func TestIgnoredFilesStayOut(t *testing.T) {
	a, _ := setup(t)
	a.write(".gitignore", "*.swp\nprivate/\n")
	a.write("note.md.swp", "x")
	a.write("private/secret.md", "secret\n")
	a.write("sub/.gitignore", "local.md\n")
	a.write("sub/local.md", "local\n")
	a.write("sub/kept.md", "kept\n")
	p, err := a.repo.Pending()
	if err != nil {
		t.Fatal(err)
	}
	if got := strings.Join(p, ","); got != ".gitignore,sub/.gitignore,sub/kept.md" {
		t.Errorf("pending %s", got)
	}
}

func TestCommitLeavesIgnoredOut(t *testing.T) {
	a, _ := setup(t)
	a.write(".gitignore", "private/\n*.log\n")
	a.commit("Ignore", ".gitignore")
	a.write("private/secret.md", "secret\n")
	a.write("debug.log", "log\n")
	a.commit("Saved", "private/secret.md", "debug.log")
	if _, err := a.repo.FileAt(a.log("")[0].Hash, "private/secret.md"); err == nil {
		t.Error("an ignored note was committed")
	}
	// A file tracked already is not ignored, as in git.
	a.write(".gitignore", "private/\n*.log\nnote.md\n")
	a.write("note.md", "still synced\n")
	a.commit("Edited", ".gitignore", "note.md")
	if data, err := a.repo.FileAt(a.log("")[0].Hash, "note.md"); err != nil || string(data) != "still synced\n" {
		t.Errorf("tracked note %q %v", data, err)
	}
}
