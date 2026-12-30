package service

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"sync"
	"time"
	"unicode"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
	"github.com/kvth/githeft/internal/spell"
)

var (
	spellLibs = map[string]*spell.Library{}
	spellMu   sync.Mutex
)

// dictionaries are the spell checking dictionaries of the device, in the
// data directory.
func (s *Service) dictionaries() *spell.Library {
	spellMu.Lock()
	defer spellMu.Unlock()
	l := spellLibs[s.dataDir]
	if l == nil {
		l = &spell.Library{Dir: filepath.Join(s.dataDir, "dictionaries")}
		spellLibs[s.dataDir] = l
	}
	return l
}

// spelling is how a note is checked: with which dictionaries, and the
// languages it wants that have none here.
type spelling struct {
	off     bool
	dicts   []*spell.Dict
	codes   []string
	missing []string
}

// spellingFor finds the languages of the note rel: lang: in its front
// matter (of text, or else of its file), else its folders' spelling
// languages, else defaults, else English.
func (s *Service) spellingFor(nb config.Notebook, rel, text string, defaults []string) spelling {
	var sp spelling
	var langs []string
	// The root's settings, then those of each folder down to the note's.
	dirs := []string{""}
	if p := parentDir(rel); p != "" {
		parts := strings.Split(p, "/")
		for i := range parts {
			dirs = append(dirs, strings.Join(parts[:i+1], "/"))
		}
	}
	for _, dir := range dirs {
		k := readSettingsDoc(nb.Path, dir).keys().Spelling
		if k.Check != nil {
			sp.off = !*k.Check
		}
		if len(k.Languages) > 0 {
			langs = k.Languages
		}
	}
	if lang := noteLang(nb.Path, rel, text); lang != "" {
		langs = []string{lang}
	}
	if len(langs) == 0 {
		langs = defaults
	}
	if len(langs) == 0 {
		langs = []string{"en"}
	}
	lib := s.dictionaries()
	for _, l := range langs {
		if spell.IsUnchecked(l) {
			continue
		}
		code := spell.Resolve(l)
		if code == "" {
			sp.missing = append(sp.missing, l)
			continue
		}
		if slices.Contains(sp.codes, code) || slices.Contains(sp.missing, code) {
			continue
		}
		d, err := lib.Get(code)
		if err != nil {
			sp.missing = append(sp.missing, code)
			continue
		}
		sp.dicts = append(sp.dicts, d)
		sp.codes = append(sp.codes, code)
	}
	return sp
}

// noteLang is the lang: of a note's front matter: of text when it has
// one, else of its file.
func noteLang(root, rel, text string) string {
	if !strings.HasPrefix(text, "---") && rel != "" {
		data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(rel)))
		if err != nil {
			return ""
		}
		text = string(data)
	}
	lang, _ := notes.Parse(text).Get("lang")
	return strings.Trim(strings.TrimSpace(lang), `"'`)
}

// ownWords reads the notebook's own words.
func ownWords(root string) map[string]bool {
	data, _ := os.ReadFile(filepath.Join(root, gitsync.WordsFile))
	words := map[string]bool{}
	for _, w := range gitsync.Words(string(data)) {
		words[w] = true
	}
	return words
}

// checker tells right words from wrong ones, remembering what it found.
type checker struct {
	dicts []*spell.Dict
	own   map[string]bool
	known map[string]bool
}

func (c *checker) right(w string) bool {
	if ok, done := c.known[w]; done {
		return ok
	}
	ok := c.check(w)
	c.known[w] = ok
	return ok
}

func (c *checker) check(w string) bool {
	plain := strings.ReplaceAll(w, "’", "'")
	if c.own[w] || c.own[plain] || c.own[strings.ToLower(w)] {
		return true
	}
	for _, d := range c.dicts {
		if d.Check(w) || (plain != w && d.Check(plain)) {
			return true
		}
	}
	// well-known: right when its parts are.
	if strings.Contains(w, "-") {
		for _, part := range strings.Split(w, "-") {
			if len([]rune(part)) > 1 && !c.check(part) {
				return false
			}
		}
		return true
	}
	return false
}

func (s *Service) CheckSpelling(ctx context.Context, req *connect.Request[v1.CheckSpellingRequest]) (*connect.Response[v1.CheckSpellingResponse], error) {
	m := req.Msg
	nb, _, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(m.Path, true)
	if err != nil {
		return nil, err
	}
	sp := s.spellingFor(nb, rel, m.Text, m.Languages)
	res := &v1.CheckSpellingResponse{Languages: sp.codes, Missing: sp.missing, Off: sp.off}
	if sp.off || len(sp.dicts) == 0 {
		return ok(res)
	}
	c := &checker{dicts: sp.dicts, own: ownWords(nb.Path), known: map[string]bool{}}
	for _, w := range spell.Words(m.Text) {
		if !c.right(w.Text) {
			res.Words = append(res.Words, &v1.Misspelling{Start: int32(w.Start), End: int32(w.End), Word: w.Text})
		}
	}
	return ok(res)
}

