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

func TestBrokenLinks(t *testing.T) {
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
	write("a.md", "# A\n\n## Plans {#plans}\n\n## Two words\n\nA block ^blk\n\n"+
		"[ok](b.md) [[b]] [[B title]] [[b#Part one]] [x](b.md#part-one) [[#Two words]] [y](#plans) [[a#^blk]]\n"+
		"[gone](nowhere.md) [[Nobody]] [[b#No such]] [z](#missing) ![pic](img/none.png) ![[pic.png]] [[a#^nope]]\n"+
		"[web](https://example.com/x) [mail](mailto:me@example.com) [dir](sub/) `[code](nowhere.md)` [é](é.md)\n"+
		"```\n[[fenced]]\n```\n")
	write("b.md", "# B title\n\n## Part one\n")
	write("img/pic.png", "png")
	write("sub/x.md", "[up](../a.md#two-words) [bad](../a.md#three)\n")

	got := func(req *v1.GetBrokenLinksRequest) []string {
		t.Helper()
		req.NotebookId = nb.Id
		res, err := c.GetBrokenLinks(ctx, connect.NewRequest(req))
		if err != nil {
			t.Fatal(err)
		}
		var out []string
		for _, l := range res.Msg.Links {
			if got := []rune(strings.ReplaceAll(l.LineText, "é", "e"))[l.Start:l.End]; string(got) != strings.ReplaceAll(l.Target, "é", "e") {
				t.Errorf("%s: %d..%d is %q, not %q", l.Path, l.Start, l.End, string(got), l.Target)
			}
			out = append(out, l.Path+":"+l.Target)
		}
		return out
	}
	want := "a.md:nowhere.md|a.md:Nobody|a.md:b#No such|a.md:#missing|a.md:img/none.png|a.md:a#^nope|a.md:é.md|sub/x.md:../a.md#three"
	if all := strings.Join(got(&v1.GetBrokenLinksRequest{}), "|"); all != want {
		t.Errorf("broken\n%s\nwant\n%s", all, want)
	}
	// One note, as it is being edited.
	text := "[[b]] [[c]]\n"
	if one := strings.Join(got(&v1.GetBrokenLinksRequest{Path: "sub/x.md", Text: &text}), "|"); one != "sub/x.md:c" {
		t.Errorf("edited text: %s", one)
	}

	targets, err := c.ListLinkTargets(ctx, connect.NewRequest(&v1.ListLinkTargetsRequest{NotebookId: nb.Id}))
	if err != nil {
		t.Fatal(err)
	}
	var paths []string
	for _, tg := range targets.Msg.Targets {
		paths = append(paths, tg.Path)
		if tg.Path == "b.md" && (tg.Title != "B title" || !tg.Note) {
			t.Errorf("b.md: %+v", tg)
		}
	}
	if p := strings.Join(paths, " "); !strings.Contains(p, "a.md b.md img/pic.png sub/x.md") {
		t.Errorf("targets %s", p)
	}
}
