package spell

import (
	"compress/gzip"
	"context"
	"embed"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"sync"
	"time"
)

// The dictionaries come from github.com/wooorm/dictionaries, all in
// UTF-8, each under its own license; English (US) comes with the app.
const sourceURL = "https://raw.githubusercontent.com/wooorm/dictionaries/main/dictionaries/"

//go:embed dicts
var bundled embed.FS

// bundledCode is the dictionary the app comes with.
const bundledCode = "en"

// maxDownload keeps a broken download from filling the device.
const maxDownload = 64 << 20

// ErrNotInstalled is returned for a dictionary that is not on the device.
var ErrNotInstalled = errors.New("the dictionary is not installed")

// Catalog names the dictionaries there are, by code.
var Catalog = map[string]string{
	"bg": "Bulgarian", "br": "Breton", "ca": "Catalan", "ca-valencia": "Catalan (Valencian)", "cs": "Czech",
	"cy": "Welsh", "da": "Danish", "de": "German (Germany)", "de-AT": "German (Austria)", "de-CH": "German (Switzerland)",
	"el": "Greek", "el-polyton": "Greek (polytonic)", "en": "English (US)", "en-AU": "English (Australia)",
	"en-CA": "English (Canada)", "en-GB": "English (UK)", "en-ZA": "English (South Africa)", "eo": "Esperanto",
	"es": "Spanish (Spain)", "es-AR": "Spanish (Argentina)", "es-BO": "Spanish (Bolivia)", "es-CL": "Spanish (Chile)",
	"es-CO": "Spanish (Colombia)", "es-CR": "Spanish (Costa Rica)", "es-CU": "Spanish (Cuba)",
	"es-DO": "Spanish (Dominican Republic)", "es-EC": "Spanish (Ecuador)", "es-GT": "Spanish (Guatemala)",
	"es-HN": "Spanish (Honduras)", "es-MX": "Spanish (Mexico)", "es-NI": "Spanish (Nicaragua)",
	"es-PA": "Spanish (Panama)", "es-PE": "Spanish (Peru)", "es-PH": "Spanish (Philippines)",
	"es-PR": "Spanish (Puerto Rico)", "es-PY": "Spanish (Paraguay)", "es-SV": "Spanish (El Salvador)",
	"es-US": "Spanish (US)", "es-UY": "Spanish (Uruguay)", "es-VE": "Spanish (Venezuela)", "et": "Estonian",
	"eu": "Basque", "fa": "Persian", "fo": "Faroese", "fr": "French", "fur": "Friulian", "fy": "Frisian",
	"ga": "Irish", "gd": "Scottish Gaelic", "gl": "Galician", "he": "Hebrew", "hr": "Croatian", "hu": "Hungarian",
	"hy": "Armenian (Eastern)", "hyw": "Armenian (Western)", "ia": "Interlingua", "ie": "Interlingue",
	"is": "Icelandic", "it": "Italian", "ka": "Georgian", "ko": "Korean", "la": "Latin", "lb": "Luxembourgish",
	"lt": "Lithuanian", "ltg": "Latgalian", "lv": "Latvian", "mk": "Macedonian", "mn": "Mongolian",
	"nb": "Norwegian (Bokmål)", "nds": "Low German", "ne": "Nepali", "nl": "Dutch", "nn": "Norwegian (Nynorsk)",
	"oc": "Occitan", "pl": "Polish", "pt": "Portuguese (Brazil)", "pt-PT": "Portuguese (Portugal)",
	"ro": "Romanian", "ru": "Russian", "rw": "Kinyarwanda", "sk": "Slovak", "sl": "Slovenian", "sr": "Serbian",
	"sr-Latn": "Serbian (Latin)", "sv": "Swedish", "sv-FI": "Swedish (Finland)", "tk": "Turkmen",
	"tlh": "Klingon", "tlh-Latn": "Klingon (Latin)", "tr": "Turkish", "uk": "Ukrainian", "vi": "Vietnamese",
}

// Unchecked names the languages there is no dictionary for because
// spelling is not checked in them: Japanese puts no spaces between its
// words, which Hunspell needs. Notes in them are left alone, with no
// warning about a missing dictionary.
var Unchecked = map[string]string{"ja": "Japanese"}

// Resolve finds the dictionary for a language tag like de-DE, en_US or
// pt-br: the one of that name, else that of the language alone; "" if
// there is none.
func Resolve(lang string) string { return resolve(Catalog, lang) }

// IsUnchecked tells whether lang, like ja-JP, is one of Unchecked.
func IsUnchecked(lang string) bool { return resolve(Unchecked, lang) != "" }

func resolve(codes map[string]string, lang string) string {
	lang = strings.TrimSpace(strings.ReplaceAll(lang, "_", "-"))
	if lang == "" {
		return ""
	}
	for code := range codes {
		if strings.EqualFold(code, lang) {
			return code
		}
	}
	short, _, _ := strings.Cut(lang, "-")
	for code := range codes {
		if strings.EqualFold(code, short) {
			return code
		}
	}
	return ""
}

// Library holds the dictionaries of the device: the one that comes with
// the app and those downloaded into Dir, loaded when first needed.
type Library struct {
	Dir    string
	Client *http.Client
	// Source is where dictionaries are downloaded from, code/index.aff and
	// so on; empty for github.com/wooorm/dictionaries.
	Source string

	mu     sync.Mutex
	loaded map[string]*Dict
}