func (s *Service) SuggestSpelling(ctx context.Context, req *connect.Request[v1.SuggestSpellingRequest]) (*connect.Response[v1.SuggestSpellingResponse], error) {
	m := req.Msg
	nb, _, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	rel, err := cleanPath(m.Path, true)
	if err != nil {
		return nil, err
	}
	sp := s.spellingFor(nb, rel, m.Text, m.Languages)
	res := &v1.SuggestSpellingResponse{}
	const max = 8
	// All dictionaries' suggestions, the closest to the word first, and of
	// those as close, each dictionary's best first.
	type cand struct {
		word       string
		dist, rank int
	}
	var all []cand
	for _, d := range sp.dicts {
		for rank, w := range d.Suggest(m.Word, max) {
			all = append(all, cand{w, spell.Distance(m.Word, w), rank})
		}
	}
	slices.SortStableFunc(all, func(a, b cand) int {
		if a.dist != b.dist {
			return a.dist - b.dist
		}
		return a.rank - b.rank
	})
	for _, c := range all {
		if len(res.Suggestions) < max && !slices.Contains(res.Suggestions, c.word) {
			res.Suggestions = append(res.Suggestions, c.word)
		}
	}
	return ok(res)
}

func (s *Service) AddWord(ctx context.Context, req *connect.Request[v1.AddWordRequest]) (*connect.Response[v1.AddWordResponse], error) {
	m := req.Msg
	nb, b, err := s.writable(m.NotebookId)
	if err != nil {
		return nil, err
	}
	word := strings.TrimSpace(m.Word)
	if word == "" || strings.ContainsFunc(word, unicode.IsSpace) {
		return nil, invalid("%q is no word", m.Word)
	}
	b.settingsMu.Lock()
	defer b.settingsMu.Unlock()
	data, _ := os.ReadFile(filepath.Join(nb.Path, gitsync.WordsFile))
	words := gitsync.Words(string(data))
	has := slices.Contains(words, word)
	switch {
	case m.Remove && has:
		words = slices.DeleteFunc(words, func(w string) bool { return w == word })
	case !m.Remove && !has:
		words = append(words, word)
		slices.Sort(words)
	default:
		return ok(&v1.AddWordResponse{Words: words})
	}
	text := ""
	if len(words) > 0 {
		text = strings.Join(words, "\n") + "\n"
	}
	if err := writeFile(nb.Path, gitsync.WordsFile, []byte(text)); err != nil {
		return nil, err
	}
	msg := fmt.Sprintf("Added %q to the notebook's words", word)
	if m.Remove {
		msg = fmt.Sprintf("Took %q out of the notebook's words", word)
	}
	if err := b.repo.Commit(msg, signature(nb), gitsync.WordsFile); err != nil {
		return nil, err
	}
	return ok(&v1.AddWordResponse{Words: words})
}

func (s *Service) ListDictionaries(ctx context.Context, req *connect.Request[v1.ListDictionariesRequest]) (*connect.Response[v1.ListDictionariesResponse], error) {
	res := &v1.ListDictionariesResponse{}
	for _, d := range s.dictionaries().List() {
		res.Dictionaries = append(res.Dictionaries, dictionaryToProto(d))
	}
	return ok(res)
}

func dictionaryToProto(d spell.Info) *v1.Dictionary {
	return &v1.Dictionary{Code: d.Code, Name: d.Name, Installed: d.Installed, Bundled: d.Bundled, Size: d.Size}
}

func (s *Service) InstallDictionary(ctx context.Context, req *connect.Request[v1.InstallDictionaryRequest]) (*connect.Response[v1.Dictionary], error) {
	code := req.Msg.Code
	if _, known := spell.Catalog[code]; !known {
		return nil, invalid("no dictionary %q", code)
	}
	ctx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 5*time.Minute)
	defer cancel()
	lib := s.dictionaries()
	if err := lib.Install(ctx, code); err != nil {
		return nil, connect.NewError(connect.CodeUnavailable, fmt.Errorf("download the dictionary: %w", err))
	}
	for _, d := range lib.List() {
		if d.Code == code {
			return ok(dictionaryToProto(d))
		}
	}
	return nil, errors.New("the dictionary is not there after downloading it")
}

func (s *Service) RemoveDictionary(ctx context.Context, req *connect.Request[v1.RemoveDictionaryRequest]) (*connect.Response[v1.RemoveDictionaryResponse], error) {
	if err := s.dictionaries().Remove(req.Msg.Code); err != nil {
		return nil, invalid("%v", err)
	}
	return ok(&v1.RemoveDictionaryResponse{})
}
