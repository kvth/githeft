package notes

import (
	"path"
	"regexp"
	"sort"
	"strings"
	"time"
	"unicode"
)

// Extensions of the files that count as notes unless a notebook says
// otherwise.
var Extensions = []string{".md", ".markdown", ".txt"}

// IsNote reports whether a file name has one of the note extensions exts.
func IsNote(name string, exts []string) bool {
	ext := strings.ToLower(path.Ext(name))
	for _, e := range exts {
		if ext == e {
			return true
		}
	}
	return false
}

// IsImage reports whether a file name looks like an image that notes show
// with ![…](…): the formats the app can show on some platform. The app's
// isImageName has the same list.
func IsImage(name string) bool {
	switch strings.ToLower(path.Ext(name)) {
	case ".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".svg", ".heic", ".heif", ".avif":
		return true
	}
	return false
}

// IsAudio tells sound files by their name, like recorded voice notes.
func IsAudio(name string) bool {
	switch strings.ToLower(path.Ext(name)) {
	case ".m4a", ".aac", ".mp3", ".ogg", ".oga", ".opus", ".wav", ".flac", ".webm", ".3gp", ".amr":
		return true
	}
	return false
}

// Options say how notes are read and written. The zero value gives the
// defaults.
type Options struct {
	// TitleFrom is TitleHeading (also ""), TitleFrontMatter or
	// TitleFileName.
	TitleFrom string
	// Front matter keys; empty means created, modified and tags.
	CreatedKey, ModifiedKey, TagsKey string
	// DateLayout is how new notes get their dates: a layout for
	// FormatTime, "" for the default or DateNone for no dates.
	DateLayout string
	// NoFrontMatter: new notes only get one for tags or a type.
	NoFrontMatter bool
	// Extra holds YAML lines every new note gets.
	Extra string
}

// Where titles come from.
const (
	TitleHeading     = "heading"
	TitleFrontMatter = "frontmatter"
	TitleFileName    = "filename"
)

// DateNone as DateLayout writes no dates.
const DateNone = "none"

func or(s, def string) string {
	if s == "" {
		return def
	}
	return s
}

func (o Options) created() string  { return or(o.CreatedKey, "created") }
func (o Options) modified() string { return or(o.ModifiedKey, "modified") }

// Tags is the front matter key of the tags.
func (o Options) Tags() string { return or(o.TagsKey, "tags") }

// Info is what the note list shows.
type Info struct {
	Title    string
	Excerpt  string
	Tags     []string
	Created  time.Time
	Modified time.Time
	Conflict bool
	// Pinned notes are listed first (front matter "pinned: true").
	Pinned bool
	// Archived notes are kept out of the way (front matter "archived: true").
	Archived bool
	// Color is the note's colour name (front matter "color"), lower case.
	Color string
	// Type is the editor the note opens in: TypeChecklist, TypeJournal or
	// "" for Markdown (front matter "type").
	Type string
	// Reminder is when the note reminds (front matter "remind"), nil for
	// never.
	Reminder *Reminder
	// Links are the targets of [[wiki links]] and of relative Markdown links
	// (as written, not resolved).
	Links []string
}

// Editor types as GitJournal writes them into the front matter.
const (
	TypeChecklist = "Checklist"
	TypeJournal   = "Journal"
)

var (
	wikiLink = regexp.MustCompile(`\[\[([^\]|#\n]+)(?:#[^\]|\n]*)?(?:\|[^\]\n]*)?\]\]`)
	mdLink   = regexp.MustCompile(`(?:^|[^!])\[[^\]\n]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)`)
)

// LocalLink reports whether a Markdown link target points into the notebook
// rather than to a web page or an anchor.
func LocalLink(href string) bool {
	return href != "" && !strings.HasPrefix(href, "#") && !strings.Contains(href, "://") &&
		!strings.HasPrefix(href, "mailto:") && !strings.HasPrefix(href, "tel:")
}

