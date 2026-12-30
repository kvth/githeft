package service

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"

	"connectrpc.com/connect"
	"gopkg.in/yaml.v3"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/notes"
	"github.com/kvth/githeft/internal/spell"
)

type settingKind int

const (
	kindSection settingKind = iota
	kindBool
	kindChoice
	kindInt
	kindText
	kindList
	kindColors
)

// settingSpec describes one setting of a .githeft.yaml, for help while
// editing the file by hand and for checking it. docs/settings.md describes
// the same.
type settingSpec struct {
	key      string
	kind     settingKind
	help     string
	values   []string
	def      string
	example  string
	rootOnly bool
	// check checks a text value.
	check func(string) error
}

var settingSpecs = []settingSpec{
	{key: "version", kind: kindInt, help: "The version of the file's format. The app writes it; leave it as it is.", def: "2", example: "2"},
	{key: "newNoteName", kind: kindChoice, values: []string{"title", "datetime"}, def: "title", example: "datetime",
		help: "How new notes are named: after their title (my_note.md) or by date and time (20261214T093000.md), as for a journal."},
	{key: "titleFrom", kind: kindChoice, values: []string{titleFromHeading, notes.TitleFrontMatter, notes.TitleFileName}, def: titleFromHeading, example: notes.TitleFrontMatter,
		help: "Where a note's title comes from: its first # heading, the title: of its front matter, or its file name. The others are the fallbacks."},
	{key: "frontMatter", kind: kindSection, help: "How new notes get their front matter, the YAML block at their top."},
	{key: "frontMatter.disabled", kind: kindBool, def: "false", example: "true",
		help: "true: new notes get no front matter, unless they have tags or a type."},
	{key: "frontMatter.createdKey", kind: kindText, def: "created", example: "date", check: checkFrontMatterKey,
		help: "The front matter key of the date a note was created."},
	{key: "frontMatter.modifiedKey", kind: kindText, def: "modified", example: "updated", check: checkFrontMatterKey,
		help: "The front matter key of the date a note was last changed; the app updates it on saving."},
	{key: "frontMatter.tagsKey", kind: kindText, def: "tags", example: "keywords", check: checkFrontMatterKey,
		help: "The front matter key of a note's tags."},
	{key: "frontMatter.dateFormat", kind: kindChoice, values: []string{dateFormatDefault, "iso8601zone", "date", "unix", "unixms", "none"}, def: dateFormatDefault, example: "date",
		help: "How the dates are written: 2026-08-26T19:27:20 (iso8601), with the time zone (iso8601zone), 2026-08-26 (date), Unix seconds or milliseconds, or no dates. Notes keep the format they already have."},
	{key: "frontMatter.extra", kind: kindText, example: "|\n    author: me", check: func(s string) error { _, err := cleanExtraFrontMatter(s); return err },
		help: "YAML lines every new note gets in its front matter, like author: me."},
	{key: "editor", kind: kindSection, help: "How the editor writes notes. A note can change these for itself under githeft: in its front matter; .editorconfig files count too, but less."},
	{key: "editor.alignTables", kind: kindBool, def: "true", example: "false",
		help: "Keep the pipes of Markdown tables lined up while typing; a table is lined up anew when the cursor leaves a row that was changed."},
	{key: "editor.formatOnSave", kind: kindBool, def: "false", example: "true",
		help: "On saving, line up every table (with alignTables) and write all bullets with listMarker. Front matter and fenced code stay as they are."},
	{key: "editor.listMarker", kind: kindChoice, values: []string{"-", "*", "+"}, example: "'-'",
		help: "The bullet of new lists and, with formatOnSave, of every list. Quote it: '-'. Without it, new lists get - and others stay."},
	{key: "editor.trimTrailingWhitespace", kind: kindBool, def: "false", example: "true",
		help: "On saving, remove spaces at the ends of lines. Two spaces that break a line in a paragraph stay. Like trim_trailing_whitespace of .editorconfig."},
	{key: "editor.finalNewline", kind: kindBool, example: "true",
		help: "On saving, end the note with a line break (true) or without one (false). Without it, the end stays as it is. Like insert_final_newline of .editorconfig."},
	{key: "editor.indentStyle", kind: kindChoice, values: []string{"space", "tab"}, def: "space", example: "space",
		help: "What Tab inserts outside lists and tables: spaces or a tab. Like indent_style of .editorconfig."},
	{key: "editor.indentSize", kind: kindInt, def: "4", example: "2",
		help: "How many spaces Tab inserts, 1 to 16. Like indent_size of .editorconfig."},
	{key: "spelling", kind: kindSection, help: "Spell checking of the notes. A note can name its own language with lang: in its front matter, as Pandoc does."},
	{key: "spelling.check", kind: kindBool, def: "true", example: "false",
		help: "false: the notes here are not checked, like notes of code."},
	{key: "spelling.languages", kind: kindList, example: "[en, de]", check: checkLanguage,
		help: "The languages the notes are written in, like en, en-GB or de-AT; a word is right when one of them knows it. Without it, the app's languages."},
	{key: "defaultFolder", kind: kindText, example: "inbox", rootOnly: true, check: func(s string) error { _, err := cleanPath(s, true); return err },
		help: "The folder new notes go into when they are not made in a folder."},
	{key: "noteExtensions", kind: kindList, def: "[.md, .markdown, .txt]", example: "[.md, .txt]", rootOnly: true,
		help: "The extensions of the files that are notes; new notes get the first one."},
	{key: "tags", kind: kindSection, rootOnly: true, help: "What belongs to tags rather than notes."},
	{key: "tags.colors", kind: kindColors, rootOnly: true, example: "\n      work: blue",
		help: "The colours of tags, by tag in lower case: red, orange, yellow, green, teal, blue, darkblue, purple, pink, brown or gray."},
}

