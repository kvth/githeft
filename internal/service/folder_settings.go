package service

import (
	"cmp"
	"context"
	"errors"
	"fmt"
	"log"
	"maps"
	"os"
	"path"
	"path/filepath"
	"strconv"
	"strings"

	"connectrpc.com/connect"
	"google.golang.org/protobuf/proto"
	"gopkg.in/yaml.v3"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/editorconfig"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
)

// frontMatterSettings is the front matter key under which a note changes
// its own editor settings:
//
//	githeft:
//	  alignTables: false
const frontMatterSettings = "githeft"

// fromFrontMatter is the origin of the editor settings a note sets itself.
const fromFrontMatter = "front matter"

// editorAt returns the editor settings for the note rel: those of
// .editorconfig, then those of the settings files down to the folder dir
// (or none for a dir of "-"), with where each came from.
func (t *settingsTree) editorAt(dir, rel string) (editorKeys, map[string]string) {
	var e editorKeys
	from := map[string]string{}
	ec, ecFrom := editorconfigKeys(t.nb.Path, rel)
	e.over(ec, from, func(key string) string { return ecFrom[key] })
	if dir != "-" {
		s := t.at(dir)
		e.over(s.editor, from, func(key string) string { return s.from[key] })
	}
	return e, from
}

// editor returns the editor settings for the note rel, whose front matter
// doc may change them.
func (t *settingsTree) editor(rel string, doc notes.Doc) *v1.EditorSettings {
	e, from := t.editorAt(parentDir(rel), rel)
	if n := doc.Values()[frontMatterSettings]; n != nil && n.Kind == yaml.MappingNode {
		var own editorKeys
		n.Decode(&own) // values of the wrong type stay unset
		e.over(own, from, file(fromFrontMatter))
	}
	return editorToProto(e, true)
}

// editorconfigKeys returns the editor settings .editorconfig files give
// the file rel.
func editorconfigKeys(root, rel string) (editorKeys, map[string]string) {
	props := editorconfig.Properties(root, rel)
	var e editorKeys
	from := map[string]string{}
	boolean := func(prop, key string, dst **bool) {
		switch p := props[prop]; p.Value {
		case "true", "false":
			v := p.Value == "true"
			*dst = &v
			from[key] = p.From
		}
	}
	boolean("trim_trailing_whitespace", "editor.trimTrailingWhitespace", &e.TrimTrailingWhitespace)
	boolean("insert_final_newline", "editor.finalNewline", &e.FinalNewline)
	if p := props["indent_style"]; p.Value == "space" || p.Value == "tab" {
		e.IndentStyle = &p.Value
		from["editor.indentStyle"] = p.From
	}
	size := props["indent_size"]
	if _, err := strconv.Atoi(size.Value); err != nil {
		size = props["tab_width"]
	}
	if n, err := strconv.Atoi(size.Value); err == nil {
		e.IndentSize = &n
		from["editor.indentSize"] = size.From
	}
	return e, from
}

// editorToProto describes e; with defaults, as it applies to a note.
func editorToProto(e editorKeys, defaults bool) *v1.EditorSettings {
	e = e.valid()
	p := &v1.EditorSettings{
		AlignTables:            e.AlignTables,
		FormatOnSave:           e.FormatOnSave,
		ListMarker:             e.ListMarker,
		TrimTrailingWhitespace: e.TrimTrailingWhitespace,
		FinalNewline:           e.FinalNewline,
	}
	if e.IndentStyle != nil {
		p.IndentWithTabs = proto.Bool(*e.IndentStyle == "tab")
	}
	if e.IndentSize != nil {
		p.IndentSize = proto.Int32(int32(*e.IndentSize))
	}
	if defaults {
		p.AlignTables = proto.Bool(p.GetAlignTables() || p.AlignTables == nil)
		p.FormatOnSave = proto.Bool(p.GetFormatOnSave())
		p.TrimTrailingWhitespace = proto.Bool(p.GetTrimTrailingWhitespace())
		p.IndentWithTabs = proto.Bool(p.GetIndentWithTabs())
		p.IndentSize = proto.Int32(cmp.Or(p.GetIndentSize(), 4))
	}
	return p
}

func editorFromProto(p *v1.EditorSettings) (editorKeys, error) {
	var e editorKeys
	if p == nil {
		return e, nil
	}
	e.AlignTables, e.FormatOnSave = p.AlignTables, p.FormatOnSave
	e.TrimTrailingWhitespace, e.FinalNewline = p.TrimTrailingWhitespace, p.FinalNewline
	if p.ListMarker != nil {
		m := strings.TrimSpace(p.GetListMarker())
		if m != "-" && m != "*" && m != "+" {
			return e, invalid("the list marker is -, * or +, not %q", m)
		}
		e.ListMarker = &m
	}
	if p.IndentWithTabs != nil {
		style := "space"
		if p.GetIndentWithTabs() {
			style = "tab"
		}
		e.IndentStyle = &style
	}
	if p.IndentSize != nil {
		n := int(p.GetIndentSize())
		if n < 1 || n > 16 {
			return e, invalid("the indent size is 1 to 16, not %d", n)
		}
		e.IndentSize = &n
	}
	return e, nil
}

