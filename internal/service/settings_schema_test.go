package service

import (
	"os"
	"regexp"
	"strings"
	"testing"
)

// docs/settings.md describes every setting.
func TestSettingsDocumented(t *testing.T) {
	data, err := os.ReadFile("../../docs/settings.md")
	if err != nil {
		t.Fatal(err)
	}
	for _, s := range settingSpecs {
		if !strings.Contains(string(data), "| `"+s.key+"` |") {
			t.Errorf("docs/settings.md has no row for %s", s.key)
		}
	}
}

// The templates' recommendations are valid settings once their # goes.
func TestSettingsTemplates(t *testing.T) {
	setting := regexp.MustCompile(`(?m)^(\s*)# (\s*[A-Za-z]+:( .*)?)$`)
	for _, root := range []bool{true, false} {
		text := setting.ReplaceAllString(settingsTemplate(root), "$1$2")
		problems, err := checkSettingsText(text, root)
		if err != nil || len(problems) != 0 {
			t.Errorf("template (root %v):\n%s\n%v %v", root, text, problems, err)
		}
		if !strings.Contains(text, "\neditor:\n  formatOnSave: true\n") {
			t.Errorf("not uncommented:\n%s", text)
		}
	}
}

func TestCheckSettingsText(t *testing.T) {
	problems, err := checkSettingsText(`version: 2
newNoteName: sometimes
future: 1
frontMatter:
  createdKey: "has space"
  extra: "not: [yaml"
editor:
  alignTables: maybe
  listMarker: '-'
  indentSize: 40
defaultFolder: inbox
tags:
  colors:
    work: blurple
`, false)
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for _, p := range problems {
		got = append(got, p.Key)
	}
	want := "newNoteName future frontMatter.createdKey frontMatter.extra editor.alignTables editor.indentSize defaultFolder tags tags.colors"
	if strings.Join(got, " ") != want {
		t.Errorf("problems %v", problems)
	}
	if problems[0].Line != 2 || !strings.Contains(problems[0].Message, "title or datetime") {
		t.Errorf("first problem: %v", problems[0])
	}
	if _, err := checkSettingsText("a: [", true); err == nil {
		t.Error("no YAML passed")
	}
	if _, err := checkSettingsText("- a\n- b\n", true); err == nil {
		t.Error("a list passed")
	}
	if p, err := checkSettingsText("# only comments\n", true); err != nil || len(p) != 0 {
		t.Errorf("comments: %v %v", p, err)
	}
}

// Japanese is a language, though it has no dictionary.
func TestCheckSettingsLanguages(t *testing.T) {
	problems, err := checkSettingsText("spelling:\n  languages: [de-AT, ja, xx]\n", false)
	if err != nil || len(problems) != 1 || !strings.Contains(problems[0].Message, `"xx"`) {
		t.Errorf("%v %v", problems, err)
	}
}