func checkLanguage(s string) error {
	if spell.Resolve(s) == "" && !spell.IsUnchecked(s) {
		return fmt.Errorf("no language with a dictionary, like en, en-GB or de-AT")
	}
	return nil
}

func checkFrontMatterKey(s string) error {
	if strings.TrimSpace(s) == "" {
		return fmt.Errorf("an empty key")
	}
	_, err := cleanFrontMatterKey(s)
	return err
}

func specOf(key string) *settingSpec {
	for i := range settingSpecs {
		if settingSpecs[i].key == key {
			return &settingSpecs[i]
		}
	}
	return nil
}

// settingsTemplate is what a new settings file starts as: what it is for,
// and recommended settings to take by removing their #.
func settingsTemplate(root bool) string {
	if root {
		return `# Notebook settings, set in Githeft. They apply on every device that syncs
# this notebook; a .githeft.yaml in a folder changes them for the notes in it.
# Remove the # before a setting to use it.
version: 2

# Where titles come from: heading, frontmatter or filename.
# titleFrom: frontmatter

# On saving: line up every table, write all bullets alike, remove spaces at
# line ends and end notes with a line break.
# editor:
#   formatOnSave: true
#   listMarker: '-'
#   trimTrailingWhitespace: true
#   finalNewline: true
`
	}
	return `# Settings for the notes in this folder and its subfolders, set in Githeft.
# What is not set here comes from the folders above. Remove the # before a
# setting to use it.
version: 2

# Name new notes by date and time, as for a journal.
# newNoteName: datetime

# Dates as 2026-08-26, and lines every new note here gets.
# frontMatter:
#   dateFormat: date
#   extra: |
#     project: name

# Line up tables and write bullets alike on saving.
# editor:
#   formatOnSave: true
#   listMarker: '-'
`
}

