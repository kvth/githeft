package service

import (
	"bytes"
	"errors"
	"log"
	"os"
	"path/filepath"
	"reflect"
	"slices"

	"gopkg.in/yaml.v3"

	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
)

// sharedSettingsFile keeps a notebook's note settings in the repository, so
// every device that syncs it names, reads and writes notes the same way:
//
//	version: 1
//	titleFrom: frontmatter
//	frontMatter:
//	  dateFormat: date
//
// Only settings that differ from the defaults are written. Keys this
// version does not know are kept for newer versions, and invalid values
// count as the defaults. Whoever can push to the notebook can change the
// file, so nothing in it may fetch, run or authenticate anything.
const sharedSettingsFile = gitsync.SettingsDir + "/config.yaml"

const sharedSettingsVersion = 1

type sharedSettings struct {
	Version        int               `yaml:"version"`
	NewNoteName    string            `yaml:"newNoteName,omitempty"`
	DefaultFolder  string            `yaml:"defaultFolder,omitempty"`
	NoteExtensions []string          `yaml:"noteExtensions,omitempty"`
	TitleFrom      string            `yaml:"titleFrom,omitempty"`
	FrontMatter    sharedFrontMatter `yaml:"frontMatter,omitempty"`
	Other          map[string]any    `yaml:",inline"`
}

type sharedFrontMatter struct {
	Disabled    bool           `yaml:"disabled,omitempty"`
	CreatedKey  string         `yaml:"createdKey,omitempty"`
	ModifiedKey string         `yaml:"modifiedKey,omitempty"`
	TagsKey     string         `yaml:"tagsKey,omitempty"`
	DateFormat  string         `yaml:"dateFormat,omitempty"`
	Extra       string         `yaml:"extra,omitempty"`
	Other       map[string]any `yaml:",inline"`
}

// readSharedSettings reads the notebook's settings file; found is false if
// it has none. A file that is no YAML counts as all defaults.
func readSharedSettings(root string) (s sharedSettings, found bool) {
	data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(sharedSettingsFile)))
	if errors.Is(err, os.ErrNotExist) {
		return s, false
	}
	if err != nil {
		log.Printf("%s in %s: %v", sharedSettingsFile, root, err)
		return s, true
	}
	if err := yaml.Unmarshal(data, &s); err != nil {
		log.Printf("%s in %s: %v", sharedSettingsFile, root, err)
		return sharedSettings{}, true
	}
	return s, true
}

// apply puts the settings of the file into nb, the defaults where the file
// has none or invalid ones.
func (s sharedSettings) apply(nb *config.Notebook) {
	nb.NewNoteName = "title"
	if s.NewNoteName == "datetime" {
		nb.NewNoteName = "datetime"
	}
	nb.DefaultFolder, _ = cleanPath(s.DefaultFolder, true)
	var n config.NoteSettings
	for _, e := range s.NoteExtensions {
		if e, err := cleanExtension(e); err == nil && e != "" && !slices.Contains(n.NoteExtensions, e) {
			n.NoteExtensions = append(n.NoteExtensions, e)
		}
	}
	if slices.Equal(n.NoteExtensions, notes.Extensions) {
		n.NoteExtensions = nil
	}
	if s.TitleFrom == notes.TitleFrontMatter || s.TitleFrom == notes.TitleFileName {
		n.TitleFrom = s.TitleFrom
	}
	fm := s.FrontMatter
	n.FrontMatter.Disabled = fm.Disabled
	for _, k := range []struct {
		dst      *string
		val, def string
	}{
		{&n.FrontMatter.CreatedKey, fm.CreatedKey, "created"},
		{&n.FrontMatter.ModifiedKey, fm.ModifiedKey, "modified"},
		{&n.FrontMatter.TagsKey, fm.TagsKey, "tags"},
	} {
		if v, err := cleanFrontMatterKey(k.val); err == nil && v != k.def {
			*k.dst = v
		}
	}
	for _, v := range dateFormatNames {
		if v == fm.DateFormat {
			n.FrontMatter.DateFormat = v
		}
	}
	if extra, err := cleanExtraFrontMatter(fm.Extra); err == nil {
		n.FrontMatter.Extra = extra
	}
	nb.NoteSettings = n
}

// noteSettingsOf returns the note settings of nb as the file has them.
func noteSettingsOf(nb config.Notebook) sharedSettings {
	s := sharedSettings{
		DefaultFolder:  nb.DefaultFolder,
		NoteExtensions: nb.NoteExtensions,
		TitleFrom:      nb.TitleFrom,
		FrontMatter: sharedFrontMatter{
			Disabled:    nb.FrontMatter.Disabled,
			CreatedKey:  nb.FrontMatter.CreatedKey,
			ModifiedKey: nb.FrontMatter.ModifiedKey,
			TagsKey:     nb.FrontMatter.TagsKey,
			DateFormat:  nb.FrontMatter.DateFormat,
			Extra:       nb.FrontMatter.Extra,
		},
	}
	if nb.NewNoteName == "datetime" {
		s.NewNoteName = "datetime"
	}
	if len(s.NoteExtensions) == 0 {
		s.NoteExtensions = nil
	}
	return s
}

// sameNoteSettings tells whether a and b name, read and write notes alike.
func sameNoteSettings(a, b config.Notebook) bool {
	return reflect.DeepEqual(noteSettingsOf(a), noteSettingsOf(b))
}

// clearNoteSettings sets nb's note settings to the defaults.
func clearNoteSettings(nb *config.Notebook) {
	nb.NewNoteName, nb.DefaultFolder, nb.NoteSettings = "title", "", config.NoteSettings{}
}

// writeSharedSettings writes nb's note settings into the notebook's file,
// keeping what prev, the file as it was, has that this version does not
// know.
func writeSharedSettings(root string, nb config.Notebook, prev sharedSettings) error {
	s := noteSettingsOf(nb)
	s.Version = max(prev.Version, sharedSettingsVersion)
	s.Other, s.FrontMatter.Other = prev.Other, prev.FrontMatter.Other
	var buf bytes.Buffer
	buf.WriteString("# Notebook settings, set in Githeft. They apply on every device that syncs\n# this notebook.\n")
	enc := yaml.NewEncoder(&buf)
	enc.SetIndent(2)
	if err := enc.Encode(s); err != nil {
		return err
	}
	if err := enc.Close(); err != nil {
		return err
	}
	return writeFile(root, sharedSettingsFile, buf.Bytes())
}

// effective returns nb with the note settings that apply to it: those of
// the notebook's file, unless the device keeps its own or the notebook has
// none.
func effective(nb config.Notebook) config.Notebook {
	if nb.SettingsOnDevice {
		return nb
	}
	if s, found := readSharedSettings(nb.Path); found {
		s.apply(&nb)
	}
	return nb
}

func hasSharedSettings(root string) bool {
	_, err := os.Stat(filepath.Join(root, filepath.FromSlash(sharedSettingsFile)))
	return err == nil
}