// Describe extracts title, tags, dates and an excerpt from a note's text.
// name is the file name, the title of last resort; fileTime stands in for
// missing dates.
func Describe(name, raw string, fileTime time.Time, o Options) Info {
	doc := Parse(raw)
	front := fields(doc.Values())
	info := Info{Created: fileTime, Modified: fileTime}
	if v, ok := front.get(o.created()); ok {
		if t, _, ok := ParseTime(v); ok {
			info.Created = t
		}
	}
	if v, ok := front.get(o.modified()); ok {
		if t, _, ok := ParseTime(v); ok {
			info.Modified = t
		}
	}

	lines := strings.Split(doc.Body, "\n")
	headingLine, heading := -1, ""
	for i, l := range lines {
		if strings.HasPrefix(l, "# ") {
			heading = headingText(l[2:])
			headingLine = i
			break
		}
	}
	frontTitle, _ := front.get("title")
	frontTitle = strings.TrimSpace(frontTitle)
	switch o.TitleFrom {
	case TitleFileName:
		headingLine = -1
	case TitleFrontMatter:
		info.Title = frontTitle
		if info.Title != "" {
			headingLine = -1
		} else {
			info.Title = heading
		}
	default:
		info.Title = heading
		if info.Title == "" {
			info.Title = frontTitle
		}
	}
	if v, ok := front.get("pinned"); ok && strings.EqualFold(strings.TrimSpace(v), "true") {
		info.Pinned = true
	}
	if v, ok := front.get("archived"); ok && strings.EqualFold(strings.TrimSpace(v), "true") {
		info.Archived = true
	}
	if v, ok := front.get("color"); ok {
		info.Color = strings.ToLower(strings.TrimSpace(v))
	}
	if r, ok := front.reminder(); ok {
		info.Reminder = &r
	}
	for _, key := range []string{"type", "editorType"} {
		if v, ok := front.get(key); ok {
			switch strings.ToLower(strings.TrimSpace(v)) {
			case "checklist":
				info.Type = TypeChecklist
			case "journal":
				info.Type = TypeJournal
			}
		}
	}
	if info.Title == "" && info.Type == TypeJournal && o.TitleFrom != TitleFileName {
		info.Title = info.Created.Format("Mon 2 Jan 2006, 15:04")
	}
	if info.Title == "" {
		info.Title = strings.TrimSuffix(path.Base(name), path.Ext(name))
	}

	var excerpt strings.Builder
	for i, l := range lines {
		if i == headingLine {
			continue
		}
		if l = strings.TrimSpace(l); l == "" {
			continue
		}
		if excerpt.Len() > 0 {
			excerpt.WriteByte(' ')
		}
		excerpt.WriteString(l)
		if excerpt.Len() > 200 {
			break
		}
	}
	info.Excerpt = truncate(excerpt.String(), 200)

	seen := map[string]bool{}
	for _, t := range front.tags(o.Tags()) {
		if !seen[strings.ToLower(t)] {
			seen[strings.ToLower(t)] = true
			info.Tags = append(info.Tags, t)
		}
	}
	inCode := false
	for _, l := range lines {
		if strings.HasPrefix(strings.TrimSpace(l), "```") {
			inCode = !inCode
			continue
		}
		if inCode {
			continue
		}
		for _, m := range wikiLink.FindAllStringSubmatch(l, -1) {
			info.Links = append(info.Links, strings.TrimSpace(m[1]))
		}
		for _, m := range mdLink.FindAllStringSubmatch(l, -1) {
			if LocalLink(m[1]) {
				info.Links = append(info.Links, m[1])
			}
		}
	}
	sort.Strings(info.Tags)

	info.Conflict = strings.Contains(raw, "\n<<<<<<< ") || strings.HasPrefix(raw, "<<<<<<< ") ||
		strings.Contains(path.Base(name), ConflictMarker)
	return info
}

// ConflictMarker is part of the names of conflict copies.
const ConflictMarker = ".conflict-"

