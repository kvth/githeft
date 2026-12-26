package gitsync

import (
	"errors"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"
)

func TestRevert(t *testing.T) {
	a, _ := setup(t)
	head := func() string { return a.log("")[0].Hash }
	body := "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 2\nline 3\nline 4\n"

	// An edit is taken back; a later edit elsewhere in the file stays.
	a.write("note.md", strings.Replace(body, "line 2", "line 2 changed", 1))
	a.commit("Changed line 2", "note.md")
	edit := head()
	a.write("note.md", strings.Replace(strings.Replace(body, "line 2", "line 2 changed", 1), "line 4", "line 4 later", 1))
	a.commit("Changed line 4", "note.md")
	changed, err := a.repo.Revert(edit, Signature{})
	if err != nil || !slices.Equal(changed, []string{"note.md"}) {
		t.Fatalf("revert edit %v %v", changed, err)
	}
	if got := a.read("note.md"); got != strings.Replace(body, "line 4", "line 4 later", 1) {
		t.Errorf("after undoing the edit %q", got)
	}
	if c := a.log("")[0]; !strings.HasPrefix(c.Subject, "Undid “Changed line 2”") || !strings.Contains(c.Body, edit) {
		t.Errorf("commit %q %q", c.Subject, c.Body)
	}
	if p, _ := a.repo.Pending(); len(p) != 0 {
		t.Errorf("pending %v", p)
	}

	// Added files go, deleted ones come back, renamed ones get their name.
	a.write("new.md", "new\n")
	a.commit("Added new", "new.md")
	added := head()
	os.Remove(filepath.Join(a.repo.Path, "other.md"))
	a.commit("Deleted other", "other.md")
	deleted := head()
	if _, err := a.repo.Revert(deleted, Signature{}); err != nil || a.read("other.md") != "other\n" {
		t.Errorf("revert delete %v %q", err, a.read("other.md"))
	}
	if _, err := a.repo.Revert(added, Signature{}); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "new.md")); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("added file still there: %v", err)
	}
	os.MkdirAll(filepath.Join(a.repo.Path, "sub"), 0o755)
	os.Rename(filepath.Join(a.repo.Path, "other.md"), filepath.Join(a.repo.Path, "sub/other.md"))
	a.commit("Moved other", "other.md", "sub/other.md")
	if changed, err := a.repo.Revert(head(), Signature{}); err != nil || !slices.Equal(changed, []string{"other.md", "sub/other.md"}) {
		t.Errorf("revert move %v %v", changed, err)
	}
	if a.read("other.md") != "other\n" {
		t.Errorf("moved back %q", a.read("other.md"))
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "sub")); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("empty folder left: %v", err)
	}

	// Lines changed again since cannot be taken back: nothing changes.
	a.write("note.md", strings.Replace(a.read("note.md"), "line 3", "line 3 once", 1))
	a.commit("Line 3 once", "note.md")
	once := head()
	a.write("note.md", strings.Replace(a.read("note.md"), "line 3 once", "line 3 twice", 1))
	a.commit("Line 3 twice", "note.md")
	before := a.read("note.md")
	_, err = a.repo.Revert(once, Signature{})
	var conflict *RevertConflict
	if !errors.As(err, &conflict) || !slices.Equal(conflict.Paths, []string{"note.md"}) {
		t.Errorf("conflict %v", err)
	}
	if a.read("note.md") != before {
		t.Errorf("changed despite the conflict")
	}

	// Undoing it twice changes nothing the second time.
	if changed, err := a.repo.Revert(added, Signature{}); err != nil || len(changed) != 0 {
		t.Errorf("second undo %v %v", changed, err)
	}
}

func TestRevertAfterRename(t *testing.T) {
	a, _ := setup(t)
	body := "# Recipes\n\nPancakes with secret sauce\nand syrup\nand more lines\nto keep it alike\n"
	a.write("recipes.md", body)
	a.commit("Recipes", "recipes.md")
	a.write("recipes.md", strings.Replace(body, " with secret sauce", "", 1))
	a.commit("No more secret", "recipes.md")
	edit := a.log("")[0].Hash
	os.Rename(filepath.Join(a.repo.Path, "recipes.md"), filepath.Join(a.repo.Path, "cooking.md"))
	a.commit("Renamed", "recipes.md", "cooking.md")
	a.write("cooking.md", strings.Replace(body, " with secret sauce", "", 1)+"and butter\n")
	a.commit("Butter", "cooking.md")
	changed, err := a.repo.Revert(edit, Signature{})
	if err != nil || !slices.Equal(changed, []string{"cooking.md"}) {
		t.Fatalf("revert %v %v", changed, err)
	}
	if got := a.read("cooking.md"); got != body+"and butter\n" {
		t.Errorf("after undoing %q", got)
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "recipes.md")); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("the old name came back: %v", err)
	}
}
