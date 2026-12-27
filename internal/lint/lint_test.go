package lint

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
	"unicode/utf16"
)

func all(t *testing.T) *Config {
	t.Helper()
	c, err := Parse([]byte("default: true\n"))
	if err != nil {
		t.Fatal(err)
	}
	return c
}

func only(t *testing.T, yaml string) *Config {
	t.Helper()
	c, err := Parse([]byte("default: false\n" + yaml))
	if err != nil {
		t.Fatal(err)
	}
	return c
}

// rulesOf lists "RULE:line" of the problems found.
func rulesOf(ps []Problem) []string {
	var out []string
	for _, p := range ps {
		out = append(out, p.Rule+":"+itoa(p.Line+1))
	}
	return out
}

func itoa(n int) string {
	if n < 10 {
		return string(rune('0' + n))
	}
	return itoa(n/10) + string(rune('0'+n%10))
}

// fixed applies every fix (back to front) to src.
func fixed(src string, ps []Problem) string {
	u := utf16.Encode([]rune(src))
	for i := len(ps) - 1; i >= 0; i-- {
		f := ps[i].Fix
		if f == nil {
			continue
		}
		repl := utf16.Encode([]rune(f.Text))
		u = append(u[:f.Start:f.Start], append(repl, u[f.End:]...)...)
	}
	return string(utf16.Decode(u))
}

