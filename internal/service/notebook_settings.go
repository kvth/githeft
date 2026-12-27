package service

import (
	"bytes"
	"errors"
	"log"
	"maps"
	"os"
	"path"
	"path/filepath"
	"reflect"
	"slices"
	"strconv"
	"strings"

	"gopkg.in/yaml.v3"

	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
)

// sharedSettingsFile keeps settings in the notebook, so that every device that
// syncs it names, reads and writes notes the same way. The one in the
// root has the notebook's:
//
//	version: 2
//	titleFrom: frontmatter
//	frontMatter:
//	  dateFormat: date
//	tags:
//	  colors:
//	    work: blue
//	editor:
//	  formatOnSave: true
//
// One in a folder changes the note and editor settings for the notes in it
// and its subfolders:
//
//	newNoteName: datetime
//	editor:
//	  alignTables: false
//
// The app only writes settings that differ from the defaults (or, in a
// folder, that the user set there), and keeps comments and the keys this
// version does not know. Invalid values count as unset. Whoever can push
// to the notebook can change the files, so nothing in them may fetch, run
// or authenticate anything.
const sharedSettingsFile = gitsync.SettingsFile

const sharedSettingsVersion = 2

// Where notebooks kept their settings before version 2; moved into the
// root's sharedSettingsFile when the app opens them.
var (
	legacySettingsFile = gitsync.LegacySettingsDir + "/config.yaml"
	legacyTagsFile     = gitsync.LegacySettingsDir + "/tags.yaml"
)

// settingsKeys are the settings a file has; nil fields are unset.
type settingsKeys struct {
	// The notebook's, only read from the root.
	DefaultFolder  *string     `yaml:"defaultFolder"`
	NoteExtensions []string    `yaml:"noteExtensions"`
	Tags           tagSettings `yaml:"tags"`

	NewNoteName *string         `yaml:"newNoteName"`
	TitleFrom   *string         `yaml:"titleFrom"`
	FrontMatter frontMatterKeys `yaml:"frontMatter"`
	Editor      editorKeys      `yaml:"editor"`
	Spelling    spellingKeys    `yaml:"spelling"`
}

// spellingKeys are how notes are spell checked.
type spellingKeys struct {
	Check     *bool    `yaml:"check"`
	Languages []string `yaml:"languages"`
}

type frontMatterKeys struct {
	Disabled    *bool   `yaml:"disabled"`
	CreatedKey  *string `yaml:"createdKey"`
	ModifiedKey *string `yaml:"modifiedKey"`
	TagsKey     *string `yaml:"tagsKey"`
	DateFormat  *string `yaml:"dateFormat"`
	Extra       *string `yaml:"extra"`
}

// editorKeys are how the editor writes notes; see v1.EditorSettings.
type editorKeys struct {
	AlignTables            *bool   `yaml:"alignTables"`
	FormatOnSave           *bool   `yaml:"formatOnSave"`
	ListMarker             *string `yaml:"listMarker"`
	TrimTrailingWhitespace *bool   `yaml:"trimTrailingWhitespace"`
	FinalNewline           *bool   `yaml:"finalNewline"`
	IndentStyle            *string `yaml:"indentStyle"` // "space" or "tab"
	IndentSize             *int    `yaml:"indentSize"`
}

// hasNoteSettings tells whether k has note settings, which then replace
// those a device kept from before notebooks kept them.
func (k settingsKeys) hasNoteSettings() bool {
	return k.DefaultFolder != nil || len(k.NoteExtensions) > 0 || k.NewNoteName != nil || k.TitleFrom != nil ||
		k.FrontMatter != (frontMatterKeys{})
}