// folderSettingsToProto describes the note settings of nb, all of them.
func folderSettingsToProto(nb config.Notebook) *v1.FolderSettings {
	var p v1.Notebook
	noteSettingsToProto(nb.NoteSettings, &p)
	f := &v1.FolderSettings{
		NewNoteName:         v1.NewNoteName_NEW_NOTE_NAME_TITLE.Enum(),
		TitleFrom:           p.TitleFrom.Enum(),
		FrontMatterDisabled: proto.Bool(p.FrontMatter.Disabled),
		CreatedKey:          proto.String(p.FrontMatter.CreatedKey),
		ModifiedKey:         proto.String(p.FrontMatter.ModifiedKey),
		TagsKey:             proto.String(p.FrontMatter.TagsKey),
		DateFormat:          p.FrontMatter.DateFormat.Enum(),
		ExtraFrontMatter:    proto.String(p.FrontMatter.Extra),
	}
	if nb.NewNoteName == "datetime" {
		f.NewNoteName = v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME.Enum()
	}
	return f
}

// ownSettingsToProto describes the note settings that k sets, leaving out
// invalid ones.
func ownSettingsToProto(k settingsKeys) *v1.FolderSettings {
	nb := config.Notebook{NewNoteName: "title"}
	from := map[string]string{}
	k.applyNote(&nb, "", from)
	all := folderSettingsToProto(nb)
	set := func(key string) bool { _, found := from[key]; return found }
	f := &v1.FolderSettings{}
	if set("newNoteName") {
		f.NewNoteName = all.NewNoteName
	}
	if set("titleFrom") {
		f.TitleFrom = all.TitleFrom
	}
	if set("frontMatter.disabled") {
		f.FrontMatterDisabled = all.FrontMatterDisabled
	}
	if set("frontMatter.createdKey") {
		f.CreatedKey = all.CreatedKey
	}
	if set("frontMatter.modifiedKey") {
		f.ModifiedKey = all.ModifiedKey
	}
	if set("frontMatter.tagsKey") {
		f.TagsKey = all.TagsKey
	}
	if set("frontMatter.dateFormat") {
		f.DateFormat = all.DateFormat
	}
	if set("frontMatter.extra") {
		f.ExtraFrontMatter = all.ExtraFrontMatter
	}
	return f
}

// settingsFromProto checks the settings p sets for a folder.
func settingsFromProto(p *v1.FolderSettings) (settingsKeys, error) {
	var k settingsKeys
	if p == nil {
		return k, nil
	}
	str := func(s string) *string { return &s }
	if p.NewNoteName != nil {
		switch p.GetNewNoteName() {
		case v1.NewNoteName_NEW_NOTE_NAME_TITLE:
			k.NewNoteName = str("title")
		case v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME:
			k.NewNoteName = str("datetime")
		default:
			return k, invalid("unknown new note name %v", p.GetNewNoteName())
		}
	}
	if p.TitleFrom != nil {
		if p.GetTitleFrom() == v1.TitleFrom_TITLE_FROM_HEADING {
			k.TitleFrom = str(titleFromHeading)
		} else if name, found := titleFromNames[p.GetTitleFrom()]; found {
			k.TitleFrom = &name
		} else {
			return k, invalid("unknown title source %v", p.GetTitleFrom())
		}
	}
	fm := &k.FrontMatter
	fm.Disabled = p.FrontMatterDisabled
	for _, f := range []struct {
		dst **string
		val *string
	}{{&fm.CreatedKey, p.CreatedKey}, {&fm.ModifiedKey, p.ModifiedKey}, {&fm.TagsKey, p.TagsKey}} {
		if f.val == nil {
			continue
		}
		v, err := cleanFrontMatterKey(*f.val)
		if err != nil {
			return k, err
		}
		if v != "" {
			*f.dst = &v
		}
	}
	if p.DateFormat != nil {
		if p.GetDateFormat() == v1.DateFormat_DATE_FORMAT_ISO8601 {
			fm.DateFormat = str(dateFormatDefault)
		} else if name, found := dateFormatNames[p.GetDateFormat()]; found {
			fm.DateFormat = &name
		} else {
			return k, invalid("unknown date format %v", p.GetDateFormat())
		}
	}
	if p.ExtraFrontMatter != nil {
		extra, err := cleanExtraFrontMatter(p.GetExtraFrontMatter())
		if err != nil {
			return k, err
		}
		fm.Extra = &extra
	}
	var err error
	k.Editor, err = editorFromProto(p.Editor)
	return k, err
}

func (s *Service) GetFolderSettings(ctx context.Context, req *connect.Request[v1.GetFolderSettingsRequest]) (*connect.Response[v1.GetFolderSettingsResponse], error) {
	nb, _, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(req.Msg.Folder, true)
	if err != nil {
		return nil, err
	}
	return ok(folderSettingsOf(nb, folder))
}