func TestRules(t *testing.T) {
	cases := []struct {
		name, rule, src string
		want            []string
		fixed           string
	}{
		{"heading skips", "MD001", "# A\n\n### B\n\n## C\n\n#### D\n", []string{"MD001:3", "MD001:7"}, "# A\n\n## B\n\n## C\n\n### D\n"},
		{"heading steps", "MD001", "# A\n## B\n### C\n# D\n### E\n", []string{"MD001:5"}, ""},
		{"bullets mixed", "MD004", "- a\n* b\n  + c\n- d\n", []string{"MD004:2", "MD004:3"}, "- a\n- b\n  - c\n- d\n"},
		{"bullets alike", "MD004", "* a\n* b\n\n1. c\n", nil, ""},
		{"list indent", "MD005", "- a\n   - b\n  - c\n- d\n", []string{"MD005:3"}, "- a\n   - b\n   - c\n- d\n"},
		{"list indent ordered right aligned", "MD005", " 9. a\n10. b\n", nil, ""},
		{"list indent separate lists", "MD005", "- a\n\ntext\n\n  - b\n", nil, ""},
		{"trailing spaces", "MD009", "a \nb  \nc   \n", []string{"MD009:1", "MD009:3"}, "a\nb  \nc\n"},
		{"tabs", "MD010", "a\tb\n```\n\tcode\n```\n", []string{"MD010:1", "MD010:3"}, "a b\n```\n code\n```\n"},
		{"reversed link", "MD011", "see (here)[https://x.org] now\n", []string{"MD011:1"}, "see [here](https://x.org) now\n"},
		{"not reversed: footnote, code", "MD011", "(a)[^1] and `(b)[c]`\n", nil, ""},
		{"blank lines", "MD012", "a\n\n\n\nb\n", []string{"MD012:3", "MD012:4"}, "a\n\nb\n"},
		{"blank lines in code", "MD012", "```\na\n\n\nb\n```\n", nil, ""},
		{"long line", "MD013", strings.Repeat("word ", 20) + "\n" + strings.Repeat("x", 100) + "\n", []string{"MD013:1"}, ""},
		{"missing space", "MD018", "#Heading here\n#tag #other\n#!shebang\n", []string{"MD018:1"}, "# Heading here\n#tag #other\n#!shebang\n"},
		{"many spaces", "MD019", "##   Heading\n", []string{"MD019:1"}, "## Heading\n"},
		{"blanks around headings", "MD022", "# A\ntext\n## B\n\ntext\n", []string{"MD022:1", "MD022:3"}, "# A\n\ntext\n\n## B\n\ntext\n"},
		{"blanks around headings at the edges", "MD022", "---\ntitle: x\n---\n# A\n", nil, ""},
		{"indented heading", "MD023", "  # A\n", []string{"MD023:1"}, "# A\n"},
		{"duplicate heading", "MD024", "# A\n## B\n## B\n", []string{"MD024:3"}, ""},
		{"top-level twice", "MD025", "# A\n\n# B\n", []string{"MD025:3"}, ""},
		{"top-level after text", "MD025", "text\n\n# A\n\n# B\n", nil, ""},
		{"front matter title", "MD025", "---\ntitle: T\n---\n# A\n", []string{"MD025:4"}, ""},
		{"punctuation", "MD026", "# A heading.\n# Ok &amp;\n", []string{"MD026:1"}, "# A heading\n# Ok &amp;\n"},
		{"quote spaces", "MD027", ">  quoted\n> fine\n", []string{"MD027:1"}, "> quoted\n> fine\n"},
		{"fence blanks", "MD031", "text\n```\ncode\n```\nmore\n", []string{"MD031:2", "MD031:4"}, "text\n\n```\ncode\n```\n\nmore\n"},
		{"bare url", "MD034", "see https://x.org/a.\n<https://y.org> [z](https://z.org) `https://c.org`\nme@x.org\n", []string{"MD034:1", "MD034:3"}, "see <https://x.org/a>.\n<https://y.org> [z](https://z.org) `https://c.org`\n<me@x.org>\n"},
		{"space in emphasis", "MD037", "** bold** and __a __ and **fine**\n", []string{"MD037:1", "MD037:1"}, "**bold** and __a__ and **fine**\n"},
		{"space in link", "MD039", "[ text ](x) ![ alt ](y) - [ ] task\n", []string{"MD039:1"}, "[text](x) ![ alt ](y) - [ ] task\n"},
		{"fence language", "MD040", "```\na\n```\n\n```go\nb\n```\n", []string{"MD040:1"}, ""},
		{"first line heading", "MD041", "text\n# A\n", []string{"MD041:1"}, ""},
		{"first line heading after comment", "MD041", "<!-- c -->\n# A\n", nil, ""},
		{"empty link", "MD042", "[a]() [b](#) [c](x)\n", []string{"MD042:1", "MD042:1"}, ""},
		{"alt text", "MD045", "![](a.png) ![x](b.png) <img src=c.png>\n", []string{"MD045:1", "MD045:1"}, ""},
		{"trailing newline", "MD047", "a", []string{"MD047:1"}, "a\n"},
		{"undefined reference", "MD052", "[a][b] [c][] [d][e] [x][x]\n\n[e]: https://e.org\n", []string{"MD052:1", "MD052:1"}, ""},
		{"unused definition", "MD053", "[a][b]\n\n[b]: x\n[c]: y\n[b]: z\n[//]: # (comment)\n", []string{"MD053:4", "MD053:5"}, "[a][b]\n\n[b]: x\n[//]: # (comment)\n"},
		{"table columns", "MD056", "| a | b |\n|---|---|\n| 1 |\n| 1 | 2 | 3 |\n| `a|b` | c |\n| `a\\|b` | c |\n", []string{"MD056:3", "MD056:4", "MD056:5"}, ""},
		{"table with prices", "MD056", "| a | b |\n|---|---|\n| ~$5.70 each | ~$11.40 |\n", nil, ""},
		{"not reversed: code-like", "MD011", "f(self.uri)['items']\n", nil, ""},
		{"undefined reference in pre", "MD052", "<pre>[one][two]</pre>\n", nil, ""},
		{"table blanks", "MD058", "text\n| a |\n|---|\nafter\n", []string{"MD058:2", "MD058:3"}, ""},
		{"table blanks", "MD058", "text\n| a |\n|---|\n| 1 |\n\n", []string{"MD058:2"}, "text\n\n| a |\n|---|\n| 1 |\n\n"},
	}
	for _, tc := range cases {
		t.Run(tc.rule+" "+tc.name, func(t *testing.T) {
			ps := Check(tc.src, only(t, tc.rule+": true\n"))
			got := rulesOf(ps)
			if strings.Join(got, " ") != strings.Join(tc.want, " ") {
				t.Fatalf("got %v, want %v", got, tc.want)
			}
			if tc.fixed != "" {
				if f := fixed(tc.src, ps); f != tc.fixed {
					t.Errorf("fixed:\n%q\nwant\n%q", f, tc.fixed)
				}
			}
		})
	}
}

func TestNotCheckedInCodeAndFrontMatter(t *testing.T) {
	src := "---\ntitle: x\ntags: [a]\n---\n# A\n\n```md\n### skipped\n[ x ](y)\n```\n\n$$\n** a **\n$$\n"
	if ps := Check(src, only(t, "MD001: true\nMD037: true\nMD039: true\n")); len(ps) > 0 {
		t.Errorf("found %v", rulesOf(ps))
	}
}