// applyRoot puts the notebook's note settings of the root's file into nb,
// the defaults where it has none or invalid ones.
func (k settingsKeys) applyRoot(nb *config.Notebook) {
	clearNoteSettings(nb)
	if k.DefaultFolder != nil {
		nb.DefaultFolder, _ = cleanPath(*k.DefaultFolder, true)
	}
	for _, e := range k.NoteExtensions {
		if e, err := cleanExtension(e); err == nil && e != "" && !slices.Contains(nb.NoteExtensions, e) {
			nb.NoteExtensions = append(nb.NoteExtensions, e)
		}
	}
	if slices.Equal(nb.NoteExtensions, notes.Extensions) {
		nb.NoteExtensions = nil
	}
	k.applyNote(nb, "", nil)
}

// applyNote puts the valid note settings of k that a folder can set into
// nb, noting in from that the file rel set them.
func (k settingsKeys) applyNote(nb *config.Notebook, rel string, from map[string]string) {
	set := func(key string) {
		if from != nil {
			from[key] = rel
		}
	}
	if v := k.NewNoteName; v != nil && (*v == "title" || *v == "datetime") {
		nb.NewNoteName = *v
		set("newNoteName")
	}
	if v := k.TitleFrom; v != nil {
		switch *v {
		case titleFromHeading:
			nb.TitleFrom = ""
			set("titleFrom")
		case notes.TitleFrontMatter, notes.TitleFileName:
			nb.TitleFrom = *v
			set("titleFrom")
		}
	}
	fm := k.FrontMatter
	if fm.Disabled != nil {
		nb.FrontMatter.Disabled = *fm.Disabled
		set("frontMatter.disabled")
	}
	for _, f := range []struct {
		key      string
		dst, val *string
		def      string
	}{
		{"createdKey", &nb.FrontMatter.CreatedKey, fm.CreatedKey, "created"},
		{"modifiedKey", &nb.FrontMatter.ModifiedKey, fm.ModifiedKey, "modified"},
		{"tagsKey", &nb.FrontMatter.TagsKey, fm.TagsKey, "tags"},
	} {
		if f.val == nil {
			continue
		}
		if v, err := cleanFrontMatterKey(*f.val); err == nil && v != "" {
			if v == f.def {
				v = ""
			}
			*f.dst = v
			set("frontMatter." + f.key)
		}
	}
	if v := fm.DateFormat; v != nil {
		if *v == dateFormatDefault {
			nb.FrontMatter.DateFormat = ""
			set("frontMatter.dateFormat")
		} else if slices.Contains(slices.Collect(maps.Values(dateFormatNames)), *v) {
			nb.FrontMatter.DateFormat = *v
			set("frontMatter.dateFormat")
		}
	}
	if v := fm.Extra; v != nil {
		if extra, err := cleanExtraFrontMatter(*v); err == nil {
			nb.FrontMatter.Extra = extra
			set("frontMatter.extra")
		}
	}
}

// The names of the default title source and date format, which only a
// folder's file has a reason to write.
const (
	titleFromHeading  = "heading"
	dateFormatDefault = "iso8601"
)

// valid returns e without the settings that have invalid values.
func (e editorKeys) valid() editorKeys {
	if v := e.ListMarker; v != nil && *v != "-" && *v != "*" && *v != "+" {
		e.ListMarker = nil
	}
	if v := e.IndentStyle; v != nil && *v != "space" && *v != "tab" {
		e.IndentStyle = nil
	}
	if v := e.IndentSize; v != nil && (*v < 1 || *v > 16) {
		e.IndentSize = nil
	}
	return e
}

// over sets the fields of e that o sets, noting in from where each came
// from: origin of its key, like "editor.alignTables".
func (e *editorKeys) over(o editorKeys, from map[string]string, origin func(key string) string) {
	ev, ov := reflect.ValueOf(e).Elem(), reflect.ValueOf(o.valid())
	for i := range ov.NumField() {
		if f := ov.Field(i); !f.IsNil() {
			ev.Field(i).Set(f)
			key := "editor." + yamlName(ov.Type().Field(i))
			from[key] = origin(key)
		}
	}
}

// file is an origin for over: all from the file rel.
func file(rel string) func(string) string { return func(string) string { return rel } }

func yamlName(f reflect.StructField) string {
	name, _, _ := strings.Cut(f.Tag.Get("yaml"), ",")
	return name
}

