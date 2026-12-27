// Package lint checks Markdown notes for mistakes the way markdownlint
// (https://github.com/DavidAnson/markdownlint) does, with its rule names
// and its configuration files, for the rules that matter for notes.
package lint

import (
	"fmt"
	"os"
	"path"
	"path/filepath"
	"strings"

	"gopkg.in/yaml.v3"
)

// FileNames are the configuration files looked for in each folder, the
// first one found winning: markdownlint-cli2's (under config:) and
// markdownlint's own.
var FileNames = []string{
	".markdownlint-cli2.jsonc",
	".markdownlint-cli2.yaml",
	".markdownlint.jsonc",
	".markdownlint.json",
	".markdownlint.yaml",
	".markdownlint.yml",
}

// Defaults are the rules notes are checked with when no configuration file
// chooses: the ones that find real mistakes, not matters of style.
const Defaults = `default: false
heading-increment: true
ul-style: true
list-indent: true
no-reversed-links: true
no-missing-space-atx: true
no-multiple-space-atx: true
no-duplicate-heading:
  siblings_only: true
no-space-in-emphasis: true
no-space-in-links: true
no-empty-links: true
reference-links-images: true
link-image-reference-definitions: true
table-column-count: true
`

// Config is a configuration file's settings, in their order: rule names,
// aliases or tags with true, false or an object of parameters, and
// default.
type Config struct {
	entries []entry
	// extends names another file the settings apply over.
	extends string
}

type entry struct {
	key   string
	value *yaml.Node
}

// Parse reads a configuration file: YAML, or JSON with comments.
func Parse(data []byte) (*Config, error) {
	var doc yaml.Node
	if err := yaml.Unmarshal(stripComments(data), &doc); err != nil {
		return nil, err
	}
	c := &Config{}
	if len(doc.Content) == 0 {
		return c, nil
	}
	m := doc.Content[0]
	if m.Kind != yaml.MappingNode {
		return nil, fmt.Errorf("not an object of rules")
	}
	for i := 0; i+1 < len(m.Content); i += 2 {
		k, v := m.Content[i].Value, m.Content[i+1]
		switch k {
		case "extends":
			c.extends = v.Value
		case "$schema":
		default:
			c.entries = append(c.entries, entry{k, v})
		}
	}
	return c, nil
}

// over is c applied over base: c's settings replace base's of the same
// key, as markdownlint merges an extended file.
func (c *Config) over(base *Config) *Config {
	out := &Config{}
	own := map[string]*yaml.Node{}
	for _, e := range c.entries {
		own[e.key] = e.value
	}
	for _, e := range base.entries {
		if v, ok := own[e.key]; ok {
			out.entries = append(out.entries, entry{e.key, v})
			delete(own, e.key)
		} else {
			out.entries = append(out.entries, e)
		}
	}
	for _, e := range c.entries {
		if _, ok := own[e.key]; ok {
			out.entries = append(out.entries, e)
		}
	}
	return out
}

// stripComments removes // and /* */ comments outside strings, for JSONC;
// YAML is left alone, as a YAML file has no such comments outside its
// strings, apart from URLs, which are in strings.
func stripComments(data []byte) []byte {
	s := strings.TrimSpace(string(data))
	if !strings.HasPrefix(s, "{") && !strings.HasPrefix(s, "/") {
		return data
	}
	var b strings.Builder
	inStr := false
	for i := 0; i < len(s); i++ {
		ch := s[i]
		switch {
		case inStr:
			b.WriteByte(ch)
			if ch == '\\' && i+1 < len(s) {
				i++
				b.WriteByte(s[i])
			} else if ch == '"' {
				inStr = false
			}
		case ch == '"':
			inStr = true
			b.WriteByte(ch)
		case ch == '/' && i+1 < len(s) && s[i+1] == '/':
			for i < len(s) && s[i] != '\n' {
				i++
			}
			b.WriteByte('\n')
		case ch == '/' && i+1 < len(s) && s[i+1] == '*':
			end := strings.Index(s[i+2:], "*/")
			if end < 0 {
				i = len(s)
			} else {
				i += end + 3
			}
			b.WriteByte(' ')
		default:
			b.WriteByte(ch)
		}
	}
	return []byte(b.String())
}

