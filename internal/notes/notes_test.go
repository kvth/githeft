package notes

import (
	"strings"
	"testing"
	"time"
)

const sample = `---
created: 2024-07-04T16:17:20
modified: 2024-07-04T16:17:20
tags: [Async]
custom:
  - keep
  - me
---

# Sans IO

Some text with #inline tag and a [link](http://x/#frag).
`

func TestRoundTrip(t *testing.T) {
	for _, raw := range []string{sample, "no front matter\n", "---\nnot closed\n", "---\r\na: 1\r\n---\r\nbody", ""} {
		if got := Parse(raw).String(); got != raw {
			t.Errorf("round trip changed\n%q\n%q", raw, got)
		}
	}
}

func TestTouchKeepsOtherLines(t *testing.T) {
	d := Parse(sample)
	d.Touch(time.Date(2026, 11, 24, 15, 30, 0, 0, time.Local), Options{})
	want := strings.Replace(sample, "modified: 2024-07-04T16:17:20", "modified: 2026-11-24T15:30:00", 1)
	if got := d.String(); got != want {
		t.Errorf("got\n%s\nwant\n%s", got, want)
	}
}

func TestSetTagsBlockList(t *testing.T) {
	d := Parse("---\ntags:\n  - a\n  - b\ncreated: x\n---\nbody")
	if got := d.Tags("tags"); strings.Join(got, ",") != "a,b" {
		t.Fatalf("tags %v", got)
	}
	d.SetTags("tags", []string{"c", "with space"})
	if want := "---\ntags: [c, with space]\ncreated: x\n---\nbody"; d.String() != want {
		t.Errorf("got %q", d.String())
	}
	d.SetTags("tags", nil)
	if want := "---\ncreated: x\n---\nbody"; d.String() != want {
		t.Errorf("got %q", d.String())
	}
}

func TestDescribe(t *testing.T) {
	info := Describe("Sans IO.md", sample, time.Time{}, Options{})
	if info.Title != "Sans IO" {
		t.Errorf("title %q", info.Title)
	}
	// #inline in the text is no tag.
	if strings.Join(info.Tags, ",") != "Async" {
		t.Errorf("tags %v", info.Tags)
	}
	if info.Created.Year() != 2024 || info.Excerpt == "" || strings.Contains(info.Excerpt, "Sans IO") {
		t.Errorf("info %+v", info)
	}
	if got := Describe("dir/20250104T095410.md", "just text", time.Time{}, Options{}).Title; got != "20250104T095410" {
		t.Errorf("fallback title %q", got)
	}
}

func TestNewAndFileName(t *testing.T) {
	now := time.Date(2026, 8, 26, 19, 27, 20, 0, time.Local)
	raw := New("# Hello: World?\n\ntext\n", nil, now, Options{})
	if want := "---\ncreated: 2026-08-26T19:27:20\nmodified: 2026-08-26T19:27:20\n---\n\n# Hello: World?\n\ntext\n"; raw != want {
		t.Errorf("new note\n%q", raw)
	}
	if got := FileName("# Hello: World?\n", true, now, ".md"); got != "hello_world.md" {
		t.Errorf("file name %q", got)
	}
	for body, want := range map[string]string{
		"- [ ] buy milk\n":               "buy_milk.md",
		"> quoted\n":                     "quoted.md",
		"1. first\n":                     "first.md",
		"\n\n## Sub\n":                   "sub.md",
		"intro\n\n# The  Real Title #\n": "the_real_title.md",
		"# Grüße aus Köln\n":             "grüße_aus_köln.md",
	} {
		if got := FileName(body, true, now, ".md"); got != want {
			t.Errorf("file name for %q: %q", body, got)
		}
	}
	if got := FileName("", true, now, ".txt"); got != "20260826T192720.txt" {
		t.Errorf("file name %q", got)
	}
}