// settingsDoc is a settings file as YAML nodes, so that changing it keeps
// comments, the order of the keys and the keys this version does not know.
type settingsDoc struct {
	rel   string // relative to the notebook root
	doc   *yaml.Node
	found bool
}

// settingsPath is the settings file of the folder dir, "" for the root.
func settingsPath(dir string) string { return path.Join(dir, sharedSettingsFile) }

// readSettingsDoc reads the settings file of the folder dir. A file that is
// no YAML mapping counts as empty.
func readSettingsDoc(root, dir string) *settingsDoc {
	d := &settingsDoc{rel: settingsPath(dir)}
	d.read(root)
	return d
}

func (d *settingsDoc) read(root string) {
	data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(d.rel)))
	if err == nil {
		d.found = true
		var n yaml.Node
		if err := yaml.Unmarshal(data, &n); err != nil {
			log.Printf("%s in %s: %v", d.rel, root, err)
		} else if n.Kind == yaml.DocumentNode && len(n.Content) == 1 && n.Content[0].Kind == yaml.MappingNode {
			d.doc = &n
		}
	} else if !errors.Is(err, os.ErrNotExist) {
		log.Printf("%s in %s: %v", d.rel, root, err)
	}
	if d.doc == nil {
		d.doc = &yaml.Node{Kind: yaml.DocumentNode, Content: []*yaml.Node{{Kind: yaml.MappingNode, Tag: "!!map"}}}
	}
}

func (d *settingsDoc) mapping() *yaml.Node { return d.doc.Content[0] }

// keys decodes the settings; values of the wrong type stay unset.
func (d *settingsDoc) keys() settingsKeys {
	var k settingsKeys
	if err := d.mapping().Decode(&k); err != nil {
		if te := (*yaml.TypeError)(nil); !errors.As(err, &te) {
			log.Printf("%s: %v", d.rel, err)
		}
	}
	return k
}

// set sets the setting at keys to v, or removes it for a nil or empty v,
// along with the maps that it leaves empty.
func (d *settingsDoc) set(v any, keys ...string) error {
	return setNode(d.mapping(), v, keys)
}

func setNode(m *yaml.Node, v any, keys []string) error {
	i := slices.IndexFunc(pairs(m), func(k *yaml.Node) bool { return k.Value == keys[0] }) * 2
	remove := func() { m.Content = slices.Delete(m.Content, i, i+2) }
	if len(keys) > 1 {
		if i < 0 || m.Content[i+1].Kind != yaml.MappingNode {
			if unset(v) {
				return nil
			}
			child := &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
			if i < 0 {
				i = len(m.Content)
				m.Content = append(m.Content, &yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: keys[0]}, child)
			} else {
				m.Content[i+1] = child
			}
		}
		child := m.Content[i+1]
		if err := setNode(child, v, keys[1:]); err != nil {
			return err
		}
		if len(child.Content) == 0 {
			remove()
		}
		return nil
	}
	if unset(v) {
		if i >= 0 {
			remove()
		}
		return nil
	}
	n := &yaml.Node{}
	if err := n.Encode(v); err != nil {
		return err
	}
	if i < 0 {
		m.Content = append(m.Content, &yaml.Node{Kind: yaml.ScalarNode, Tag: "!!str", Value: keys[0]}, n)
		return nil
	}
	old := m.Content[i+1]
	n.HeadComment, n.LineComment, n.FootComment = old.HeadComment, old.LineComment, old.FootComment
	m.Content[i+1] = n
	return nil
}

// pairs returns the keys of the mapping m; index*2 is their place in
// m.Content.
func pairs(m *yaml.Node) []*yaml.Node {
	var keys []*yaml.Node
	for i := 0; i+1 < len(m.Content); i += 2 {
		keys = append(keys, m.Content[i])
	}
	return keys
}