func TestDefaults(t *testing.T) {
	c, err := Parse([]byte(Defaults))
	if err != nil {
		t.Fatal(err)
	}
	// Style is left alone, mistakes are found; siblings only.
	src := "# Day 1\n\n## Notes\n\n# Day 2\n\n## Notes\n\n#### deep\nline with trailing space \n"
	got := strings.Join(rulesOf(Check(src, c)), " ")
	if got != "MD001:9" {
		t.Errorf("got %s", got)
	}
}

func TestUTF16(t *testing.T) {
	ps := Check("# 😀 a\n### b\n", only(t, "MD001: true\n"))
	if len(ps) != 1 || ps[0].Start != 0 || ps[0].End != 3 || ps[0].Fix.Start != 7 || ps[0].Fix.End != 10 {
		t.Fatalf("%+v %+v", ps, ps[0].Fix)
	}
}

func TestDirectives(t *testing.T) {
	src := strings.Join([]string{
		"# A",
		"### skipped 1", // 2: found
		"<!-- markdownlint-disable-next-line MD001 -->",   // 3
		"##### off by next-line",                          // 4
		"<!-- markdownlint-disable heading-increment -->", // 5
		"####### not a heading",                           // 6
		"# B",                                             // 7
		"### off by disable",                              // 8
		"<!-- markdownlint-enable -->",                    // 9
		"# C",                                             // 10
		"### found again",                                 // 11
		"# D",                                             // 12
		"### off by line <!-- markdownlint-disable-line -->", // 13
		"",
	}, "\n")
	got := strings.Join(rulesOf(Check(src, only(t, "MD001: true\n"))), " ")
	if got != "MD001:2 MD001:11" {
		t.Errorf("got %s", got)
	}
	got = strings.Join(rulesOf(Check("# A\n### B\n<!-- markdownlint-disable-file MD001 -->\n", only(t, "MD001: true\n"))), " ")
	if got != "" {
		t.Errorf("disable-file: got %s", got)
	}
}

func TestConfigKeys(t *testing.T) {
	// Tags, aliases and the order of keys.
	c := only(t, "headings: true\nMD024: false\nno-missing-space-atx: false\n")
	s := c.resolve()
	if !s["MD001"].on || !s["MD025"].on || s["MD024"].on || s["MD018"].on || s["MD004"].on {
		t.Errorf("%v", s)
	}
	// JSON with comments; default on.
	c, err := Parse([]byte("{\n  // all but line length\n  \"MD013\": false, /* and */ \"MD004\": { \"style\": \"dash\" },\n}\n"))
	if err != nil {
		t.Fatal(err)
	}
	s = c.resolve()
	if s["MD013"].on || !s["MD004"].on || !s["MD001"].on || s["MD004"].params["style"].Value != "dash" {
		t.Errorf("%v", s)
	}
	got := strings.Join(rulesOf(Check("# A\n\n* a\n", c)), " ")
	if got != "MD004:3" {
		t.Errorf("style dash: %s", got)
	}
}

func TestFind(t *testing.T) {
	root := t.TempDir()
	write := func(rel, s string) {
		p := filepath.Join(root, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(p, []byte(s), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	c, from, err := Find(root, "a/note.md")
	if err != nil || from != "" || c.resolve()["MD013"].on || !c.resolve()["MD001"].on {
		t.Fatalf("defaults: %v %q", err, from)
	}
	write(".markdownlint.yaml", "MD013: false\n")
	write("base.yaml", "MD001: false\nMD040: false\n")
	write("a/.markdownlint.json", `{"extends": "../base.yaml", "MD040": true}`)
	c, from, err = Find(root, "a/b/note.md")
	if err != nil || from != "a/.markdownlint.json" {
		t.Fatalf("%v %q", err, from)
	}
	s := c.resolve()
	// The closest file wins as a whole: MD013 is on again here.
	if s["MD001"].on || !s["MD040"].on || !s["MD013"].on {
		t.Errorf("%v", s)
	}
	write("c/.markdownlint-cli2.yaml", "config:\n  default: false\n  MD047: true\nignores: []\n")
	c, _, _ = Find(root, "c/n.md")
	if s := c.resolve(); !s["MD047"].on || s["MD001"].on {
		t.Errorf("cli2: %v", s)
	}
}