// checkSettingsText returns what is wrong in a settings file's text; an
// error when it is no YAML mapping, which the app could not read at all.
func checkSettingsText(text string, root bool) ([]*v1.SettingsProblem, error) {
	var doc yaml.Node
	if err := yaml.Unmarshal([]byte(text), &doc); err != nil {
		return nil, invalid("%s", strings.TrimPrefix(err.Error(), "yaml: "))
	}
	if doc.Kind == 0 || len(doc.Content) == 0 {
		return nil, nil
	}
	m := doc.Content[0]
	if m.Kind != yaml.MappingNode {
		return nil, invalid("the file is no list of settings like \"key: value\"")
	}
	var problems []*v1.SettingsProblem
	checkSettingsMapping(m, "", root, &problems)
	return problems, nil
}

func checkSettingsMapping(m *yaml.Node, prefix string, root bool, out *[]*v1.SettingsProblem) {
	for i := 0; i+1 < len(m.Content); i += 2 {
		k, v := m.Content[i], m.Content[i+1]
		key := k.Value
		if prefix != "" {
			key = prefix + "." + key
		}
		add := func(format string, args ...any) {
			*out = append(*out, &v1.SettingsProblem{Line: int32(k.Line), Key: key, Message: fmt.Sprintf(format, args...)})
		}
		spec := specOf(key)
		if spec == nil {
			add("%s is no setting this version knows; it stays in the file but does nothing", key)
			continue
		}
		if spec.rootOnly && !root {
			add("%s only counts in the .githeft.yaml of the notebook's root", key)
		}
		scalar := v.Kind == yaml.ScalarNode
		switch spec.kind {
		case kindSection, kindColors:
			if v.Kind != yaml.MappingNode {
				if !(scalar && v.Tag == "!!null") {
					add("%s holds settings below it, indented", key)
				}
				continue
			}
			if spec.kind == kindSection {
				checkSettingsMapping(v, key, root, out)
				continue
			}
			for j := 0; j+1 < len(v.Content); j += 2 {
				if c := v.Content[j+1]; c.Kind != yaml.ScalarNode || !colorName.MatchString(c.Value) {
					*out = append(*out, &v1.SettingsProblem{Line: int32(c.Line), Key: key,
						Message: fmt.Sprintf("%q is no colour; use red, orange, yellow, green, teal, blue, darkblue, purple, pink, brown or gray", c.Value)})
				}
			}
		case kindBool:
			if !scalar || v.Tag != "!!bool" {
				add("%s is true or false", key)
			}
		case kindChoice:
			if !scalar || !slices.Contains(spec.values, v.Value) {
				add("%s is %s, not %q", key, orList(spec.values), v.Value)
			}
		case kindInt:
			n, err := strconv.Atoi(v.Value)
			switch {
			case !scalar || err != nil:
				add("%s is a number", key)
			case key == "editor.indentSize" && (n < 1 || n > 16):
				add("%s is 1 to 16", key)
			}
		case kindText:
			if !scalar {
				add("%s is a text", key)
			} else if spec.check != nil {
				if err := spec.check(v.Value); err != nil {
					add("%s: %s", key, connectMessage(err))
				}
			}
		case kindList:
			if v.Kind != yaml.SequenceNode {
				add("%s is a list like [.md, .txt]", key)
				continue
			}
			for _, e := range v.Content {
				if spec.check != nil {
					if err := spec.check(e.Value); err != nil || e.Kind != yaml.ScalarNode {
						*out = append(*out, &v1.SettingsProblem{Line: int32(e.Line), Key: key, Message: fmt.Sprintf("%q: %s", e.Value, connectMessage(err))})
					}
					continue
				}
				if _, err := cleanExtension(e.Value); err != nil || e.Kind != yaml.ScalarNode {
					*out = append(*out, &v1.SettingsProblem{Line: int32(e.Line), Key: key, Message: fmt.Sprintf("%q is no file extension", e.Value)})
				}
			}
		}
	}
}

func orList(values []string) string {
	if len(values) < 2 {
		return strings.Join(values, "")
	}
	return strings.Join(values[:len(values)-1], ", ") + " or " + values[len(values)-1]
}

func connectMessage(err error) string {
	if ce, ok := err.(*connect.Error); ok {
		return ce.Message()
	}
	return err.Error()
}