func unset(v any) bool {
	if v == nil {
		return true
	}
	switch rv := reflect.ValueOf(v); rv.Kind() {
	case reflect.Pointer, reflect.Interface:
		return rv.IsNil()
	case reflect.Map, reflect.Slice:
		return rv.Len() == 0
	}
	return false
}

// write saves the file, or removes it when it sets nothing but its
// version.
func (d *settingsDoc) write(root string) error {
	full := filepath.Join(root, filepath.FromSlash(d.rel))
	m := d.mapping()
	if keys := pairs(m); len(keys) == 0 || len(keys) == 1 && keys[0].Value == "version" {
		err := os.Remove(full)
		if errors.Is(err, os.ErrNotExist) {
			return nil
		}
		return err
	}
	var version int
	if i := slices.IndexFunc(pairs(m), func(k *yaml.Node) bool { return k.Value == "version" }); i < 0 {
		m.Content = append([]*yaml.Node{
			{Kind: yaml.ScalarNode, Tag: "!!str", Value: "version"},
			{Kind: yaml.ScalarNode, Tag: "!!int", Value: strconv.Itoa(sharedSettingsVersion)},
		}, m.Content...)
	} else if m.Content[2*i+1].Decode(&version); version < sharedSettingsVersion {
		d.set(sharedSettingsVersion, "version")
	}
	if !d.found {
		if d.rel == sharedSettingsFile {
			d.doc.HeadComment = "Notebook settings, set in Githeft. They apply on every device that syncs\nthis notebook; a " + sharedSettingsFile + " in a folder changes them for the notes in it."
		} else {
			d.doc.HeadComment = "Settings for the notes in this folder and its subfolders, set in Githeft."
		}
	}
	var buf bytes.Buffer
	enc := yaml.NewEncoder(&buf)
	enc.SetIndent(2)
	if err := enc.Encode(d.doc); err != nil {
		return err
	}
	if err := enc.Close(); err != nil {
		return err
	}
	return writeFile(root, d.rel, buf.Bytes())
}

// rootSettings reads the settings of the notebook's root, from where
// notebooks kept them before version 2 if it has no sharedSettingsFile yet;
// found tells whether they have note settings.
func rootSettings(root string) (k settingsKeys, found bool) {
	d := readSettingsDoc(root, "")
	if d.found {
		k = d.keys()
		return k, k.hasNoteSettings()
	}
	legacy := &settingsDoc{rel: legacySettingsFile}
	legacy.read(root)
	k = legacy.keys()
	k.Editor = editorKeys{}
	tags := &settingsDoc{rel: legacyTagsFile}
	tags.read(root)
	tags.mapping().Decode(&k.Tags)
	return k, legacy.found
}

// noteSettingsOf returns the settings a root's file has for the note
// settings of nb: nil for the defaults.
func noteSettingsOf(nb config.Notebook) settingsKeys {
	str := func(s string) *string {
		if s == "" {
			return nil
		}
		return &s
	}
	var k settingsKeys
	k.DefaultFolder = str(nb.DefaultFolder)
	k.NoteExtensions = nb.NoteExtensions
	if nb.NewNoteName == "datetime" {
		k.NewNoteName = str("datetime")
	}
	k.TitleFrom = str(nb.TitleFrom)
	fm := nb.FrontMatter
	if fm.Disabled {
		k.FrontMatter.Disabled = &fm.Disabled
	}
	k.FrontMatter.CreatedKey = str(fm.CreatedKey)
	k.FrontMatter.ModifiedKey = str(fm.ModifiedKey)
	k.FrontMatter.TagsKey = str(fm.TagsKey)
	k.FrontMatter.DateFormat = str(fm.DateFormat)
	k.FrontMatter.Extra = str(fm.Extra)
	return k
}

