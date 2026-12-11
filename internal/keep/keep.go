// Package keep reads the notes of a Google Keep export from Google Takeout:
// one .json file per note, next to the files the notes attach.
package keep

import (
	"encoding/json"
	"errors"
	"fmt"
	"net/url"
	"regexp"
	"strings"
	"time"
)

// Note is a Keep note.
type Note struct {
	Title string
	Text  string
	// Items of a list note; nil for a text note.
	Items       []Item
	Labels      []string
	Color       string
	Pinned      bool
	Archived    bool
	Trashed     bool
	Created     time.Time
	Edited      time.Time
	Attachments []string
	// Web links Keep found in the note.
	Links []Link
}

type Item struct {
	Text    string
	Checked bool
}

type Link struct {
	Title, URL string
}

// The colours of Keep, by the names the app uses.
var colors = map[string]string{
	"RED": "red", "ORANGE": "orange", "YELLOW": "yellow", "GREEN": "green",
	"TEAL": "teal", "BLUE": "blue", "CERULEAN": "darkblue", "PURPLE": "purple",
	"PINK": "pink", "BROWN": "brown", "GRAY": "gray", "GREY": "gray",
}

// ErrNotKeep says that a JSON file is no Keep note.
var ErrNotKeep = errors.New("not a Google Keep note")

type jsonNote struct {
	Color       string  `json:"color"`
	IsTrashed   *bool   `json:"isTrashed"`
	IsPinned    bool    `json:"isPinned"`
	IsArchived  bool    `json:"isArchived"`
	Title       string  `json:"title"`
	TextContent *string `json:"textContent"`
	Edited      int64   `json:"userEditedTimestampUsec"`
	Created     int64   `json:"createdTimestampUsec"`
	Labels      []struct {
		Name string `json:"name"`
	} `json:"labels"`
	ListContent []struct {
		Text      string `json:"text"`
		IsChecked bool   `json:"isChecked"`
	} `json:"listContent"`
	Attachments []struct {
		FilePath string `json:"filePath"`
	} `json:"attachments"`
	Annotations []struct {
		Title string `json:"title"`
		URL   string `json:"url"`
	} `json:"annotations"`
}

// Parse reads one note's .json file.
func Parse(data []byte) (Note, error) {
	var j jsonNote
	if err := json.Unmarshal(data, &j); err != nil {
		return Note{}, fmt.Errorf("%w: %v", ErrNotKeep, err)
	}
	if j.IsTrashed == nil || (j.Edited == 0 && j.Created == 0) {
		return Note{}, ErrNotKeep
	}
	n := Note{
		Title:    strings.TrimSpace(j.Title),
		Color:    colors[strings.ToUpper(j.Color)],
		Pinned:   j.IsPinned,
		Archived: j.IsArchived,
		Trashed:  *j.IsTrashed,
		Created:  time.UnixMicro(j.Created),
		Edited:   time.UnixMicro(j.Edited),
	}
	if j.Created == 0 {
		n.Created = n.Edited
	}
	if j.Edited == 0 {
		n.Edited = n.Created
	}
	if j.TextContent != nil {
		n.Text = strings.TrimSpace(strings.ReplaceAll(*j.TextContent, "\r\n", "\n"))
	}
	if j.ListContent != nil {
		n.Items = []Item{}
		for _, it := range j.ListContent {
			text := strings.Join(strings.Fields(it.Text), " ")
			n.Items = append(n.Items, Item{Text: text, Checked: it.IsChecked})
		}
	}
	for _, l := range j.Labels {
		if t := Tag(l.Name); t != "" {
			n.Labels = append(n.Labels, t)
		}
	}
	for _, a := range j.Attachments {
		if a.FilePath != "" {
			n.Attachments = append(n.Attachments, a.FilePath)
		}
	}
	for _, a := range j.Annotations {
		if a.URL != "" {
			n.Links = append(n.Links, Link{Title: strings.TrimSpace(a.Title), URL: a.URL})
		}
	}
	return n, nil
}

var notInTag = regexp.MustCompile(`[\s,#\[\]{}]+`)

// Tag turns a Keep label into a tag: spaces and what else a tag cannot hold
// become _.
func Tag(label string) string {
	return strings.Trim(notInTag.ReplaceAllString(strings.TrimSpace(label), "_"), "_/")
}

// Body is the note as Markdown: the title as heading, the text or the
// checklist, the attachments (their links in the notebook given by
// attachments, in order; "" leaves one out) and the web links not already
// in the text.
func (n Note) Body(attachments []string) string {
	var parts []string
	if n.Title != "" {
		parts = append(parts, "# "+n.Title)
	}
	if n.Text != "" {
		parts = append(parts, n.Text)
	}
	if n.Items != nil {
		var list strings.Builder
		for _, it := range n.Items {
			mark := " "
			if it.Checked {
				mark = "x"
			}
			fmt.Fprintf(&list, "- [%s] %s\n", mark, it.Text)
		}
		parts = append(parts, strings.TrimSuffix(list.String(), "\n"))
	}
	for _, a := range attachments {
		if a == "" {
			continue
		}
		link := "./" + (&url.URL{Path: a}).EscapedPath()
		if isImage(a) {
			parts = append(parts, fmt.Sprintf("![Image](%s)", link))
		} else {
			parts = append(parts, fmt.Sprintf("[%s](%s)", a, link))
		}
	}
	var links []string
	for _, l := range n.Links {
		if strings.Contains(n.Text, l.URL) {
			continue
		}
		if l.Title != "" {
			links = append(links, fmt.Sprintf("- [%s](%s)", strings.ReplaceAll(l.Title, "]", ""), l.URL))
		} else {
			links = append(links, "- <"+l.URL+">")
		}
	}
	if len(links) > 0 {
		parts = append(parts, strings.Join(links, "\n"))
	}
	if len(parts) == 0 {
		return ""
	}
	return strings.Join(parts, "\n\n") + "\n"
}

func isImage(name string) bool {
	name = strings.ToLower(name)
	for _, ext := range []string{".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".heic", ".avif"} {
		if strings.HasSuffix(name, ext) {
			return true
		}
	}
	return false
}
