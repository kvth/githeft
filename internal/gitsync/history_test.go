package gitsync

import (
	"errors"
	"os"
	"path/filepath"
	"slices"
	"testing"
)

func (d *device) commit(msg string, paths ...string) {
	d.t.Helper()
	if err := d.repo.Commit(msg, Signature{Name: "Test"}, paths...); err != nil {
		d.t.Fatal(err)
	}
}

func (d *device) log(file string) []CommitInfo {
	d.t.Helper()
	commits, _, err := d.repo.Log(file, AnyOrigin, 0, 100)
	if err != nil {
		d.t.Fatal(err)
	}
	return commits
}

func subjects(commits []CommitInfo) []string {
	var out []string
	for _, c := range commits {
		out = append(out, c.Subject)
	}
	return out
}

func TestHistory(t *testing.T) {
	a, _ := setup(t)
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 2 changed\nline 3\nline 4\n")
	a.commit("Updated note", "note.md")
	os.MkdirAll(filepath.Join(a.repo.Path, "sub"), 0o755)
	if err := os.Rename(filepath.Join(a.repo.Path, "other.md"), filepath.Join(a.repo.Path, "sub/other.md")); err != nil {
		t.Fatal(err)
	}
	a.commit("Moved other", "other.md", "sub/other.md")

	all := a.log("")
	if got := subjects(all); !slices.Equal(got, []string{"Moved other", "Updated note", "Added notes"}) {
		t.Fatalf("log %v", got)
	}
	if !all[0].Local || !all[1].Local || all[2].Local {
		t.Errorf("only the unsynced commits are local: %+v", all)
	}
	if got := subjects(a.log("note.md")); !slices.Equal(got, []string{"Updated note", "Added notes"}) {
		t.Errorf("note log %v", got)
	}
	type count struct{ add, del, files int }
	counts := func(commits []CommitInfo) (out []count) {
		for _, c := range commits {
			out = append(out, count{c.Additions, c.Deletions, c.Files})
		}
		return out
	}
	if got := counts(all); !slices.Equal(got, []count{{0, 0, 1}, {1, 1, 1}, {9, 0, 2}}) {
		t.Errorf("counts %v", got)
	}
	if got := counts(a.log("note.md")); !slices.Equal(got, []count{{1, 1, 1}, {8, 0, 1}}) {
		t.Errorf("note counts %v", got)
	}
	page, more, err := a.repo.Log("", AnyOrigin, 1, 1)
	if err != nil || len(page) != 1 || page[0].Subject != "Updated note" || !more {
		t.Errorf("page %v %v %v", subjects(page), more, err)
	}

	_, changes, err := a.repo.Show(all[0].Hash)
	if err != nil {
		t.Fatal(err)
	}
	if len(changes) != 1 || changes[0].Kind != Renamed || changes[0].Path != "sub/other.md" || changes[0].OldPath != "other.md" {
		t.Errorf("rename %+v", changes)
	}
	_, changes, _ = a.repo.Show(all[2].Hash)
	if len(changes) != 2 || changes[0].Kind != Added || changes[0].Path != "note.md" || changes[0].Additions != 8 {
		t.Errorf("first commit %+v", changes)
	}

	ch, lines, err := a.repo.FileDiff(all[1].Hash, "note.md", false)
	if err != nil {
		t.Fatal(err)
	}
	if ch.Additions != 1 || ch.Deletions != 1 {
		t.Errorf("stats %+v", ch)
	}
	var kinds []LineKind
	for _, l := range lines {
		kinds = append(kinds, l.Kind)
	}
	want := []LineKind{Skip, Same, Same, Same, Remove, Add, Same, Same}
	if !slices.Equal(kinds, want) || lines[0].Skipped != 2 || lines[4].Text != "line 2" || lines[4].OldLine != 6 ||
		lines[5].Text != "line 2 changed" || lines[5].NewLine != 6 {
		t.Errorf("diff %+v", lines)
	}
	if _, whole, _ := a.repo.FileDiff(all[1].Hash, "note.md", true); len(whole) != 9 {
		t.Errorf("whole file %d lines", len(whole))
	}

	data, err := a.repo.FileAt(all[2].Hash, "other.md")
	if err != nil || string(data) != "other\n" {
		t.Errorf("file at first commit %q %v", data, err)
	}
	if _, err := a.repo.FileAt(all[0].Hash, "other.md"); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("moved file still there: %v", err)
	}
}