// setNoteSettings sets the note settings of d to those of k.
func (d *settingsDoc) setNoteSettings(k settingsKeys, notebook bool) {
	d.set(k.NewNoteName, "newNoteName")
	if notebook {
		d.set(k.DefaultFolder, "defaultFolder")
		d.set(k.NoteExtensions, "noteExtensions")
	}
	d.set(k.TitleFrom, "titleFrom")
	fm := k.FrontMatter
	d.set(fm.Disabled, "frontMatter", "disabled")
	d.set(fm.CreatedKey, "frontMatter", "createdKey")
	d.set(fm.ModifiedKey, "frontMatter", "modifiedKey")
	d.set(fm.TagsKey, "frontMatter", "tagsKey")
	d.set(fm.DateFormat, "frontMatter", "dateFormat")
	d.set(fm.Extra, "frontMatter", "extra")
}

// setEditor sets the editor settings of d to e.
func (d *settingsDoc) setEditor(e editorKeys) {
	v := reflect.ValueOf(e)
	for i := range v.NumField() {
		d.set(v.Field(i).Interface(), "editor", yamlName(v.Type().Field(i)))
	}
}

// sameNoteSettings tells whether a and b name, read and write notes alike.
func sameNoteSettings(a, b config.Notebook) bool {
	return reflect.DeepEqual(noteSettingsOf(a), noteSettingsOf(b))
}

// clearNoteSettings sets nb's note settings to the defaults.
func clearNoteSettings(nb *config.Notebook) {
	nb.NewNoteName, nb.DefaultFolder, nb.NoteSettings = "title", "", config.NoteSettings{}
}

// writeSharedSettings writes nb's note settings into the root's file.
func writeSharedSettings(root string, nb config.Notebook) error {
	d := readSettingsDoc(root, "")
	d.setNoteSettings(noteSettingsOf(nb), true)
	return d.write(root)
}

// effective returns nb with the note settings that apply to it: those of
// the root's file, unless the device keeps its own or the notebook has
// none.
func effective(nb config.Notebook) config.Notebook {
	if nb.SettingsOnDevice {
		return nb
	}
	if k, found := rootSettings(nb.Path); found {
		k.applyRoot(&nb)
	}
	return nb
}

func hasSharedSettings(root string) bool {
	_, found := rootSettings(root)
	return found
}

// folderSettings are the settings that apply to the notes of a folder.
type folderSettings struct {
	// NewNoteName and NoteSettings for the folder.
	nb     config.Notebook
	editor editorKeys
	// The file that set each setting, by its key; missing for the defaults
	// and the device's settings.
	from map[string]string
}

// settingsTree reads the settings files of a notebook as they are needed.
type settingsTree struct {
	nb      config.Notebook // with the root's settings applied (effective)
	folders map[string]*folderSettings
}

func newSettingsTree(nb config.Notebook) *settingsTree {
	return &settingsTree{nb: nb, folders: map[string]*folderSettings{}}
}

// at returns the settings for the notes in the folder dir ("" for the
// root).
func (t *settingsTree) at(dir string) *folderSettings {
	if s, ok := t.folders[dir]; ok {
		return s
	}
	s := &folderSettings{nb: t.nb, from: map[string]string{}}
	if dir == "" {
		d := readSettingsDoc(t.nb.Path, "")
		k := d.keys()
		if !t.nb.SettingsOnDevice && d.found {
			var scratch config.Notebook
			k.applyNote(&scratch, d.rel, s.from)
		}
		s.editor.over(k.Editor, s.from, file(d.rel))
	} else {
		parent := t.at(parentDir(dir))
		*s = folderSettings{nb: parent.nb, editor: parent.editor, from: maps.Clone(parent.from)}
		if d := readSettingsDoc(t.nb.Path, dir); d.found {
			k := d.keys()
			k.applyNote(&s.nb, d.rel, s.from)
			s.editor.over(k.Editor, s.from, file(d.rel))
		}
	}
	t.folders[dir] = s
	return s
}

// options returns how the note rel is read and written.
func (t *settingsTree) options(rel string) notes.Options {
	return noteOptionsOf(t.at(parentDir(rel)).nb)
}

// parentDir is the folder of rel, "" for the root.
func parentDir(rel string) string {
	if dir := path.Dir(rel); dir != "." {
		return dir
	}
	return ""
}
