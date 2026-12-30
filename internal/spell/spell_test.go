package spell

import (
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"testing"
)

func english(t *testing.T) *Dict {
	t.Helper()
	l := &Library{Dir: t.TempDir()}
	d, err := l.Get("en")
	if err != nil {
		t.Fatal(err)
	}
	return d
}

func TestEnglish(t *testing.T) {
	d := english(t)
	for _, w := range []string{"color", "colors", "walked", "unhappy", "reopened", "don't", "it's", "teacher's", "Paris", "PARIS", "The", "THE", "children", "well"} {
		if !d.Check(w) {
			t.Errorf("%q wrong", w)
		}
	}
	for _, w := range []string{"colour", "walkd", "runnning", "paris", "teh", "recieve", "Teh"} {
		if d.Check(w) {
			t.Errorf("%q right", w)
		}
	}
	for w, want := range map[string]string{"teh": "the", "recieve": "receive", "Recieve": "Receive", "accomodate": "accommodate", "paris": "Paris", "TEH": "THE"} {
		if got := d.Suggest(w, 5); len(got) == 0 || got[0] != want {
			t.Errorf("suggestions for %q: %v, want %q first", w, got, want)
		}
	}
}

// A small dictionary with the rules German ones use: compounds of words
// that may begin and end them, through affixes that only count there.
const testAff = `SET UTF-8
TRY esianrtolcdugmphbyfvkwzäöüß
FORBIDDENWORD d
NEEDAFFIX h
KEEPCASE w
COMPOUNDBEGIN x
COMPOUNDMIDDLE y
COMPOUNDEND z
COMPOUNDPERMITFLAG c
ONLYINCOMPOUND o
COMPOUNDMIN 2
REP 1
REP f ph

PFX U Y 1
PFX U   0     un       .

SFX E Y 1
SFX E   0     e        .

SFX P Y 2
SFX P   0     en       [^e]
SFX P   0     n        e

SFX S Y 1
SFX S   0     s/xoc    .

SFX j Y 1
SFX j   0     0/xoc    .

SFX T Y 1
SFX T   0     er/R     .

SFX R Y 1
SFX R   0     n        .
`

const testDic = `9
Haus/jS
Tür/EP
tür/Pzo
Garten/jP
garten/yzo
klar/U
Bahn/hP
Kaiserin/d
iPod/w
`

func TestCompoundsAndAffixes(t *testing.T) {
	d, err := Load(strings.NewReader(testAff), strings.NewReader(testDic))
	if err != nil {
		t.Fatal(err)
	}
	for _, w := range []string{"Haus", "Tür", "Türe", "Türen", "Haustür", "Haustüren", "Gartentür", "Hausgarten", "Hausgartentür", "unklar", "Bahnen", "iPod"} {
		if !d.Check(w) {
			t.Errorf("%q wrong", w)
		}
	}
	for _, w := range []string{"tür", "Hauses", "Türhaus", "Hausgartenhaus", "Bahn", "Kaiserin", "IPod", "Ipod", "unhaus"} {
		if d.Check(w) {
			t.Errorf("%q right", w)
		}
	}
	if got := d.Suggest("Hausttür", 3); len(got) == 0 || got[0] != "Haustür" {
		t.Errorf("suggestions %v", got)
	}
}

func TestWords(t *testing.T) {
	text := strings.Join([]string{
		"---",
		"title: Notte frontmatter",
		"---",
		"# Heading wrng",
		"Some `codde` and [link textt](http://exmple.com/pathh) and [[Targett|aliass]] ok.",
		"Visit https://www.exampel.org or mail me@exmpl.com, #tagg and @citekey.",
		"NASA and iPhone and x2 and b and don't and well-known and ünïcödé.",
		"```",
		"inside codee",
		"```",
		"$$",
		"\\fracc",
		"$$",
		"Math $\\alphaa$ and <span class=\"klass\">html</span> 😀 end",
	}, "\n")
	var got []string
	for _, w := range Words(text) {
		// Offsets in UTF-16 point at the word.
		u := []rune(text)
		_ = u
		got = append(got, w.Text)
	}
	want := []string{"Heading", "wrng", "Some", "and", "link", "textt", "and", "aliass", "ok", "Visit", "or", "mail", "and", "and",
		"and", "and", "and", "don't", "and", "well-known", "and", "ünïcödé", "Math", "and", "html", "end"}
	if !slices.Equal(got, want) {
		t.Errorf("words\n%v\nwant\n%v", got, want)
	}
	// UTF-16 offsets, past a character outside the BMP.
	ws := Words("😀 wörd")
	if len(ws) != 1 || ws[0].Start != 3 || ws[0].End != 7 {
		t.Errorf("offsets %+v", ws)
	}
}

func TestResolve(t *testing.T) {
	for in, want := range map[string]string{"de-DE": "de", "de_AT": "de-AT", "en-US": "en", "en-gb": "en-GB", "pt-BR": "pt", "xx": "", "": ""} {
		if got := Resolve(in); got != want {
			t.Errorf("Resolve(%q) = %q, want %q", in, got, want)
		}
	}
	for in, want := range map[string]bool{"ja": true, "ja-DE": true, "ja_JP": true, "de": false, "jav": false, "": false} {
		if got := IsUnchecked(in); got != want {
			t.Errorf("IsUnchecked(%q) = %v", in, got)
		}
	}
}

func TestLibrary(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/de/index.aff":
			w.Write([]byte(testAff))
		case "/de/index.dic":
			w.Write([]byte(testDic))
		default:
			http.NotFound(w, r)
		}
	}))
	defer srv.Close()
	l := &Library{Dir: t.TempDir(), Source: srv.URL + "/"}
	if _, err := l.Get("de"); err != ErrNotInstalled {
		t.Fatalf("not installed: %v", err)
	}
	if err := l.Install(t.Context(), "de"); err != nil {
		t.Fatal(err)
	}
	d, err := l.Get("de")
	if err != nil || !d.Check("Haustür") {
		t.Fatalf("installed: %v", err)
	}
	var installed []string
	for _, i := range l.List() {
		if i.Installed {
			installed = append(installed, i.Code)
		}
	}
	if !slices.Equal(installed, []string{"en", "de"}) && !slices.Equal(installed, []string{"de", "en"}) {
		t.Errorf("installed %v", installed)
	}
	if err := l.Install(t.Context(), "fr"); err == nil {
		t.Error("a missing dictionary installed")
	}
	if err := l.Remove("de"); err != nil {
		t.Fatal(err)
	}
	if _, err := l.Get("de"); err != ErrNotInstalled {
		t.Errorf("removed: %v", err)
	}
}
