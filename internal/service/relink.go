package service

import (
	"fmt"
	"io/fs"
	"net/url"
	"os"
	"path"
	"path/filepath"
	"strings"

	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/notes"
)

// How a link found its note or file.
type linkHow int

const (
	viaFolder linkHow = iota // a path from the linking note's folder
	viaRoot                  // a path from the notebook's root
	viaSlash                 // a path from the root written as /path
	viaName                  // a file name, in any folder
	viaTitle                 // a note's title
)

type linkTarget struct {
	rel, title string
}

// linkTargets are the notes and files links can point to.
type linkTargets struct {
	list   []linkTarget
	exists map[string]bool
	// Lower-case names without extension (notes only), file names and
	// titles, each to the paths that have them, in the order of list.
	stems, names, titles map[string][]string
	exts                 []string
}

// newTargets describes the notes all and the other files (paths relative to
// the root) for resolving links.
func newTargets(all []indexed, files []string, exts []string) *linkTargets {
	list := make([]linkTarget, 0, len(all)+len(files))
	for _, n := range all {
		list = append(list, linkTarget{n.rel, n.info.Title})
	}
	for _, f := range files {
		list = append(list, linkTarget{rel: f})
	}
	return targetsOf(list, exts)
}

func targetsOf(list []linkTarget, exts []string) *linkTargets {
	t := &linkTargets{
		list:   list,
		exists: make(map[string]bool, len(list)),
		stems:  map[string][]string{},
		names:  map[string][]string{},
		titles: map[string][]string{},
		exts:   exts,
	}
	for _, n := range list {
		t.exists[n.rel] = true
		base := strings.ToLower(path.Base(n.rel))
		t.names[base] = append(t.names[base], n.rel)
		if notes.IsNote(n.rel, exts) {
			stem := strings.TrimSuffix(base, path.Ext(base))
			t.stems[stem] = append(t.stems[stem], n.rel)
			title := strings.ToLower(n.title)
			t.titles[title] = append(t.titles[title], n.rel)
		}
	}
	return t
}

// moved returns the targets after the files in m (old path to new path)
// moved.
func (t *linkTargets) moved(m map[string]string) *linkTargets {
	list := make([]linkTarget, len(t.list))
	for i, n := range t.list {
		if to, ok := m[n.rel]; ok {
			n.rel = to
		}
		list[i] = n
	}
	return targetsOf(list, t.exts)
}

// resolve finds what a link in the note from points to, and how. target is a
// Markdown link href (relative to from's folder, URL-escaped) or the text of
// a [[wiki link]]: a path, a file name with or without extension or a title.
// Files in from's own folder win when names repeat.
func (t *linkTargets) resolve(from, target string) (string, linkHow) {
	target = strings.TrimSpace(target)
	if !notes.LocalLink(target) {
		return "", 0
	}
	if i := strings.IndexByte(target, '#'); i > 0 {
		target = target[:i]
	}
	if u, err := url.PathUnescape(target); err == nil {
		target = u
	}
	dir := path.Dir(from)
	type candidate struct {
		path string
		how  linkHow
	}
	var candidates []candidate
	if strings.HasPrefix(target, "/") {
		candidates = append(candidates, candidate{path.Clean(strings.TrimPrefix(target, "/")), viaSlash})
	} else {
		candidates = append(candidates, candidate{path.Join(dir, target), viaFolder}, candidate{path.Clean(target), viaRoot})
	}
	for _, c := range candidates {
		if t.exists[c.path] {
			return c.path, c.how
		}
		for _, ext := range t.exts {
			if t.exists[c.path+ext] {
				return c.path + ext, c.how
			}
		}
	}
	pick := func(paths []string) string {
		for _, p := range paths {
			if path.Dir(p) == dir {
				return p
			}
		}
		if len(paths) > 0 {
			return paths[0]
		}
		return ""
	}
	// [[Name]]: a note's name without extension, any file's name, then a
	// title.
	name := strings.ToLower(path.Base(target))
	if p := pick(t.stems[name]); p != "" {
		return p, viaName
	}
	if p := pick(t.names[name]); p != "" {
		return p, viaName
	}
	if p := pick(t.titles[strings.ToLower(target)]); p != "" {
		return p, viaTitle
	}
	return "", 0
}

// linkState is the notebook before files move, to tell afterwards where its
// links pointed.
type linkState struct {
	notes   []string
	targets *linkTargets
}

