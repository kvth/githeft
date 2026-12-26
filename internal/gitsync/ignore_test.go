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