// Info describes a dictionary of the catalog.
type Info struct {
	Code, Name         string
	Installed, Bundled bool
	// Bytes on the device, for installed ones.
	Size int64
}

// List describes every dictionary there is, the installed ones first.
func (l *Library) List() []Info {
	var out []Info
	for code, name := range Catalog {
		i := Info{Code: code, Name: name, Bundled: code == bundledCode}
		i.Installed = i.Bundled
		for _, f := range []string{"index.aff", "index.dic"} {
			if fi, err := os.Stat(filepath.Join(l.Dir, code, f)); err == nil {
				i.Installed, i.Size = true, i.Size+fi.Size()
			}
		}
		out = append(out, i)
	}
	slices.SortFunc(out, func(a, b Info) int {
		if a.Installed != b.Installed {
			if a.Installed {
				return -1
			}
			return 1
		}
		return strings.Compare(a.Name, b.Name)
	})
	return out
}

// Get loads a dictionary, or returns it loaded before.
func (l *Library) Get(code string) (*Dict, error) {
	l.mu.Lock()
	defer l.mu.Unlock()
	if d := l.loaded[code]; d != nil {
		return d, nil
	}
	aff, dic, err := l.open(code)
	if err != nil {
		return nil, err
	}
	defer aff.Close()
	defer dic.Close()
	d, err := Load(aff, dic)
	if err != nil {
		return nil, fmt.Errorf("dictionary %s: %w", code, err)
	}
	if l.loaded == nil {
		l.loaded = map[string]*Dict{}
	}
	l.loaded[code] = d
	return d, nil
}

func (l *Library) open(code string) (aff, dic io.ReadCloser, err error) {
	if _, ok := Catalog[code]; !ok {
		return nil, nil, fmt.Errorf("no dictionary %q", code)
	}
	dir := filepath.Join(l.Dir, code)
	if a, err := os.Open(filepath.Join(dir, "index.aff")); err == nil {
		d, err := os.Open(filepath.Join(dir, "index.dic"))
		if err == nil {
			return a, d, nil
		}
		a.Close()
	}
	if code != bundledCode {
		return nil, nil, ErrNotInstalled
	}
	return gunzip("dicts/en.aff.gz"), gunzip("dicts/en.dic.gz"), nil
}

type gzReader struct {
	*gzip.Reader
	f io.Closer
}

func (g gzReader) Close() error { g.Reader.Close(); return g.f.Close() }

func gunzip(name string) io.ReadCloser {
	f, err := bundled.Open(name)
	if err != nil {
		panic(err)
	}
	r, err := gzip.NewReader(f)
	if err != nil {
		panic(err)
	}
	return gzReader{r, f}
}

// Install downloads a dictionary into Dir.
func (l *Library) Install(ctx context.Context, code string) error {
	if _, ok := Catalog[code]; !ok {
		return fmt.Errorf("no dictionary %q", code)
	}
	client := l.Client
	if client == nil {
		client = &http.Client{Timeout: 5 * time.Minute}
	}
	tmp, err := os.MkdirTemp(l.Dir, "."+code+"-")
	if err != nil {
		if err := os.MkdirAll(l.Dir, 0o755); err != nil {
			return err
		}
		if tmp, err = os.MkdirTemp(l.Dir, "."+code+"-"); err != nil {
			return err
		}
	}
	defer os.RemoveAll(tmp)
	source := l.Source
	if source == "" {
		source = sourceURL
	}
	for _, f := range []string{"index.aff", "index.dic", "license"} {
		if err := download(ctx, client, source+code+"/"+f, filepath.Join(tmp, f)); err != nil {
			if f == "license" {
				continue
			}
			return fmt.Errorf("download %s: %w", f, err)
		}
	}
	// It has to load.
	aff, _ := os.Open(filepath.Join(tmp, "index.aff"))
	dic, _ := os.Open(filepath.Join(tmp, "index.dic"))
	d, err := Load(aff, dic)
	aff.Close()
	dic.Close()
	if err != nil {
		return err
	}
	dir := filepath.Join(l.Dir, code)
	os.RemoveAll(dir)
	if err := os.Rename(tmp, dir); err != nil {
		return err
	}
	l.mu.Lock()
	if l.loaded == nil {
		l.loaded = map[string]*Dict{}
	}
	l.loaded[code] = d
	l.mu.Unlock()
	return nil
}

func download(ctx context.Context, client *http.Client, url, to string) error {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return err
	}
	res, err := client.Do(req)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK {
		return fmt.Errorf("%s: %s", url, res.Status)
	}
	f, err := os.Create(to)
	if err != nil {
		return err
	}
	n, err := io.Copy(f, io.LimitReader(res.Body, maxDownload+1))
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err == nil && n > maxDownload {
		err = errors.New("the file is too large")
	}
	return err
}

// Remove deletes a downloaded dictionary.
func (l *Library) Remove(code string) error {
	if _, ok := Catalog[code]; !ok {
		return fmt.Errorf("no dictionary %q", code)
	}
	l.mu.Lock()
	delete(l.loaded, code)
	l.mu.Unlock()
	return os.RemoveAll(filepath.Join(l.Dir, code))
}
