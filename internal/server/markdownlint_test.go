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

func TestMarkdownProblems(t *testing.T) {
	ctx := context.Background()
	c, nb := localNotebook(t)
	write := func(rel, text string) {
		t.Helper()
		full := filepath.Join(nb.Path, filepath.FromSlash(rel))
		os.MkdirAll(filepath.Dir(full), 0o755)
		if err := os.WriteFile(full, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	write("a.md", "# A\n\n### Skipped\n\n- one\n* two\n")
	write("code/b.md", "# B\n\n#### Skipped\n")
	write("code/.markdownlint.yaml", "default: false\n")
	write(".hidden/c.md", "# C\n\n### Skipped\n")

	get := func(req *v1.GetMarkdownProblemsRequest) *v1.GetMarkdownProblemsResponse {
		t.Helper()
		req.NotebookId = nb.Id
		res, err := c.GetMarkdownProblems(ctx, connect.NewRequest(req))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	var all []string
	for _, p := range get(&v1.GetMarkdownProblemsRequest{}).Problems {
		all = append(all, p.Path+":"+p.Rule+":"+string([]rune(p.LineText)[p.Start:p.End]))
	}
	// Not in the folder whose file switches them off, nor in hidden ones.
	if got := strings.Join(all, " "); got != "a.md:MD001:### a.md:MD004:*" {
		t.Errorf("all: %s", got)
	}

	// The note being edited, with its fix.
	text := "# A\n\n### B\n"
	res := get(&v1.GetMarkdownProblemsRequest{Path: "a.md", Text: &text})
	if len(res.Problems) != 1 || res.Config != "" {
		t.Fatalf("%v", res)
	}
	f := res.Problems[0].Fix
	if f == nil || text[:f.Start]+f.Text+text[f.End:] != "# A\n\n## B\n" || f.Title != "Make it level 2" {
		t.Errorf("fix %v", f)
	}
	res = get(&v1.GetMarkdownProblemsRequest{Path: "code/new.md", Text: &text})
	if len(res.Problems) != 0 || res.Config != "code/.markdownlint.yaml" {
		t.Errorf("%v", res)
	}

	// A file that cannot be read: the built-in rules, and why.
	write("bad/.markdownlint.json", "{ nope")
	res = get(&v1.GetMarkdownProblemsRequest{Path: "bad/x.md", Text: &text})
	if len(res.Problems) != 1 || res.ConfigError == "" {
		t.Errorf("%v", res)
	}
}
