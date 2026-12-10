package hosting

import "testing"

func TestWebOf(t *testing.T) {
	const hash = "0123456789abcdef0123456789abcdef01234567"
	for _, c := range []struct {
		remote, url, name, commit, file string
	}{
		{"git@github.com:me/notes.git", "https://github.com/me/notes", "GitHub",
			"https://github.com/me/notes/commit/" + hash, "https://github.com/me/notes/blob/" + hash + "/a%20b/c.md"},
		{"https://me:token@github.com/me/notes", "https://github.com/me/notes", "GitHub", "", ""},
		{"ssh://git@ssh.github.com:443/me/notes.git", "https://github.com/me/notes", "GitHub", "", ""},
		{"https://gitlab.com/group/sub/notes.git", "https://gitlab.com/group/sub/notes", "GitLab",
			"https://gitlab.com/group/sub/notes/-/commit/" + hash, "https://gitlab.com/group/sub/notes/-/blob/" + hash + "/a%20b/c.md"},
		{"git@gitlab.example.org:me/notes.git", "https://gitlab.example.org/me/notes", "gitlab.example.org", "", ""},
		{"ssh://git@codeberg.org/me/notes.git", "https://codeberg.org/me/notes", "Codeberg",
			"https://codeberg.org/me/notes/commit/" + hash, "https://codeberg.org/me/notes/src/commit/" + hash + "/a%20b/c.md"},
		{"http://gitea.lan:3000/me/notes.git", "http://gitea.lan:3000/me/notes", "gitea.lan:3000", "", ""},
		{"git@bitbucket.org:me/notes.git", "https://bitbucket.org/me/notes", "Bitbucket",
			"https://bitbucket.org/me/notes/commits/" + hash, "https://bitbucket.org/me/notes/src/" + hash + "/a%20b/c.md"},
		{"https://git.sr.ht/~me/notes", "https://git.sr.ht/~me/notes", "SourceHut",
			"https://git.sr.ht/~me/notes/commit/" + hash, "https://git.sr.ht/~me/notes/tree/" + hash + "/item/a%20b/c.md"},
		{"git@git.example.org:me/notes.git", "", "", "", ""},
		{"file:///srv/git/notes.git", "", "", "", ""},
		{"/srv/git/notes.git", "", "", "", ""},
	} {
		w, ok := WebOf(c.remote)
		if ok != (c.url != "") || w.URL != c.url || w.Name != c.name {
			t.Errorf("WebOf(%q) = %+v, %v; want %s (%s)", c.remote, w, ok, c.url, c.name)
			continue
		}
		if c.commit != "" && w.Commit(hash) != c.commit {
			t.Errorf("%s: commit %s, want %s", c.remote, w.Commit(hash), c.commit)
		}
		if c.file != "" && w.File(hash, "a b/c.md") != c.file {
			t.Errorf("%s: file %s, want %s", c.remote, w.File(hash, "a b/c.md"), c.file)
		}
	}
	w, _ := WebOf("git@codeberg.org:me/notes.git")
	if got := w.File("main", "x.md"); got != "https://codeberg.org/me/notes/src/branch/main/x.md" {
		t.Errorf("branch file %s", got)
	}
}
