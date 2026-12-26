package service

import (
	"bufio"
	"bytes"
	"os"
	"path"
	"path/filepath"
	"strings"

	"github.com/go-git/go-git/v5/plumbing/format/gitignore"
)

// ignores matches paths against the .gitignore files on the way down to
// them, and .git/info/exclude, as git does: ignored files are not
// committed, so they do not sync.
type ignores struct {
	root     string
	patterns []gitignore.Pattern
	read     map[string]bool
}

func newIgnores(root string) *ignores {
	ig := &ignores{root: root, read: map[string]bool{}}
	ig.add(filepath.Join(root, ".git", "info", "exclude"), nil)
	ig.enter("")
	return ig
}

// ignoresFor reads the .gitignore files from the root down to folder.
func ignoresFor(root, folder string) *ignores {
	ig := newIgnores(root)
	if folder == "" {
		return ig
	}
	parts := strings.Split(folder, "/")
	for i := range parts {
		ig.enter(path.Join(parts[:i+1]...))
	}
	return ig
}

// enter reads the .gitignore of the folder rel, once.
func (ig *ignores) enter(rel string) {
	if ig.read[rel] {
		return
	}
	ig.read[rel] = true
	var domain []string
	if rel != "" {
		domain = strings.Split(rel, "/")
	}
	ig.add(filepath.Join(ig.root, filepath.FromSlash(rel), ".gitignore"), domain)
}

func (ig *ignores) add(file string, domain []string) {
	data, err := os.ReadFile(file)
	if err != nil {
		return
	}
	lines := bufio.NewScanner(bytes.NewReader(data))
	for lines.Scan() {
		line := strings.TrimRight(lines.Text(), "\r")
		if strings.TrimSpace(line) == "" || strings.HasPrefix(line, "#") {
			continue
		}
		ig.patterns = append(ig.patterns, gitignore.ParsePattern(line, domain))
	}
}

// match tells whether rel, a file or with dir a folder, is ignored.
func (ig *ignores) match(rel string, dir bool) bool {
	if len(ig.patterns) == 0 || rel == "" {
		return false
	}
	return gitignore.NewMatcher(ig.patterns).Match(strings.Split(rel, "/"), dir)
}

// defaultGitignore is the .gitignore new notebooks start with: files that
// systems and editors leave next to notes.
const defaultGitignore = `# Files that systems and editors leave next to notes, which should not sync.
.DS_Store
Thumbs.db
desktop.ini
.directory
*.swp
*~
.~lock.*#
`
