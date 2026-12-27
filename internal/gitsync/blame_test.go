package gitsync

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// blameOf says for each line of file the subject of the commit that last
// changed it ("-" for none) and the path it had there when another one.
func (d *device) blameOf(file string) []string {
	d.t.Helper()
	res, err := d.repo.Blame(file, d.read(file))
	if err != nil {
		d.t.Fatal(err)
	}
	var out []string
	for _, r := range res.Runs {
		who := "-"
		if r.Commit >= 0 {
			who = res.Commits[r.Commit].Subject
		}
		if r.Path != "" {
			who += " @" + r.Path
		}
		for range r.Count {
			out = append(out, who)
		}
	}
	return out
}

func TestBlame(t *testing.T) {
	a, b := setup(t)
	body := "one\ntwo\nthree\nfour\nfive\nsix\n"
	a.write("n.md", body)
	a.commit("Wrote n", "n.md")
	a.write("n.md", strings.Replace(body, "three", "THREE", 1))
	a.commit("Third", "n.md")
	// Moved and edited at once.
	os.MkdirAll(filepath.Join(a.repo.Path, "sub"), 0o755)
	os.Remove(filepath.Join(a.repo.Path, "n.md"))
	a.write("sub/n.md", strings.Replace(body, "three", "THREE", 1)+"seven\n")
	a.commit("Moved", "n.md", "sub/n.md")
	a.sync()
	b.sync()

	// Both devices change other lines; the merge brings them together.
	a.write("sub/n.md", "one from a\ntwo\nTHREE\nfour\nfive\nsix\nseven\n")
	a.commit("Edit on a", "sub/n.md")
	b.write("sub/n.md", "one\ntwo\nTHREE\nfour\nfive\nsix from b\nseven\n")
	b.commit("Edit on b", "sub/n.md")
	b.sync()
	a.sync()
	// And one line not committed yet.
	a.write("sub/n.md", "one from a\ntwo\nTHREE\nfour\nfive here\nsix from b\nseven\n")

	got := a.blameOf("sub/n.md")
	want := []string{
		"Edit on a",
		"Wrote n @n.md",
		"Third @n.md",
		"Wrote n @n.md",
		"-",
		"Edit on b",
		"Moved",
	}
	if strings.Join(got, "|") != strings.Join(want, "|") {
		t.Errorf("blame\n%s\nwant\n%s", strings.Join(got, "\n"), strings.Join(want, "\n"))
	}

	// A file never committed is all new.
	a.write("new.md", "x\ny\n")
	if got := a.blameOf("new.md"); strings.Join(got, "|") != "-|-" {
		t.Errorf("new file %v", got)
	}
	// An empty file has no lines.
	a.write("empty.md", "")
	if got := a.blameOf("empty.md"); len(got) != 0 {
		t.Errorf("empty file %v", got)
	}
}

func TestSquash(t *testing.T) {
	a, b := setup(t)
	squash := func(d *device) SyncResult {
		t.Helper()
		res, err := d.repo.SyncWith(context.Background(), d.rem, Signature{Name: "Test"}, SyncOptions{Squash: true})
		if err != nil {
			t.Fatal(err)
		}
		return res
	}
	before := len(a.log(""))
	a.write("note.md", "first\n")
	a.commit("Updated note.md", "note.md")
	a.write("note.md", "second\n")
	a.commit("Updated note.md", "note.md")
	a.write("other.md", "changed\n")
	a.commit("Updated other.md", "other.md")
	squash(a)
	log := a.log("")
	if len(log) != before+1 {
		t.Fatalf("%d commits after squashing, want %d: %v", len(log), before+1, subjects(log))
	}
	if log[0].Subject != "Changes to note.md, other.md" || !strings.Contains(log[0].Body, "- Updated note.md (2 times)\n- Updated other.md") {
		t.Errorf("message %q\n%s", log[0].Subject, log[0].Body)
	}
	if a.repo.Ahead() != 0 {
		t.Error("not pushed")
	}
	b.sync()
	if b.read("note.md") != "second\n" || b.read("other.md") != "changed\n" {
		t.Error("b did not get the squashed changes")
	}

	// One commit alone stays as it is; so do commits the remote has, and
	// merges.
	b.write("other.md", "from b\n")
	b.commit("Edit on b", "other.md")
	b.sync()
	a.write("note.md", "third\n")
	a.commit("Edit on a 1", "note.md")
	a.write("note.md", "fourth\n")
	a.commit("Edit on a 2", "note.md")
	squash(a)
	log = a.log("")
	var sawB, sawSquash bool
	for _, c := range log[:4] {
		sawB = sawB || c.Subject == "Edit on b"
		sawSquash = sawSquash || c.Subject == "Changes to note.md"
		if c.Subject == "Edit on a 2" {
			t.Errorf("not squashed: %v", subjects(log[:4]))
		}
	}
	if !sawB || !sawSquash {
		t.Errorf("log %v", subjects(log[:4]))
	}
	if a.read("note.md") != "fourth\n" || a.read("other.md") != "from b\n" {
		t.Errorf("files %q %q", a.read("note.md"), a.read("other.md"))
	}

	// Changes that undo each other leave no commit.
	head := a.repo.HeadHash()
	a.write("note.md", "fifth\n")
	a.commit("Edit", "note.md")
	a.write("note.md", "fourth\n")
	a.commit("Undo", "note.md")
	squash(a)
	if a.repo.HeadHash() != head {
		t.Errorf("head %s, want %s: %v", a.repo.HeadHash(), head, subjects(a.log("")[:3]))
	}
}

func TestMergeWords(t *testing.T) {
	got := MergeWords("a\nb\nc\n", "a\nc\nd\n", "a\nb\nc\ne\n")
	if got != "a\nc\nd\ne\n" {
		t.Errorf("merged %q", got)
	}
	a, b := setup(t)
	a.write(WordsFile, "Githeft\n")
	a.commit("words", WordsFile)
	a.sync()
	b.sync()
	a.write(WordsFile, "Githeft\nObsidian\n")
	a.commit("words", WordsFile)
	b.write(WordsFile, "Githeft\nHunspell\n")
	b.commit("words", WordsFile)
	a.sync()
	if res := b.sync(); len(res.Conflicts) != 0 {
		t.Errorf("conflicts %v", res.Conflicts)
	}
	if got := b.read(WordsFile); got != "Githeft\nHunspell\nObsidian\n" {
		t.Errorf("words %q", got)
	}
}