// Find returns the configuration for the note rel of the notebook at root:
// the file in its folder, else in the closest folder above that has one;
// the defaults when there is none. from is that file, or "".
func Find(root, rel string) (cfg *Config, from string, err error) {
	rel = strings.Trim(path.Clean("/"+filepath.ToSlash(rel)), "/")
	for dir := path.Dir(rel); ; dir = path.Dir(dir) {
		if dir == "." || dir == "/" {
			dir = ""
		}
		for _, name := range FileNames {
			f := path.Join(dir, name)
			if _, err := os.Stat(filepath.Join(root, filepath.FromSlash(f))); err == nil {
				c, err := load(root, f, 0)
				return c, f, err
			}
		}
		if dir == "" {
			break
		}
	}
	c, _ := Parse([]byte(Defaults))
	return c, "", nil
}

// load reads the file f (relative to root) with what it extends.
func load(root, f string, depth int) (*Config, error) {
	if depth > 8 {
		return nil, fmt.Errorf("%s: extends too deep", f)
	}
	data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(f)))
	if err != nil {
		return nil, err
	}
	c, err := Parse(data)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", f, err)
	}
	if strings.HasPrefix(path.Base(f), ".markdownlint-cli2.") {
		// The rules are under config:.
		inner := &Config{}
		for _, e := range c.entries {
			if e.key == "config" && e.value.Kind == yaml.MappingNode {
				for i := 0; i+1 < len(e.value.Content); i += 2 {
					k, v := e.value.Content[i].Value, e.value.Content[i+1]
					switch k {
					case "extends":
						inner.extends = v.Value
					case "$schema":
					default:
						inner.entries = append(inner.entries, entry{k, v})
					}
				}
			}
		}
		c = inner
	}
	if c.extends != "" {
		base := path.Clean(path.Join(path.Dir(f), filepath.ToSlash(c.extends)))
		if strings.HasPrefix(base, "../") || base == ".." || path.IsAbs(base) {
			// Only files in the notebook.
			return c, nil
		}
		b, err := load(root, base, depth+1)
		if err != nil {
			return nil, err
		}
		c = c.over(b)
	}
	return c, nil
}

// setting is a rule switched on or off, with its parameters.
type setting struct {
	on     bool
	params map[string]*yaml.Node
}

// resolve is which rules c switches on, by rule: default first, then the
// keys in their order, tags for all their rules.
func (c *Config) resolve() map[string]setting {
	def := true
	for _, e := range c.entries {
		if strings.EqualFold(e.key, "default") {
			def = truthy(e.value)
		}
	}
	out := map[string]setting{}
	for _, r := range rules {
		out[r.id] = setting{on: def}
	}
	for _, e := range c.entries {
		if strings.EqualFold(e.key, "default") {
			continue
		}
		s := setting{on: truthy(e.value)}
		if e.value.Kind == yaml.MappingNode {
			s.params = map[string]*yaml.Node{}
			for i := 0; i+1 < len(e.value.Content); i += 2 {
				s.params[e.value.Content[i].Value] = e.value.Content[i+1]
			}
		}
		for _, id := range ruleNames(e.key) {
			out[id] = s
		}
	}
	return out
}

// truthy is whether a setting's value switches its rule on: true, an
// object, or a severity like "error"; not false or "off".
func truthy(v *yaml.Node) bool {
	if v.Kind != yaml.ScalarNode {
		return true
	}
	switch strings.ToLower(v.Value) {
	case "false", "off", "0", "":
		return false
	}
	return true
}

// ruleNames are the rules a name means: a rule by its id or alias, or all
// rules with that tag.
func ruleNames(name string) []string {
	var ids []string
	for _, r := range rules {
		if strings.EqualFold(name, r.id) || strings.EqualFold(name, r.alias) {
			return []string{r.id}
		}
		for _, t := range r.tags {
			if strings.EqualFold(name, t) {
				ids = append(ids, r.id)
			}
		}
	}
	return ids
}
