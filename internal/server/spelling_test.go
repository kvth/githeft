package server

import (
	"context"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestSpelling(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	if !nb.SquashCommits {
		t.Error("a new notebook does not squash its commits")
	}
	write := func(rel, text string) {
		t.Helper()
		full := filepath.Join(nb.Path, filepath.FromSlash(rel))
		os.MkdirAll(filepath.Dir(full), 0o755)
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	check := func(path, text string, langs ...string) *v1.CheckSpellingResponse {
		t.Helper()
		res, err := c.CheckSpelling(ctx, connect.NewRequest(&v1.CheckSpellingRequest{NotebookId: nb.Id, Path: path, Text: text, Languages: langs}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	words := func(r *v1.CheckSpellingResponse) string {
		var out []string
		for _, w := range r.Words {
			out = append(out, w.Word)
		}
		return strings.Join(out, " ")
	}

	text := "# Plans\n\nThe teh `codde` well-known Githeft colour.\n"
	r := check("note.md", text)
	if got := words(r); got != "teh Githeft colour" {
		t.Errorf("misspelled %q", got)
	}
	if w := r.Words[0]; text[w.Start:w.End] != "teh" {
		t.Errorf("offsets %d..%d", w.Start, w.End)
	}
	if !slices.Equal(r.Languages, []string{"en"}) {
		t.Errorf("languages %v", r.Languages)
	}

	// The note's own language, which has no dictionary here.
	r = check("note.md", "---\nlang: de-DE\n---\nDas Haus.\n", "en-US")
	if !slices.Equal(r.Missing, []string{"de"}) || len(r.Languages) != 0 || len(r.Words) != 0 {
		t.Errorf("German note: %+v", r)
	}
	// Japanese is not checked: no warning, whether the device or the note names it.
	if r = check("note.md", "Das Haus.\n", "de-DE", "ja-DE"); !slices.Equal(r.Missing, []string{"de"}) {
		t.Errorf("device's Japanese: %+v", r)
	}
	r = check("note.md", "---\nlang: ja\n---\nteh 日本語\n", "en-US")
	if len(r.Missing) != 0 || len(r.Languages) != 0 || len(r.Words) != 0 {
		t.Errorf("Japanese note: %+v", r)
	}
	// Front matter in the file, when the editor has the text without it.
	write("de.md", "---\nlang: xx\n---\nWort\n")
	if r = check("de.md", "Wort teh\n"); !slices.Equal(r.Missing, []string{"xx"}) {
		t.Errorf("file's lang: %+v", r)
	}

	// Folders can switch it off and name their languages.
	write("code/.githeft.yaml", "spelling:\n  check: false\n")
	if r = check("code/x.md", "teh"); !r.Off || len(r.Words) != 0 {
		t.Errorf("off: %+v", r)
	}
	write("fr/.githeft.yaml", "spelling:\n  languages: [fr, en]\n")
	if r = check("fr/x.md", "teh"); !slices.Equal(r.Missing, []string{"fr"}) || words(r) != "teh" {
		t.Errorf("languages: %+v", r)
	}

	// The notebook's own words.
	added, err := c.AddWord(ctx, connect.NewRequest(&v1.AddWordRequest{NotebookId: nb.Id, Word: "Githeft"}))
	if err != nil || !slices.Equal(added.Msg.Words, []string{"Githeft"}) {
		t.Fatalf("add: %v %v", added, err)
	}
	if got := words(check("note.md", text)); got != "teh colour" {
		t.Errorf("after adding: %q", got)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, ".githeft-words")); string(data) != "Githeft\n" {
		t.Errorf("words file %q", data)
	}
	if _, err := c.AddWord(ctx, connect.NewRequest(&v1.AddWordRequest{NotebookId: nb.Id, Word: "two words"})); err == nil {
		t.Error("added two words")
	}
	if _, err := c.AddWord(ctx, connect.NewRequest(&v1.AddWordRequest{NotebookId: nb.Id, Word: "Githeft", Remove: true})); err != nil {
		t.Fatal(err)
	}
	if got := words(check("note.md", text)); got != "teh Githeft colour" {
		t.Errorf("after removing: %q", got)
	}

	sug, err := c.SuggestSpelling(ctx, connect.NewRequest(&v1.SuggestSpellingRequest{NotebookId: nb.Id, Path: "note.md", Word: "teh"}))
	if err != nil || len(sug.Msg.Suggestions) == 0 || sug.Msg.Suggestions[0] != "the" {
		t.Errorf("suggestions %v %v", sug, err)
	}

	list, err := c.ListDictionaries(ctx, connect.NewRequest(&v1.ListDictionariesRequest{}))
	if err != nil || len(list.Msg.Dictionaries) < 50 || list.Msg.Dictionaries[0].Code != "en" || !list.Msg.Dictionaries[0].Bundled {
		t.Errorf("dictionaries %v", err)
	}
	if _, err := c.RemoveDictionary(ctx, connect.NewRequest(&v1.RemoveDictionaryRequest{Code: "nope"})); err == nil {
		t.Error("removed an unknown dictionary")
	}

	// Squashing can be switched off.
	nb.SquashCommits = false
	updated, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: nb}))
	if err != nil || updated.Msg.SquashCommits {
		t.Errorf("squash off: %v %v", updated, err)
	}
}