func truncate(s string, n int) string {
	if len(s) <= n {
		return s
	}
	cut := n
	for cut > 0 && !utf8Start(s[cut]) {
		cut--
	}
	return strings.TrimSpace(s[:cut]) + "…"
}

func utf8Start(b byte) bool { return b&0xC0 != 0x80 }

// New returns the text of a new note: front matter with the dates, tags
// and extra lines, then the body.
func New(body string, tags []string, now time.Time, o Options) string {
	return NewDated(body, tags, now, now, o)
}

// NewDated is New for a note made at created and last changed at modified.
func NewDated(body string, tags []string, created, modified time.Time, o Options) string {
	var doc Doc
	if !o.NoFrontMatter {
		if o.DateLayout != DateNone {
			doc.Set(o.created(), FormatTime(created, o.DateLayout))
			doc.Set(o.modified(), FormatTime(modified, o.DateLayout))
		}
		if extra := strings.TrimSpace(o.Extra); extra != "" {
			doc.Front += extra + "\n"
		}
	}
	doc.SetTags(o.Tags(), tags)
	doc.HasFront = doc.Front != ""
	if doc.HasFront && body != "" && !strings.HasPrefix(body, "\n") {
		body = "\n" + body
	}
	doc.Body = body
	return doc.String()
}

// FileName picks a file name with the extension ext for a new note from
// its body: the first heading, else the first line that is not just an
// image, in lower case with _ for spaces (my_note.md); else, or without
// byTitle, the date and time like 20260826T192720.
func FileName(body string, byTitle bool, now time.Time, ext string) string {
	if byTitle {
		lines := strings.Split(body, "\n")
		for _, l := range lines {
			if strings.HasPrefix(l, "# ") {
				if name := slug(headingText(l[2:])); name != "" {
					return name + ext
				}
				break
			}
		}
		for _, l := range lines {
			l = strings.TrimSpace(markup.ReplaceAllString(l, ""))
			if l == "" || imageLine.MatchString(l) {
				continue
			}
			if name := slug(l); name != "" {
				return name + ext
			}
			break
		}
	}
	return now.Format("20060102T150405") + ext
}

// slug turns a title into a file name: "My Note: Ideas" is my_note_ideas.
func slug(title string) string {
	name := sanitize(strings.TrimRight(strings.TrimSpace(title), "#"))
	name = strings.ReplaceAll(strings.ToLower(name), " ", "_")
	return strings.Trim(name, "_")
}

// imageLine is a line with nothing but an image, which says nothing to
// name a note after.
// headingAttributes are Pandoc's attributes at the end of a heading:
// # Intro {#start .class}.
var headingAttributes = regexp.MustCompile(`\s*\{(?:[#.][^{}]*|-|[\w:-]+=[^{}]*)\}\s*$`)

// headingText is the text of a heading after its # marks: without the
// closing marks and the attributes.
func headingText(s string) string {
	s = strings.TrimSpace(strings.TrimRight(s, "# \r"))
	return strings.TrimSpace(strings.TrimRight(headingAttributes.ReplaceAllString(s, ""), "# "))
}

var imageLine = regexp.MustCompile(`^(?:!\[[^\]]*\]\([^)]*\)\s*)+$`)

// markup matches what starts a Markdown line but is no part of its text:
// heading marks, quotes, list markers and checkboxes.
var markup = regexp.MustCompile(`^\s*(?:#+|>+|[-*+]|\d+[.)])?\s*(?:\[[ xX]\]\s+)?`)

// sanitize turns a title into a file name that works on Android, Linux and
// Windows checkouts.
func sanitize(title string) string {
	var b strings.Builder
	for _, r := range title {
		switch {
		case strings.ContainsRune(`/\:*?"<>|#^[]`, r):
			b.WriteRune(' ')
		case unicode.IsControl(r):
		default:
			b.WriteRune(r)
		}
	}
	name := strings.Join(strings.Fields(b.String()), " ")
	name = strings.Trim(name, ". ")
	if len(name) > 80 {
		name = truncate(name, 80)
		name = strings.TrimSuffix(name, "…")
	}
	return name
}