func TestCheckoutAndRestore(t *testing.T) {
	a, _ := setup(t)
	first := a.log("")[0].Hash
	a.write("note.md", "changed\n")
	a.write("dir/new.md", "new\n")
	a.commit("Changed", "note.md", "dir/new.md")
	a.write("unsaved.md", "pending\n")

	if err := a.repo.Checkout(first, Signature{}); err != nil {
		t.Fatal(err)
	}
	if got, ok := a.repo.CheckedOut(); !ok || got.Hash != first {
		t.Fatalf("checked out %+v %v", got, ok)
	}
	if got := a.read("note.md"); got == "changed\n" {
		t.Error("the old note is not back")
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "dir")); !os.IsNotExist(err) {
		t.Errorf("the folder of a file that did not exist yet is still there: %v", err)
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "unsaved.md")); !os.IsNotExist(err) {
		t.Error("the uncommitted file was not committed before")
	}
	if err := a.repo.Commit("x", Signature{}, "note.md"); !errors.Is(err, ErrDetached) {
		t.Errorf("commit while detached: %v", err)
	}
	if _, err := a.repo.Sync(t.Context(), a.rem, Signature{}); !errors.Is(err, ErrDetached) {
		t.Errorf("sync while detached: %v", err)
	}
	if got := subjects(a.log("")); len(got) != 3 {
		t.Errorf("the log while detached starts at the branch: %v", got)
	}
	if a.repo.Branch() != DefaultBranch {
		t.Errorf("branch %s", a.repo.Branch())
	}

	if err := a.repo.Checkout("", Signature{}); err != nil {
		t.Fatal(err)
	}
	if _, ok := a.repo.CheckedOut(); ok {
		t.Fatal("still detached")
	}
	if a.read("note.md") != "changed\n" || a.read("dir/new.md") != "new\n" || a.read("unsaved.md") != "pending\n" {
		t.Error("the latest version is not back")
	}

	// Restoring one file, then everything, from a checked out commit.
	changed, err := a.repo.Restore(first, []string{"note.md"}, "", Signature{})
	if err != nil || !slices.Equal(changed, []string{"note.md"}) || a.read("note.md") == "changed\n" {
		t.Fatalf("restore note: %v %v", changed, err)
	}
	if err := a.repo.Checkout(first, Signature{}); err != nil {
		t.Fatal(err)
	}
	changed, err = a.repo.Restore(first, nil, "", Signature{})
	if err != nil || !slices.Equal(changed, []string{"dir/new.md", "unsaved.md"}) {
		t.Fatalf("restore all: %v %v", changed, err)
	}
	if _, ok := a.repo.CheckedOut(); ok {
		t.Error("restoring did not go back to the branch")
	}
	if pending, _ := a.repo.Pending(); len(pending) != 0 {
		t.Errorf("restore left changes: %v", pending)
	}
	if got := a.log("")[0].Subject; got != "Restored 2 files as of "+first[:7] && got != "Restored the notebook as of "+first[:7] {
		t.Errorf("subject %q", got)
	}
	a.sync()
}

func TestHistoryFollowsRenames(t *testing.T) {
	a, _ := setup(t)
	rename := func(from, to string) {
		t.Helper()
		os.MkdirAll(filepath.Dir(filepath.Join(a.repo.Path, to)), 0o755)
		if err := os.Rename(filepath.Join(a.repo.Path, from), filepath.Join(a.repo.Path, to)); err != nil {
			t.Fatal(err)
		}
	}
	body := "# Other\n\nA note with a few lines,\nso that a rename with an edit\nstill looks like the same note.\n"
	a.write("other.md", body)
	a.commit("Edited other", "other.md")
	rename("other.md", "renamed.md")
	a.commit("Renamed other", "other.md", "renamed.md")
	// Moved and edited at once, as relinking does.
	rename("renamed.md", "sub/renamed.md")
	a.write("sub/renamed.md", body+"and more\n")
	a.commit("Moved it", "renamed.md", "sub/renamed.md")
	a.write("note.md", "unrelated\n")
	a.commit("Unrelated", "note.md")
	a.write("sub/renamed.md", body+"and more\nlast\n")
	a.commit("Edited it", "sub/renamed.md")

	commits := a.log("sub/renamed.md")
	if got := subjects(commits); !slices.Equal(got, []string{"Edited it", "Moved it", "Renamed other", "Edited other", "Added notes"}) {
		t.Fatalf("log %v", got)
	}
	var paths []string
	for _, c := range commits {
		paths = append(paths, c.Path)
	}
	if want := []string{"sub/renamed.md", "sub/renamed.md", "renamed.md", "other.md", "other.md"}; !slices.Equal(paths, want) {
		t.Errorf("paths %v", paths)
	}
	// Each commit counts the file under its name then.
	if c := commits[3]; c.Files != 1 || c.Additions != 5 || c.Deletions != 1 {
		t.Errorf("before the rename: %+v", c)
	}
	if c := commits[1]; c.Files != 1 || c.Additions != 1 {
		t.Errorf("move: %+v", c)
	}
	// Pages keep following the old names.
	page, more, err := a.repo.Log("sub/renamed.md", AnyOrigin, 3, 1)
	if err != nil || len(page) != 1 || page[0].Path != "other.md" || !more {
		t.Errorf("page %+v %v %v", page, more, err)
	}

	// An old version comes back under the name it has now.
	changed, err := a.repo.Restore(commits[3].Hash, []string{"other.md"}, "sub/renamed.md", Signature{})
	if err != nil || !slices.Equal(changed, []string{"sub/renamed.md"}) {
		t.Fatalf("restore %v %v", changed, err)
	}
	if got := a.read("sub/renamed.md"); got != body {
		t.Errorf("restored %q", got)
	}
	if _, err := os.Stat(filepath.Join(a.repo.Path, "other.md")); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("the old name came back: %v", err)
	}
}
