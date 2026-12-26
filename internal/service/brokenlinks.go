package service

import (
	"context"
	"fmt"
	"net/url"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"
	"unicode/utf8"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/notes"
)

func (s *Service) GetBrokenLinks(ctx context.Context, req *connect.Request[v1.GetBrokenLinksRequest]) (*connect.Response[v1.GetBrokenLinksResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	only := ""
	if m.Path != "" {
		if only, err = cleanPath(m.Path, false); err != nil {
			return nil, err
		}
	}
	st, err := b.linkState(nb)
	if err != nil {
		return nil, err
	}
	check := st.notes
	if only != "" {
		check = []string{only}
	}
	sort.Strings(check)
	c := &linkChecker{root: nb.Path, targets: st.targets, anchors: map[string]map[string]bool{}}
	res := &v1.GetBrokenLinksResponse{}
	for _, rel := range check {
		var text string
		if rel == only && m.Text != nil {
			text = *m.Text
			c.anchors[rel] = notes.Anchors(text)
		} else {
			data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
			if err != nil {
				continue
			}
			text = string(data)
		}
		res.Links = append(res.Links, c.check(rel, text)...)
	}
	return ok(res)
}

// linkChecker finds the links of notes that find nothing.
type linkChecker struct {
	root    string
	targets *linkTargets
	// The anchors of the notes read so far, by path.
	anchors map[string]map[string]bool
}

func (c *linkChecker) check(from, text string) []*v1.BrokenLink {
	var broken []*v1.BrokenLink
	var lines []string
	for _, l := range notes.FindLinks(text) {
		reason := c.reason(from, text, l)
		if reason == "" {
			continue
		}
		if lines == nil {
			lines = strings.Split(text, "\n")
		}
		line := lines[l.Line]
		broken = append(broken, &v1.BrokenLink{
			Path:     from,
			Line:     int32(l.Line),
			Start:    int32(utf16Len(line[:l.Start])),
			End:      int32(utf16Len(line[:l.End])),
			Target:   line[l.Start:l.End],
			Reason:   reason,
			LineText: strings.TrimRight(line, "\r"),
		})
	}
	return broken
}

// reason tells what is wrong with a link in the note from, or "" when it
// finds what it points to.
func (c *linkChecker) reason(from, text string, l notes.LinkAt) string {
	target := l.Target
	if !l.Wiki {
		if i := strings.IndexByte(target, '#'); i >= 0 {
			target = target[:i]
		}
		if strings.Contains(target, ":") && !strings.HasPrefix(target, "/") {
			return "" // https:, mailto: and other schemes
		}
		if i := strings.IndexByte(target, '?'); i >= 0 {
			target = target[:i]
		}
	}
	to := from
	if target != "" {
		to, _ = c.targets.resolve(from, target)
		if to == "" {
			if !l.Wiki && c.onDisk(from, target) {
				return "" // a folder, or a hidden file
			}
			name := target
			if u, err := url.PathUnescape(name); err == nil && !l.Wiki {
				name = u
			}
			return fmt.Sprintf("No note or file %q", name)
		}
	}
	if l.Fragment == "" || !c.targets.isNote(to) {
		return ""
	}
	anchors := c.anchors[to]
	if anchors == nil {
		if to == from {
			anchors = notes.Anchors(text)
		} else {
			data, err := os.ReadFile(filepath.Join(c.root, filepath.FromSlash(to)))
			if err != nil {
				return ""
			}
			anchors = notes.Anchors(string(data))
		}
		c.anchors[to] = anchors
	}
	if notes.HasAnchor(anchors, l.Fragment) {
		return ""
	}
	if strings.HasPrefix(l.Fragment, "^") {
		return fmt.Sprintf("No block %s in %s", l.Fragment, path.Base(to))
	}
	if to == from {
		return fmt.Sprintf("No heading %q in this note", unescape(l.Fragment))
	}
	return fmt.Sprintf("No heading %q in %s", unescape(l.Fragment), path.Base(to))
}

// onDisk tells whether a Markdown link's target is there although it is
// no note or file links find, like a folder.
func (c *linkChecker) onDisk(from, target string) bool {
	if u, err := url.PathUnescape(target); err == nil {
		target = u
	}
	var candidates []string
	if strings.HasPrefix(target, "/") {
		candidates = []string{strings.TrimPrefix(target, "/")}
	} else {
		candidates = []string{path.Join(path.Dir(from), target), target}
	}
	for _, p := range candidates {
		rel, err := cleanPath(strings.TrimSuffix(p, "/"), true)
		if err != nil {
			continue
		}
		if _, err := os.Stat(filepath.Join(c.root, filepath.FromSlash(rel))); err == nil {
			return true
		}
	}
	return false
}

func (t *linkTargets) isNote(rel string) bool { return t.exists[rel] && notes.IsNote(rel, t.exts) }

func unescape(s string) string {
	if u, err := url.PathUnescape(s); err == nil {
		return u
	}
	return s
}

// utf16Len counts what s takes in UTF-16, as the app counts.
func utf16Len(s string) int {
	n := 0
	for len(s) > 0 {
		r, size := utf8.DecodeRuneInString(s)
		s = s[size:]
		if r >= 0x10000 {
			n += 2
		} else {
			n++
		}
	}
	return n
}

func (s *Service) ListLinkTargets(ctx context.Context, req *connect.Request[v1.ListLinkTargetsRequest]) (*connect.Response[v1.ListLinkTargetsResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	st, err := b.linkState(nb)
	if err != nil {
		return nil, err
	}
	res := &v1.ListLinkTargetsResponse{}
	for _, t := range st.targets.list {
		note := notes.IsNote(t.rel, st.targets.exts)
		res.Targets = append(res.Targets, &v1.LinkTarget{Path: t.rel, Title: t.title, Note: note})
	}
	sort.Slice(res.Targets, func(i, j int) bool { return res.Targets[i].Path < res.Targets[j].Path })
	return ok(res)
}