func TestNoteOptions(t *testing.T) {
	now := time.Date(2026, 8, 26, 19, 27, 20, 0, time.UTC)
	o := Options{CreatedKey: "date", ModifiedKey: "updated", TagsKey: "keywords", DateLayout: "unix", Extra: "author: me\n"}
	raw := New("# T\n", []string{"a"}, now, o)
	want := "---\ndate: 1787772440\nupdated: 1787772440\nauthor: me\nkeywords: [a]\n---\n\n# T\n"
	if raw != want {
		t.Errorf("new note\n%q\nwant\n%q", raw, want)
	}
	info := Describe("t.md", raw, time.Time{}, o)
	if !info.Created.Equal(now) || strings.Join(info.Tags, ",") != "a" {
		t.Errorf("info %+v", info)
	}
	if got := New("text\n", nil, now, Options{NoFrontMatter: true}); got != "text\n" {
		t.Errorf("without front matter %q", got)
	}
	if got := New("text\n", nil, now, Options{DateLayout: DateNone}); got != "text\n" {
		t.Errorf("without dates %q", got)
	}
	d := Parse("---\ntags: [x]\n---\nbody\n")
	d.Touch(now, Options{DateLayout: DateNone})
	if d.String() != "---\ntags: [x]\n---\nbody\n" {
		t.Errorf("touch without dates %q", d.String())
	}

	titled := "---\ntitle: Front\n---\n\n# Heading\n\nbody\n"
	for from, want := range map[string]string{"": "Heading", TitleFrontMatter: "Front", TitleFileName: "file"} {
		info := Describe("dir/file.md", titled, time.Time{}, Options{TitleFrom: from})
		if info.Title != want {
			t.Errorf("title from %q: %q", from, info.Title)
		}
		if heading := strings.Contains(info.Excerpt, "Heading"); heading != (want != "Heading") {
			t.Errorf("title from %q: excerpt %q", from, info.Excerpt)
		}
	}
}

func TestMergeNote(t *testing.T) {
	base := "---\nmodified: 2026-01-01T10:00:00\n---\n\nline 1\nline 2\nline 3\n"
	ours := "---\nmodified: 2026-01-02T10:00:00\n---\n\nline 1 ours\nline 2\nline 3\n"
	theirs := "---\nmodified: 2026-01-03T10:00:00\n---\n\nline 1\nline 2\nline 3 theirs\n"
	got, ok := Merge(base, ours, theirs, Options{})
	want := "---\nmodified: 2026-01-03T10:00:00\n---\n\nline 1 ours\nline 2\nline 3 theirs\n"
	if !ok || got != want {
		t.Errorf("merge ok=%v\n%s", ok, got)
	}
	if _, ok := Merge(base, strings.Replace(base, "line 2", "A", 1), strings.Replace(base, "line 2", "B", 1), Options{}); ok {
		t.Error("conflicting edits merged")
	}
}

func TestMergeFrontMatter(t *testing.T) {
	base := "---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-01T10:00:00\ntags: [a, b]\n# about\ntitle: Old\n---\n\nbody\n"
	for _, c := range []struct {
		name, ours, theirs, want string
		ok                       bool
	}{
		{
			"tags both sides",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-02T10:00:00\ntags: [a, b, c]\n# about\ntitle: Old\n---\n\nbody\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-03T10:00:00\ntags:\n  - b\n  - d\n# about\ntitle: Old\n---\n\nbody\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-03T10:00:00\ntags: [b, c, d]\n# about\ntitle: Old\n---\n\nbody\n",
			true,
		},
		{
			"different keys, neighbouring lines",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-02T10:00:00\ntags: [a, b]\npinned: true\n# about\ntitle: Old\n---\n\nbody\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-03T10:00:00\ntags: [a, b]\n# about\ntitle: New\ncolor: red\n---\n\nbody\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-03T10:00:00\ntags: [a, b]\npinned: true\n# about\ntitle: New\ncolor: red\n---\n\nbody\n",
			true,
		},
		{
			"removed and unchanged",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-01T10:00:00\n# about\ntitle: Old\n---\n\nbody\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-01T10:00:00\ntags: [a, b]\n# about\ntitle: Old\n---\n\nbody 2\n",
			"---\ncreated: 2026-01-01T10:00:00\nmodified: 2026-01-01T10:00:00\n# about\ntitle: Old\n---\n\nbody 2\n",
			true,
		},
		{
			"same key, different values",
			strings.Replace(base, "title: Old", "title: Mine", 1),
			strings.Replace(base, "title: Old", "title: Yours", 1),
			"",
			false,
		},
	} {
		got, ok := Merge(base, c.ours, c.theirs, Options{})
		if ok != c.ok || (ok && got != c.want) {
			t.Errorf("%s: ok=%v\n%s\nwant\n%s", c.name, ok, got, c.want)
		}
	}
	// A conflicting key leaves the others merged, so a comparison only
	// shows that key.
	o, th := Align(base,
		strings.Replace(strings.Replace(base, "title: Old", "title: Mine", 1), "tags: [a, b]", "tags: [a, b, x]", 1),
		strings.Replace(base, "title: Old", "title: Yours", 1), Options{})
	if want := strings.Replace(base, "title: Old", "title: Yours", 1); th != strings.Replace(want, "tags: [a, b]", "tags: [a, b, x]", 1) {
		t.Errorf("align: theirs\n%s", th)
	}
	if !strings.Contains(o, "title: Mine") {
		t.Errorf("align: ours\n%s", o)
	}
}