// linkState describes the notes and files of the notebook as they are.
func (b *book) linkState(nb config.Notebook) (*linkState, error) {
	all, err := b.index(nb)
	if err != nil {
		return nil, err
	}
	exts := extensions(nb)
	var files []string
	err = filepath.WalkDir(nb.Path, func(full string, d fs.DirEntry, err error) error {
		if err != nil {
			return nil
		}
		rel, _ := filepath.Rel(nb.Path, full)
		if rel == "." {
			return nil
		}
		if strings.HasPrefix(d.Name(), ".") {
			if d.IsDir() {
				return filepath.SkipDir
			}
			return nil
		}
		if d.Type().IsRegular() && !strings.HasSuffix(d.Name(), tmpSuffix) && !notes.IsNote(d.Name(), exts) {
			files = append(files, filepath.ToSlash(rel))
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	st := &linkState{targets: newTargets(all, files, exts)}
	for _, n := range all {
		st.notes = append(st.notes, n.rel)
	}
	return st, nil
}

// relink updates the links in the notes after the files in moved (old path
// to new path) moved: links to a moved file, and links by path in a moved
// note. Links by name or title stay while they still find their file. It
// returns the notes it changed, by their new paths.
func relink(root string, st *linkState, moved map[string]string) ([]string, error) {
	if len(moved) == 0 {
		return nil, nil
	}
	before, after := st.targets, st.targets.moved(moved)
	newPath := func(p string) string {
		if to, ok := moved[p]; ok {
			return to
		}
		return p
	}
	var changed []string
	for _, from := range st.notes {
		at := newPath(from)
		full := filepath.Join(root, filepath.FromSlash(at))
		data, err := os.ReadFile(full)
		if err != nil {
			continue
		}
		text, ok := notes.ReplaceLinks(string(data), func(l notes.Link) (string, bool) {
			written, frag := l.Target, ""
			if !l.Wiki {
				if !notes.LocalLink(written) {
					return "", false
				}
				if i := strings.IndexByte(written, '#'); i > 0 {
					written, frag = written[:i], written[i:]
				}
			}
			old, how := before.resolve(from, written)
			if old == "" {
				return "", false
			}
			to := newPath(old)
			if to == old && at == from {
				return "", false
			}
			if how == viaName || how == viaTitle || (l.Wiki && !strings.Contains(written, "/")) {
				// Still the same file by its name or title.
				if p, _ := after.resolve(at, written); p == to {
					return "", false
				}
			}
			unescaped := written
			if u, err := url.PathUnescape(written); err == nil {
				unescaped = u
			}
			if !strings.EqualFold(path.Ext(unescaped), path.Ext(old)) {
				to = strings.TrimSuffix(to, path.Ext(to))
			}
			if l.Wiki {
				return wikiTarget(after, at, written, how, to, newPath(old)), true
			}
			return hrefTarget(at, unescaped, how, to, l.Angle, unescaped != written) + frag, true
		})
		if !ok {
			continue
		}
		fi, err := os.Stat(full)
		if err != nil {
			return changed, err
		}
		if err := os.WriteFile(full, []byte(text), fi.Mode().Perm()); err != nil {
			return changed, err
		}
		changed = append(changed, at)
	}
	return changed, nil
}

// wikiTarget is what a [[wiki link]] written as written in the note at now
// says to point to target (to, without the extension when written had
// none): its name when that finds it, else its path the way written had it.
func wikiTarget(after *linkTargets, at, written string, how linkHow, to, target string) string {
	finds := func(s string) bool {
		p, _ := after.resolve(at, s)
		return p == target
	}
	if !strings.Contains(written, "/") {
		if name := path.Base(to); finds(name) {
			return name
		}
	}
	var p string
	switch how {
	case viaFolder:
		p = relPath(path.Dir(at), to)
	case viaSlash:
		p = "/" + to
	default:
		p = to
	}
	if finds(p) {
		return p
	}
	return "/" + to
}

// hrefTarget is the href of a Markdown link in the note at now to to,
// written the way the old one (unescaped) was: from the note's folder, from
// the root or as /path; escaped when it was, or when it has to be outside
// angle brackets.
func hrefTarget(at, unescaped string, how linkHow, to string, angle, escaped bool) string {
	var p string
	switch how {
	case viaSlash:
		p = "/" + to
	case viaRoot:
		p = to
	default:
		p = relPath(path.Dir(at), to)
		if strings.HasPrefix(unescaped, "./") && !strings.HasPrefix(p, "../") {
			p = "./" + p
		}
	}
	if !angle && (escaped || strings.ContainsAny(p, " \t<>")) {
		p = escapeHref(p)
	}
	return p
}

// escapeHref escapes what a Markdown link destination cannot hold, leaving
// letters of any script as they are.
func escapeHref(p string) string {
	var b strings.Builder
	for i := 0; i < len(p); i++ {
		switch c := p[i]; c {
		case ' ', '\t', '%', '<', '>', '(', ')', '#', '?', '[', ']':
			fmt.Fprintf(&b, "%%%02X", c)
		default:
			b.WriteByte(c)
		}
	}
	return b.String()
}

// relPath is the path to to from the folder dir ("." for the root).
func relPath(dir, to string) string {
	if dir == "." || dir == "" {
		return to
	}
	from := strings.Split(dir, "/")
	parts := strings.Split(to, "/")
	n := 0
	for n < len(from) && n < len(parts)-1 && from[n] == parts[n] {
		n++
	}
	return strings.Repeat("../", len(from)-n) + strings.Join(parts[n:], "/")
}

// relinkMessage adds the notes whose links changed to a commit message.
func relinkMessage(msg string, relinked []string) string {
	if len(relinked) == 0 {
		return msg
	}
	return msg + "\n\nUpdated links in " + strings.Join(relinked, ", ")
}
