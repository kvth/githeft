package server

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestTextFiles(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	add := func(name, text string) string {
		t.Helper()
		res, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
			NotebookId: nb.Id, Folder: "code", FileName: name, Data: []byte(text), KeepName: true,
		}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg.Path
	}
	rel := add("script.py", "a = 1\nb = 2\nc = 3\nd = 4\n")
	if err := os.WriteFile(filepath.Join(nb.Path, "code", ".editorconfig"), []byte("[*.py]\nindent_style = space\nindent_size = 4\n"), 0o644); err != nil {
		t.Fatal(err)
	}

	got, err := c.GetFile(ctx, connect.NewRequest(&v1.GetFileRequest{NotebookId: nb.Id, Path: rel, Editor: true}))
	if err != nil {
		t.Fatal(err)
	}
	f := got.Msg
	if f.Revision == "" || f.Editor.GetIndentSize() != 4 || f.Editor.IndentWithTabs == nil || f.Editor.GetIndentWithTabs() {
		t.Fatalf("revision %q, editor %v", f.Revision, f.Editor)
	}
	if f.Editor.TrimTrailingWhitespace != nil || f.Editor.AlignTables != nil {
		t.Fatalf("only .editorconfig's settings expected: %v", f.Editor)
	}

	// Saving changes the file and commits it.
	base := string(f.Data)
	saved, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{
		NotebookId: nb.Id, Path: rel, Text: "a = 10\nb = 2\nc = 3\nd = 4\n", BaseRevision: f.Revision, BaseText: base,
	}))
	if err != nil {
		t.Fatal(err)
	}
	if saved.Msg.Text != "a = 10\nb = 2\nc = 3\nd = 4\n" || saved.Msg.Revision == f.Revision || saved.Msg.ConflictCopy != "" {
		t.Fatalf("%+v", saved.Msg)
	}

	// A sync changed another line in between: both edits are kept.
	full := filepath.Join(nb.Path, filepath.FromSlash(rel))
	if err := os.WriteFile(full, []byte("a = 10\nb = 2\nc = 3\nd = 40\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	merged, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{
		NotebookId: nb.Id, Path: rel, Text: "a = 10\nb = 20\nc = 3\nd = 4\n",
		BaseRevision: saved.Msg.Revision, BaseText: saved.Msg.Text,
	}))
	if err != nil {
		t.Fatal(err)
	}
	if merged.Msg.Text != "a = 10\nb = 20\nc = 3\nd = 40\n" || merged.Msg.ConflictCopy != "" {
		t.Fatalf("%+v", merged.Msg)
	}
	if data, _ := os.ReadFile(full); string(data) != merged.Msg.Text {
		t.Fatalf("file %q", data)
	}

	// The same line changed on both sides: ours stays, theirs is a copy.
	if err := os.WriteFile(full, []byte("a = 1\nb = 20\nc = 3\nd = 40\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	conflict, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{
		NotebookId: nb.Id, Path: rel, Text: "a = 100\nb = 20\nc = 3\nd = 40\n",
		BaseRevision: merged.Msg.Revision, BaseText: merged.Msg.Text,
	}))
	if err != nil {
		t.Fatal(err)
	}
	cp := conflict.Msg.ConflictCopy
	if conflict.Msg.Text != "a = 100\nb = 20\nc = 3\nd = 40\n" || !strings.HasPrefix(cp, "code/script.conflict-") || !strings.HasSuffix(cp, ".py") {
		t.Fatalf("%+v", conflict.Msg)
	}
	if data, _ := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(cp))); string(data) != "a = 1\nb = 20\nc = 3\nd = 40\n" {
		t.Fatalf("conflict copy %q", data)
	}

	// Notes and missing files are not for SaveFile.
	note := save(t, c, nb.Id, "", "# Note\n")
	for _, p := range []string{note, "code/missing.py", "code", "../outside.txt"} {
		if _, err := c.SaveFile(ctx, connect.NewRequest(&v1.SaveFileRequest{NotebookId: nb.Id, Path: p, Text: "x"})); err == nil {
			t.Errorf("saving %s worked", p)
		}
	}

	// Links to files that are no notes resolve to them.
	pdf := add("paper one.pdf", "%PDF-1.4")
	from := save(t, c, nb.Id, "code", "# Links\n")
	for target, want := range map[string]string{
		"./paper%20one.pdf":     pdf,
		"paper one.pdf":         pdf,
		"/code/paper%20one.pdf": pdf,
		"../code/script.py#L2":  rel,
		"missing.pdf":           "",
		"https://example.com/a": "",
		"../../etc/passwd":      "",
	} {
		res, err := c.ResolveLink(ctx, connect.NewRequest(&v1.ResolveLinkRequest{NotebookId: nb.Id, FromPath: from, Target: target}))
		if err != nil {
			t.Fatal(err)
		}
		if res.Msg.File != want || res.Msg.Path != "" {
			t.Errorf("%s: file %q path %q, want file %q", target, res.Msg.File, res.Msg.Path, want)
		}
	}
	// A link to a note still resolves to the note.
	res, err := c.ResolveLink(ctx, connect.NewRequest(&v1.ResolveLinkRequest{NotebookId: nb.Id, FromPath: from, Target: "../" + note}))
	if err != nil {
		t.Fatal(err)
	}
	if res.Msg.Path != note || res.Msg.File != "" {
		t.Errorf("note link: %+v", res.Msg)
	}

	// An SVG dropped into a note is linked as an image.
	att, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
		NotebookId: nb.Id, NotePath: from, FileName: "drawing.svg", Data: []byte("<svg xmlns='http://www.w3.org/2000/svg'/>"),
	}))
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(att.Msg.Markdown, "![Image](") {
		t.Errorf("svg: %s", att.Msg.Markdown)
	}

	// A recording is embedded too, for the preview to play it.
	voice, err := c.AddAttachment(ctx, connect.NewRequest(&v1.AddAttachmentRequest{
		NotebookId: nb.Id, NotePath: from, FileName: "voice.m4a", Data: []byte("not really audio"),
	}))
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(voice.Msg.Markdown, "![Audio](./voice-") || !strings.HasSuffix(voice.Msg.Markdown, ".m4a)") {
		t.Errorf("voice note: %s", voice.Msg.Markdown)
	}
}
