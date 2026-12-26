package gitsync

import (
	"os"
	"path/filepath"
	"testing"
)

func TestSearch(t *testing.T) {
	a, _ := setup(t)
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nThe Secret plan\nline 3\nline 4\n")
	a.commit("Plan", "note.md")
	a.write("note.md", "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 3\nline 4 changed\n")
	a.commit("Dropped the plan", "note.md")
	a.write("other.md", "other\nsecret too\n")
	a.commit("Other secret", "other.md")
	os.Rename(filepath.Join(a.repo.Path, "note.md"), filepath.Join(a.repo.Path, "moved.md"))
	a.commit("Moved", "note.md", "moved.md")

	matches, next, more, err := a.repo.Search("SECRET", "", 0, 10, 100)
	if err != nil || more {
		t.Fatal(err, more)
	}
	type m struct {
		subject, path string
		before, after int
		line          string
	}
	var got []m
	for _, x := range matches {
		got = append(got, m{x.Commit.Subject, x.Path, x.Before, x.After, x.Line})
	}
	want := []m{
		{"Other secret", "other.md", 0, 1, "secret too"},
		{"Dropped the plan", "note.md", 1, 0, "The Secret plan"},
		{"Plan", "note.md", 0, 1, "The Secret plan"},
	}
	if len(got) != len(want) {
		t.Fatalf("matches %+v", got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("match %d: %+v, want %+v", i, got[i], want[i])
		}
	}
	if next != 5 {
		t.Errorf("next %d", next)
	}

	// In one file, followed through its move.
	matches, _, _, _ = a.repo.Search("secret", "moved.md", 0, 10, 100)
	if len(matches) != 2 || matches[0].Commit.Subject != "Dropped the plan" || matches[0].Path != "note.md" {
		t.Errorf("in one file %+v", matches)
	}

	// Pages: one match at a time, and a few commits at a time.
	page, next, more, _ := a.repo.Search("secret", "", 0, 1, 100)
	if len(page) != 1 || !more {
		t.Errorf("first page %+v %v", page, more)
	}
	page, _, _, _ = a.repo.Search("secret", "", next, 1, 100)
	if len(page) != 1 || page[0].Commit.Subject != "Dropped the plan" {
		t.Errorf("second page %+v", page)
	}
	if page, next, more, _ := a.repo.Search("secret", "", 0, 10, 1); len(page) != 0 || next != 1 || !more {
		t.Errorf("scan limit %+v %d %v", page, next, more)
	}
}