func folderSettingsOf(nb config.Notebook, folder string) *v1.GetFolderSettingsResponse {
	t := newSettingsTree(nb)
	own := readSettingsDoc(nb.Path, folder).keys()
	// A note named like a new one, for .editorconfig.
	newNote := path.Join(folder, "note"+extensions(nb)[0])
	res := &v1.GetFolderSettingsResponse{InheritedFrom: map[string]string{}}
	var inherited config.Notebook
	var editor editorKeys
	if folder == "" {
		// The root's note settings are the notebook's (UpdateNotebook).
		res.Own = &v1.FolderSettings{}
		clearNoteSettings(&inherited)
		editor, res.InheritedFrom = t.editorAt("-", newNote)
	} else {
		res.Own = ownSettingsToProto(own)
		parent := t.at(parentDir(folder))
		inherited = parent.nb
		editor, res.InheritedFrom = t.editorAt(parentDir(folder), newNote)
		for k, v := range parent.from {
			if !strings.HasPrefix(k, "editor.") {
				res.InheritedFrom[k] = v
			}
		}
	}
	maps.DeleteFunc(res.InheritedFrom, func(_, v string) bool { return v == "" })
	res.Own.Editor = editorToProto(own.Editor, false)
	res.Inherited = folderSettingsToProto(inherited)
	res.Inherited.Editor = editorToProto(editor, true)
	return res
}

func (s *Service) SetFolderSettings(ctx context.Context, req *connect.Request[v1.SetFolderSettingsRequest]) (*connect.Response[v1.GetFolderSettingsResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	folder, err := cleanPath(req.Msg.Folder, true)
	if err != nil {
		return nil, err
	}
	if fi, err := os.Stat(filepath.Join(nb.Path, filepath.FromSlash(folder))); err != nil || !fi.IsDir() {
		return nil, connect.NewError(connect.CodeNotFound, fmt.Errorf("no folder %q", folder))
	}
	k, err := settingsFromProto(req.Msg.Settings)
	if err != nil {
		return nil, err
	}
	d := readSettingsDoc(nb.Path, folder)
	before, _ := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(d.rel)))
	if folder != "" {
		d.setNoteSettings(k, false)
	}
	d.setEditor(k.Editor)
	if err := d.write(nb.Path); err != nil {
		return nil, err
	}
	after, _ := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(d.rel)))
	if string(before) != string(after) {
		msg := "Changed the editor settings"
		if folder != "" {
			msg = "Changed the settings of " + folder
		}
		if err := b.repo.Commit(msg, signature(nb), d.rel); err != nil {
			return nil, err
		}
	}
	return ok(folderSettingsOf(nb, folder))
}

// migrateSettings moves the settings a notebook kept in .githeft/ before
// version 2 into the .githeft.yaml in its root, in a commit. A device with
// an older version of the app may bring the folder back; it is removed
// again, the root's file winning.
func (s *Service) migrateSettings(nb config.Notebook, b *book) {
	dir := filepath.Join(nb.Path, gitsync.LegacySettingsDir)
	if _, err := os.Stat(dir); err != nil || b.repo.Detached() {
		return
	}
	b.settingsMu.Lock()
	defer b.settingsMu.Unlock()
	if _, err := os.Stat(dir); err != nil {
		return
	}
	if err := migrateSettings(nb, b); err != nil {
		log.Printf("moving the settings of %s: %v", nb.Path, err)
	}
}

func migrateSettings(nb config.Notebook, b *book) error {
	d := readSettingsDoc(nb.Path, "")
	if !d.found {
		legacy := &settingsDoc{rel: legacySettingsFile}
		legacy.read(nb.Path)
		// The comments, the order and the keys of newer versions stay.
		d.doc = legacy.doc
		d.doc.HeadComment = ""
		if keys := d.mapping().Content; len(keys) > 0 && strings.Contains(keys[0].HeadComment, "set in Githeft") {
			keys[0].HeadComment = ""
		}
		var tags tagSettings
		tagsDoc := &settingsDoc{rel: legacyTagsFile}
		tagsDoc.read(nb.Path)
		tagsDoc.mapping().Decode(&tags)
		if err := d.set(tags.Colors, "tags", "colors"); err != nil {
			return err
		}
		if err := d.write(nb.Path); err != nil {
			return err
		}
	}
	paths := []string{sharedSettingsFile}
	for _, f := range []string{legacySettingsFile, legacyTagsFile} {
		if err := os.Remove(filepath.Join(nb.Path, filepath.FromSlash(f))); err == nil {
			paths = append(paths, f)
		} else if !errors.Is(err, os.ErrNotExist) {
			return err
		}
	}
	// Anything else in it stays.
	os.Remove(filepath.Join(nb.Path, gitsync.LegacySettingsDir))
	return b.repo.Commit("Moved the notebook settings to "+sharedSettingsFile, signature(nb), paths...)
}
