package editorconfig

import (
	"os"
	"path/filepath"
	"testing"
)

func TestProperties(t *testing.T) {
	root := t.TempDir()
	write := func(rel, text string) {
		t.Helper()
		full := filepath.Join(root, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	write(".editorconfig", `root = true
# comment
[*]
indent_style = space
indent_size = 2
insert_final_newline = TRUE

[*.{md,markdown}]
trim_trailing_whitespace = true

[docs/**.md]
indent_size = 4

[/top.md]
max_line_length = 80
`)
	write("journal/.editorconfig", `[*.md]
indent_style = tab
trim_trailing_whitespace = unset
[2026-0{1..9}-*.md]
charset = latin1
`)

	for _, c := range []struct {
		rel  string
		want map[string]string
	}{
		{"note.md", map[string]string{"indent_style": "space", "indent_size": "2", "insert_final_newline": "true", "trim_trailing_whitespace": "true"}},
		{"note.txt", map[string]string{"indent_style": "space", "indent_size": "2", "insert_final_newline": "true"}},
		{"docs/a/b.md", map[string]string{"indent_style": "space", "indent_size": "4", "insert_final_newline": "true", "trim_trailing_whitespace": "true"}},
		{"top.md", map[string]string{"indent_style": "space", "indent_size": "2", "insert_final_newline": "true", "trim_trailing_whitespace": "true", "max_line_length": "80"}},
		{"x/top.md", map[string]string{"indent_style": "space", "indent_size": "2", "insert_final_newline": "true", "trim_trailing_whitespace": "true"}},
		{"journal/today.md", map[string]string{"indent_style": "tab", "indent_size": "2", "insert_final_newline": "true"}},
		{"journal/2026-03-01.md", map[string]string{"indent_style": "tab", "indent_size": "2", "insert_final_newline": "true", "charset": "latin1"}},
		{"journal/2026-11-01.md", map[string]string{"indent_style": "tab", "indent_size": "2", "insert_final_newline": "true"}},
	} {
		got := Properties(root, c.rel)
		if len(got) != len(c.want) {
			t.Errorf("%s: %v", c.rel, got)
			continue
		}
		for k, v := range c.want {
			if got[k].Value != v {
				t.Errorf("%s: %s = %q, want %q", c.rel, k, got[k].Value, v)
			}
		}
	}
	if got := Properties(root, "journal/today.md")["indent_style"].From; got != "journal/.editorconfig" {
		t.Errorf("from %q", got)
	}
}

// Without root = true, files above the notebook are not read: the search
// stops at its root.
func TestStopsAtNotebookRoot(t *testing.T) {
	outer := t.TempDir()
	os.WriteFile(filepath.Join(outer, ".editorconfig"), []byte("[*]\nindent_size = 8\n"), 0o644)
	root := filepath.Join(outer, "nb")
	os.Mkdir(root, 0o755)
	if got := Properties(root, "a.md"); len(got) != 0 {
		t.Errorf("read outside the notebook: %v", got)
	}
}
