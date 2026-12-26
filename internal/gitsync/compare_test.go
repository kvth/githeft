package gitsync

import (
	"context"
	"os"
	"path/filepath"
	"testing"
)

func TestCompare(t *testing.T) {
	a, b := setup(t)
	first := a.log("")[0].Hash
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 2 changed\nline 3\nline 4\n")
	a.commit("Edit", "note.md")
	a.write("new.md", "new\n")
	a.commit("New", "new.md")
	os.MkdirAll(filepath.Join(a.repo.Path, "sub"), 0o755)
	os.Rename(filepath.Join(a.repo.Path, "other.md"), filepath.Join(a.repo.Path, "sub/other.md"))
	a.commit("Move", "other.md", "sub/other.md")

	from, to, changes, err := a.repo.Compare(first[:8], "")
	if err != nil {
		t.Fatal(err)
	}
	if from.Hash != first || to.Subject != "Move" {
		t.Errorf("versions %v %v", from.Subject, to.Subject)
	}
	type c struct {
		path, old string
		kind      ChangeKind
	}
	var got []c
	for _, ch := range changes {
		got = append(got, c{ch.Path, ch.OldPath, ch.Kind})
	}
	want := []c{{"new.md", "", Added}, {"note.md", "", Modified}, {"sub/other.md", "other.md", Renamed}}
	if len(got) != len(want) {
		t.Fatalf("changes %+v", got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("change %d %+v, want %+v", i, got[i], want[i])
		}
	}

	ch, lines, err := a.repo.CompareFile(first, "", "note.md", "", false)
	if err != nil || ch.Additions != 1 || ch.Deletions != 1 || len(lines) == 0 {
		t.Errorf("file %+v %d %v", ch, len(lines), err)
	}
	if ch, _, err := a.repo.CompareFile(first, "", "sub/other.md", "other.md", false); err != nil || ch.Kind != Renamed || ch.Additions != 0 {
		t.Errorf("moved file %+v %v", ch, err)
	}
	if ch, _, err := a.repo.CompareFile("", first, "new.md", "", false); err != nil || ch.Kind != Deleted {
		t.Errorf("the other way round %+v %v", ch, err)
	}

	// Branches, also one only on the remote.
	if _, err := a.repo.SwitchBranch("idea", true, Signature{}); err != nil {
		t.Fatal(err)
	}
	a.write("idea.md", "idea\n")
	a.commit("Idea", "idea.md")
	a.sync()
	if err := b.repo.Fetch(context.Background(), b.rem); err != nil {
		t.Fatal(err)
	}
	_, _, changes, err = a.repo.Compare("main", "idea")
	if err != nil || len(changes) != 1 || changes[0].Path != "idea.md" {
		t.Errorf("branches %+v %v", changes, err)
	}
	// b has the branch only as the remote's, and main as cloned.
	_, to, changes, err = b.repo.Compare("", "idea")
	if err != nil || len(changes) != 4 || to.Subject != "Idea" {
		t.Errorf("branch on the remote %v %d %v", to.Subject, len(changes), err)
	}
	if _, _, _, err := a.repo.Compare("nope", ""); err == nil {
		t.Error("unknown version")
	}
}
