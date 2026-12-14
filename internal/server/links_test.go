package server

import (
	"context"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestLinksFollowMovedNotes(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	write := func(rel, text string) {
		t.Helper()
		full := filepath.Join(nb.Path, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	read := func(rel string) string {
		t.Helper()
		data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
		if err != nil {
			t.Fatal(err)
		}
		return string(data)
	}
	has := func(rel string, want ...string) {
		t.Helper()
		text := read(rel)
		for _, w := range want {
			if !strings.Contains(text, w) {
				t.Errorf("%s has no %q:\n%s", rel, w, text)
			}
		}
	}
	lastCommit := func() string {
		t.Helper()
		repo, err := git.PlainOpen(nb.Path)
		if err != nil {
			t.Fatal(err)
		}
		head, err := repo.Head()
		if err != nil {
			t.Fatal(err)
		}
		commit, err := repo.CommitObject(head.Hash())
		if err != nil {
			t.Fatal(err)
		}
		return commit.Message
	}

	write("a.md", "# First\n\n[to b](b.md) [[b]] [[B title]] ![img](img/pic.png) [sub](sub/c.md)\n"+
		"[web](https://example.com/b.md) `[code](b.md)`\n\n```\n[fenced](b.md)\n```\n")
	write("b.md", "# B title\n\n[back](a.md) [[a]] [c](sub/c.md#part)\n")
	write("sub/c.md", "# C\n\n[up](../b.md) [[sub/c]] [[c]] ![[pic.png]]\n")
	write("e.md", "# E\n\n[[c]] [missing](nowhere.md)\n")
	write("img/pic.png", "png")

	// A note into a folder: links to it, and its own links by path.
	moved, err := c.MoveNotes(ctx, connect.NewRequest(&v1.MoveNotesRequest{NotebookId: nb.Id, Paths: []string{"b.md"}, Folder: "sub"}))
	if err != nil {
		t.Fatal(err)
	}
	if want := []string{"a.md", "sub/b.md", "sub/c.md"}; !slices.Equal(moved.Msg.Relinked, want) {
		t.Errorf("relinked %v, want %v", moved.Msg.Relinked, want)
	}
	has("a.md", "[to b](sub/b.md)", "[[b]]", "[[B title]]", "`[code](b.md)`", "[fenced](b.md)", "(https://example.com/b.md)")
	has("sub/b.md", "[back](../a.md)", "[[a]]", "[c](c.md#part)")
	has("sub/c.md", "[up](b.md)")
	if msg := lastCommit(); !strings.Contains(msg, "Updated links in a.md, sub/b.md, sub/c.md") {
		t.Errorf("commit message %q", msg)
	}

	// A folder, to a name with a space.
	renamed, err := c.RenameFolder(ctx, connect.NewRequest(&v1.RenameFolderRequest{NotebookId: nb.Id, Path: "sub", NewPath: "deep/sub 2"}))
	if err != nil {
		t.Fatal(err)
	}
	if want := []string{"a.md", "deep/sub 2/b.md", "deep/sub 2/c.md"}; !slices.Equal(renamed.Msg.Relinked, want) {
		t.Errorf("relinked %v, want %v", renamed.Msg.Relinked, want)
	}
	has("a.md", "[to b](deep/sub%202/b.md)", "[sub](deep/sub%202/c.md)")
	has("deep/sub 2/c.md", "[up](b.md)", "[[deep/sub 2/c]]", "[[c]]", "![[pic.png]]")
	has("deep/sub 2/b.md", "[back](../../a.md)", "[c](c.md#part)")
	has("e.md", "[[c]]", "[missing](nowhere.md)")

	// A rename: the old name no longer finds the note.
	note, err := c.RenameNote(ctx, connect.NewRequest(&v1.RenameNoteRequest{NotebookId: nb.Id, Path: "a.md", NewPath: "start"}))
	if err != nil {
		t.Fatal(err)
	}
	if note.Msg.Note.Summary.Path != "start.md" || !slices.Equal(note.Msg.Relinked, []string{"deep/sub 2/b.md"}) {
		t.Errorf("renamed to %s, relinked %v", note.Msg.Note.Summary.Path, note.Msg.Relinked)
	}
	has("deep/sub 2/b.md", "[back](../../start.md)", "[[start]]")

	// Files move too.
	if _, err := c.MoveNotes(ctx, connect.NewRequest(&v1.MoveNotesRequest{NotebookId: nb.Id, Paths: []string{"img/pic.png"}, Folder: ""})); err != nil {
		t.Fatal(err)
	}
	has("start.md", "![img](pic.png)")
	has("deep/sub 2/c.md", "![[pic.png]]")
}

func TestHiddenFilesAndFolderNotes(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	for rel, text := range map[string]string{
		".github/README.md": "# Hidden readme\n",
		".gitignore":        "build/\n",
		".trash/old.md":     "# Old\n",
		"notes/Index.md":    "# Index\n",
		"notes/README.md":   "# Read me\n",
		"notes/.draft.md":   "# Draft\n",
		"journal/index.md":  "# Journal\n",
		"plain/a.md":        "# A\n",
	} {
		full := filepath.Join(nb.Path, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	listing := func(folder string, hidden bool) (folders, notes, files []string, folderNote string) {
		t.Helper()
		res, err := c.ListNotes(ctx, connect.NewRequest(&v1.ListNotesRequest{
			NotebookId: nb.Id, Folder: folder, Hidden: hidden, Archived: v1.ArchiveFilter_ARCHIVE_FILTER_INCLUDE,
		}))
		if err != nil {
			t.Fatal(err)
		}
		for _, f := range res.Msg.Folders {
			folders = append(folders, f.Path)
		}
		for _, n := range res.Msg.Notes {
			notes = append(notes, n.Path)
		}
		for _, f := range res.Msg.Files {
			files = append(files, f.Path)
		}
		slices.Sort(notes)
		return folders, notes, files, res.Msg.FolderNote
	}

	folders, _, files, _ := listing("", false)
	if !slices.Equal(folders, []string{"journal", "notes", "plain"}) || slices.Contains(files, ".gitignore") {
		t.Errorf("without hidden: folders %v, files %v", folders, files)
	}
	folders, _, files, _ = listing("", true)
	if !slices.Equal(folders, []string{".github", "journal", "notes", "plain"}) || !slices.Contains(files, ".gitignore") {
		t.Errorf("with hidden: folders %v, files %v", folders, files)
	}
	if _, notes, _, readme := listing(".github", true); !slices.Equal(notes, []string{".github/README.md"}) || readme != ".github/README.md" {
		t.Errorf(".github: notes %v, folder note %q", notes, readme)
	}
	_, notes, _, readme := listing("notes", false)
	if !slices.Equal(notes, []string{"notes/Index.md", "notes/README.md"}) || readme != "notes/README.md" {
		t.Errorf("notes: %v, folder note %q", notes, readme)
	}
	if _, notes, _, _ := listing("notes", true); !slices.Contains(notes, "notes/.draft.md") {
		t.Errorf("hidden note not listed: %v", notes)
	}
	if _, _, _, readme := listing("journal", false); readme != "journal/index.md" {
		t.Errorf("journal folder note %q", readme)
	}
	if _, _, _, readme := listing("plain", false); readme != "" {
		t.Errorf("plain folder note %q", readme)
	}
}
