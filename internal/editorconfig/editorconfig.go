// Package editorconfig reads the properties .editorconfig files
// (https://editorconfig.org) give a file of a notebook.
package editorconfig

import (
	"bufio"
	"bytes"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
)

// FileName is the name of the files.
const FileName = ".editorconfig"

// Property is the value of a property and the file that set it, relative
// to the notebook root.
type Property struct {
	Value string
	From  string
}

// Properties returns the properties for the file rel in the notebook at
// root: those of the .editorconfig files from rel's folder up to the root,
// or to the first file with root = true, the closest file and the last
// section of a file winning. Names and the values of the standard
// properties are in lower case; properties set to "unset" are left out.
func Properties(root, rel string) map[string]Property {
	rel = strings.Trim(path.Clean("/"+filepath.ToSlash(rel)), "/")
	var files []string
	for dir := path.Dir(rel); ; dir = path.Dir(dir) {
		if dir == "." {
			dir = ""
		}
		f := path.Join(dir, FileName)
		data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(f)))
		if err == nil {
			files = append(files, f)
			if isRoot(data) {
				break
			}
		}
		if dir == "" {
			break
		}
	}
	props := map[string]Property{}
	// The farthest file first, so closer ones override it.
	for i := len(files) - 1; i >= 0; i-- {
		data, _ := os.ReadFile(filepath.Join(root, filepath.FromSlash(files[i])))
		dir := path.Dir(files[i])
		if dir == "." {
			dir = ""
		}
		for _, sec := range parse(data) {
			if !sec.matches(dir, rel) {
				continue
			}
			for _, kv := range sec.props {
				if kv[1] == "unset" {
					delete(props, kv[0])
				} else {
					props[kv[0]] = Property{kv[1], files[i]}
				}
			}
		}
	}
	return props
}

type section struct {
	glob  string
	props [][2]string
}

// matches tells whether the section of the file in dir applies to rel.
func (s section) matches(dir, rel string) bool {
	glob := s.glob
	if strings.Contains(glob, "/") {
		glob = strings.TrimPrefix(glob, "/")
	} else {
		glob = "**/" + glob
	}
	if dir != "" {
		if !strings.HasPrefix(rel, dir+"/") {
			return false
		}
		rel = rel[len(dir)+1:]
	}
	re, err := regexp.Compile("^" + globToRegexp(glob) + "$")
	return err == nil && re.MatchString(rel)
}

// isRoot tells whether the preamble of a file says root = true.
func isRoot(data []byte) bool {
	sc := bufio.NewScanner(bytes.NewReader(data))
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if strings.HasPrefix(line, "[") {
			return false
		}
		if k, v, ok := strings.Cut(line, "="); ok && strings.EqualFold(strings.TrimSpace(k), "root") {
			return strings.EqualFold(strings.TrimSpace(v), "true")
		}
	}
	return false
}

func parse(data []byte) []section {
	var secs []section
	sc := bufio.NewScanner(bytes.NewReader(data))
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" || line[0] == '#' || line[0] == ';' {
			continue
		}
		if line[0] == '[' {
			if end := strings.LastIndexByte(line, ']'); end > 0 {
				secs = append(secs, section{glob: line[1:end]})
			}
			continue
		}
		k, v, ok := strings.Cut(line, "=")
		if !ok || len(secs) == 0 {
			continue
		}
		k = strings.ToLower(strings.TrimSpace(k))
		v = strings.TrimSpace(v)
		switch k {
		case "indent_style", "indent_size", "tab_width", "end_of_line", "charset",
			"trim_trailing_whitespace", "insert_final_newline", "max_line_length":
			v = strings.ToLower(v)
		}
		secs[len(secs)-1].props = append(secs[len(secs)-1].props, [2]string{k, v})
	}
	return secs
}

var numRange = regexp.MustCompile(`^([+-]?\d+)\.\.([+-]?\d+)$`)

// globToRegexp translates an EditorConfig glob: * (not across /), **, ?,
// [seq], [!seq], {a,b} and {num1..num2}.
func globToRegexp(glob string) string {
	var b strings.Builder
	braces := 0
	for i := 0; i < len(glob); i++ {
		c := glob[i]
		switch c {
		case '\\':
			if i+1 < len(glob) {
				i++
				b.WriteString(regexp.QuoteMeta(glob[i : i+1]))
			}
		case '*':
			if i+1 < len(glob) && glob[i+1] == '*' {
				i++
				// **/ also matches no folder at all.
				if i+1 < len(glob) && glob[i+1] == '/' {
					i++
					b.WriteString(`(?:.*/)?`)
				} else {
					b.WriteString(`.*`)
				}
			} else {
				b.WriteString(`[^/]*`)
			}
		case '?':
			b.WriteString(`[^/]`)
		case '[':
			end := strings.IndexByte(glob[i+1:], ']')
			if end < 0 {
				b.WriteString(`\[`)
				continue
			}
			set := glob[i+1 : i+1+end]
			i += end + 1
			if strings.HasPrefix(set, "!") {
				set = "^" + set[1:]
			}
			b.WriteString("[" + strings.ReplaceAll(set, `\`, `\\`) + "]")
		case '{':
			end := strings.IndexByte(glob[i+1:], '}')
			if end >= 0 {
				if m := numRange.FindStringSubmatch(glob[i+1 : i+1+end]); m != nil {
					b.WriteString(numberRange(m[1], m[2]))
					i += end + 1
					continue
				}
			}
			if end < 0 || !strings.Contains(glob[i+1:i+1+end], ",") {
				b.WriteString(`\{`)
				continue
			}
			braces++
			b.WriteString(`(?:`)
		case '}':
			if braces > 0 {
				braces--
				b.WriteString(`)`)
			} else {
				b.WriteString(`\}`)
			}
		case ',':
			if braces > 0 {
				b.WriteString(`|`)
			} else {
				b.WriteString(`,`)
			}
		default:
			b.WriteString(regexp.QuoteMeta(string(c)))
		}
	}
	return b.String()
}

// numberRange matches the integers from a to b.
func numberRange(a, b string) string {
	lo, _ := strconv.Atoi(a)
	hi, _ := strconv.Atoi(b)
	if lo > hi {
		lo, hi = hi, lo
	}
	if hi-lo > 1000 {
		return `[+-]?\d+`
	}
	alts := make([]string, 0, hi-lo+1)
	for n := lo; n <= hi; n++ {
		alts = append(alts, regexp.QuoteMeta(strconv.Itoa(n)))
	}
	return `(?:` + strings.Join(alts, "|") + `)`
}