func TestDescribeMeta(t *testing.T) {
	raw := "---\ncreated: 2026-11-24T17:05:00\npinned: true\ntype: Journal\n---\n\nSaw [[Garden]] and [[ideas/Pond plans|the pond]], " +
		"[x](Other%20note.md) [web](https://x.org/a.md) ![img](./pic.jpg) [anchor](#top)\n"
	info := Describe("20261124T170500.md", raw, time.Time{}, Options{})
	if !info.Pinned || info.Type != TypeJournal {
		t.Errorf("meta %+v", info)
	}
	if info.Title != "Tue 24 Nov 2026, 17:05" {
		t.Errorf("journal title %q", info.Title)
	}
	if got := strings.Join(info.Links, ","); got != "Garden,ideas/Pond plans,Other%20note.md" {
		t.Errorf("links %q", got)
	}
}

func TestArchivedAndColor(t *testing.T) {
	info := Describe("a.md", "---\narchived: true\ncolor: Red\n---\n# A\n", time.Now(), Options{})
	if !info.Archived || info.Color != "red" {
		t.Fatalf("archived %v, color %q", info.Archived, info.Color)
	}
	if info := Describe("b.md", "# B\n", time.Now(), Options{}); info.Archived || info.Color != "" {
		t.Fatalf("plain note: archived %v, color %q", info.Archived, info.Color)
	}
}

func TestRenameTag(t *testing.T) {
	// The text stays as it is, #work included.
	raw := "---\ntitle: x\ntags: [Work, home, work/ideas, workshop]\n---\n# Note #work\n"
	got, changed := RenameTag(raw, "tags", "work", "job")
	want := "---\ntitle: x\ntags: [job, home, job/ideas, workshop]\n---\n# Note #work\n"
	if !changed || got != want {
		t.Fatalf("rename:\n%s\nwant:\n%s", got, want)
	}

	// Merging into an existing tag keeps it once.
	got, _ = RenameTag("---\ntags: [a, b]\n---\nx\n", "tags", "a", "B")
	if want := "---\ntags: [B]\n---\nx\n"; got != want {
		t.Fatalf("merge:\n%s\nwant:\n%s", got, want)
	}

	got, _ = RenameTag("---\ntags: [a, a/b, b]\n---\nx #a\n", "tags", "a", "")
	if want := "---\ntags: [b]\n---\nx #a\n"; got != want {
		t.Fatalf("delete:\n%s\nwant:\n%s", got, want)
	}

	if _, changed := RenameTag("# Title\n\nno tags, but #a\n", "tags", "a", "b"); changed {
		t.Fatal("changed a note without the tag")
	}
}

func TestFileNameSkipsImages(t *testing.T) {
	now := time.Date(2026, 12, 10, 21, 14, 26, 0, time.UTC)
	if got := FileName("![Image](./orange-1.png)\n", true, now, ".md"); got != "20261210T211426.md" {
		t.Fatalf("image only: %s", got)
	}
	if got := FileName("![Image](./a.png)\n\nOrange square\n", true, now, ".md"); got != "orange_square.md" {
		t.Fatalf("image then text: %s", got)
	}
}

func TestHeadingAttributesLeftOut(t *testing.T) {
	if got := Describe("a.md", "# Intro {#start .big}\n\ntext", time.Time{}, Options{}).Title; got != "Intro" {
		t.Errorf("title %q", got)
	}
	if got := Describe("a.md", "# Sets {a, b}\n", time.Time{}, Options{}).Title; got != "Sets {a, b}" {
		t.Errorf("braces that are no attributes: %q", got)
	}
	if got := FileName("# Intro {-}\n", true, time.Time{}, ".md"); got != "intro.md" {
		t.Errorf("file name %s", got)
	}
}
