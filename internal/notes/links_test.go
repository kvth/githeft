package notes

import (
	"strings"
	"testing"
)

func TestReplaceLinks(t *testing.T) {
	text := strings.Join([]string{
		"See [b](b.md#part \"title\"), ![pic](img/a.png) and <b.md>. [[b]] after a href",
		"[[b]] [[b#Heading|alias]] ![[b]] | [[b\\|in a table]] |",
		"`[code](b.md)` and ``[[b]]``",
		"[ref]: b.md",
		"[angle](<my b.md>) [web](https://example.com/b.md) [nested ![i](b.md)](b.md)",
		"```",
		"[fenced](b.md) [[b]]",
		"```",
		"    [indented](b.md) still counts as text here",
		"",
	}, "\n")
	var seen []Link
	got, changed := ReplaceLinks(text, func(l Link) (string, bool) {
		seen = append(seen, l)
		switch {
		case l.Wiki:
			return "x/" + l.Target, true
		case strings.HasPrefix(l.Target, "b.md"):
			return "new" + l.Target, true
		case l.Target == "my b.md":
			return "my c.md", true
		}
		return "", false
	})
	want := strings.Join([]string{
		"See [b](newb.md#part \"title\"), ![pic](img/a.png) and <b.md>. [[x/b]] after a href",
		"[[x/b]] [[x/b#Heading|alias]] ![[x/b]] | [[x/b\\|in a table]] |",
		"`[code](b.md)` and ``[[b]]``",
		"[ref]: newb.md",
		"[angle](<my c.md>) [web](https://example.com/b.md) [nested ![i](newb.md)](newb.md)",
		"```",
		"[fenced](b.md) [[b]]",
		"```",
		"    [indented](newb.md) still counts as text here",
		"",
	}, "\n")
	if !changed || got != want {
		t.Errorf("got\n%s\nwant\n%s", got, want)
	}
	for _, l := range seen {
		if l.Target == "my b.md" && !l.Angle {
			t.Errorf("<my b.md> not marked as angle: %+v", l)
		}
	}
	if same, changed := ReplaceLinks("no links [here] (at all)\n", func(Link) (string, bool) { return "x", true }); changed || same != "no links [here] (at all)\n" {
		t.Errorf("changed text without links: %q", same)
	}
}