func settingsKeysToProto() []*v1.SettingsKey {
	var keys []*v1.SettingsKey
	for _, s := range settingSpecs {
		values := s.values
		if s.kind == kindBool {
			values = []string{"true", "false"}
		}
		keys = append(keys, &v1.SettingsKey{
			Key: s.key, Section: s.kind == kindSection || s.kind == kindColors, Help: s.help, Values: values,
			DefaultValue: s.def, Example: s.example, RootOnly: s.rootOnly,
		})
	}
	return keys
}

// settingsFileOf describes the settings file of folder with text, or with
// what it has (or the template) for text == nil.
func settingsFileOf(nb config.Notebook, folder string, text *string) (*v1.SettingsFile, error) {
	rel := settingsPath(folder)
	f := &v1.SettingsFile{Folder: folder, Path: rel, Keys: settingsKeysToProto()}
	data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
	f.Exists = err == nil
	switch {
	case text != nil:
		f.Text = *text
	case f.Exists:
		f.Text = string(data)
	default:
		f.Text = settingsTemplate(folder == "")
	}
	problems, err := checkSettingsText(f.Text, folder == "")
	if err != nil {
		f.Problems = []*v1.SettingsProblem{{Message: connectMessage(err), Fatal: true}}
	}
	f.Problems = append(f.Problems, problems...)
	return f, nil
}

// settingsFolder checks the folder of a settings file: "" or one that
// exists.
func settingsFolder(nb config.Notebook, folder string) (string, error) {
	folder, err := cleanPath(folder, true)
	if err != nil {
		return "", err
	}
	if fi, err := os.Stat(filepath.Join(nb.Path, filepath.FromSlash(folder))); err != nil || !fi.IsDir() {
		return "", connect.NewError(connect.CodeNotFound, fmt.Errorf("no folder %q", folder))
	}
	return folder, nil
}

func (s *Service) GetSettingsFile(ctx context.Context, req *connect.Request[v1.GetSettingsFileRequest]) (*connect.Response[v1.SettingsFile], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := settingsFolder(nb, req.Msg.Folder)
	if err != nil {
		return nil, err
	}
	f, err := settingsFileOf(nb, folder, nil)
	if err != nil {
		return nil, err
	}
	return ok(f)
}

func (s *Service) CheckSettingsFile(ctx context.Context, req *connect.Request[v1.CheckSettingsFileRequest]) (*connect.Response[v1.SettingsFile], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(req.Msg.Folder, true)
	if err != nil {
		return nil, err
	}
	f, err := settingsFileOf(nb, folder, &req.Msg.Text)
	if err != nil {
		return nil, err
	}
	return ok(f)
}

func (s *Service) SaveSettingsFile(ctx context.Context, req *connect.Request[v1.SaveSettingsFileRequest]) (*connect.Response[v1.SettingsFile], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := settingsFolder(nb, req.Msg.Folder)
	if err != nil {
		return nil, err
	}
	text := req.Msg.Text
	if _, err := checkSettingsText(text, folder == ""); err != nil {
		return nil, err
	}
	rel := settingsPath(folder)
	full := filepath.Join(nb.Path, filepath.FromSlash(rel))
	before, _ := os.ReadFile(full)
	if strings.TrimSpace(text) == "" {
		if err := os.Remove(full); err != nil && !os.IsNotExist(err) {
			return nil, err
		}
	} else {
		if !strings.HasSuffix(text, "\n") {
			text += "\n"
		}
		if err := writeFile(nb.Path, rel, []byte(text)); err != nil {
			return nil, err
		}
	}
	after, _ := os.ReadFile(full)
	if string(before) != string(after) {
		msg := "Changed the notebook settings"
		if folder != "" {
			msg = "Changed the settings of " + folder
		}
		if err := b.repo.Commit(msg, signature(nb), rel); err != nil {
			return nil, err
		}
	}
	f, err := settingsFileOf(nb, folder, nil)
	if err != nil {
		return nil, err
	}
	return ok(f)
}
