package hosting

import (
	"net/url"
	"path"
	"regexp"
	"strings"
)

// Web is a repository's web site on its git host, to link to commits and
// files there.
type Web struct {
	// URL is the repository's page, like https://github.com/user/notes.
	URL string
	// Name is what to call the host: GitHub, GitLab, Codeberg, … or its
	// host name.
	Name string
	kind webKind
}

type webKind int

const (
	webGitHub webKind = iota + 1
	webGitLab
	webGitea
	webBitbucket
	webSourceHut
)

// scpLike matches git@host:user/repo.git.
var scpLike = regexp.MustCompile(`^(?:[^@/]+@)?([^:/]+):(.+)$`)

// WebOf finds the web site of the repository a clone URL points to. Only
// hosts known by name (github, gitlab, gitea, forgejo, codeberg, bitbucket,
// sr.ht in the host name) have one: elsewhere the web pages, if any, could
// be anywhere.
func WebOf(remote string) (Web, bool) {
	remote = strings.TrimSpace(remote)
	var host, repo string
	if u, err := url.Parse(remote); err == nil && u.Scheme != "" && u.Host != "" {
		switch u.Scheme {
		case "https", "http", "ssh", "git":
		default:
			return Web{}, false
		}
		host, repo = u.Hostname(), u.Path
		if u.Scheme == "http" {
			// A self-hosted server without TLS keeps its port, which is its
			// web server's too.
			host = u.Host
		}
	} else if m := scpLike.FindStringSubmatch(remote); m != nil && !strings.Contains(remote, "://") {
		host, repo = m[1], m[2]
	} else {
		return Web{}, false
	}
	repo = strings.Trim(path.Clean("/"+repo), "/")
	repo = strings.TrimSuffix(repo, ".git")
	if host == "" || repo == "" || repo == "." {
		return Web{}, false
	}
	w := Web{Name: host}
	h := strings.ToLower(host)
	switch {
	case strings.Contains(h, "github"):
		w.kind = webGitHub
		if h == "github.com" || h == "ssh.github.com" {
			host, w.Name = "github.com", "GitHub"
		}
	case strings.Contains(h, "gitlab"):
		w.kind = webGitLab
		if h == "gitlab.com" || h == "altssh.gitlab.com" {
			host, w.Name = "gitlab.com", "GitLab"
		}
	case strings.Contains(h, "codeberg"):
		w.kind, w.Name = webGitea, "Codeberg"
	case strings.Contains(h, "gitea"), strings.Contains(h, "forgejo"):
		w.kind = webGitea
	case strings.Contains(h, "bitbucket"):
		w.kind = webBitbucket
		if h == "bitbucket.org" {
			w.Name = "Bitbucket"
		}
	case strings.HasSuffix(h, "sr.ht"):
		w.kind = webSourceHut
		if h == "git.sr.ht" {
			w.Name = "SourceHut"
		}
	default:
		return Web{}, false
	}
	scheme := "https://"
	if strings.Contains(host, ":") {
		scheme = "http://"
	}
	w.URL = scheme + host + "/" + repo
	return w, true
}

// escapePath escapes each segment of a file path for a URL.
func escapePath(p string) string {
	parts := strings.Split(p, "/")
	for i, s := range parts {
		parts[i] = url.PathEscape(s)
	}
	return strings.Join(parts, "/")
}

// Commit is the page of a commit.
func (w Web) Commit(hash string) string {
	if w.URL == "" {
		return ""
	}
	switch w.kind {
	case webGitLab:
		return w.URL + "/-/commit/" + hash
	case webBitbucket:
		return w.URL + "/commits/" + hash
	}
	return w.URL + "/commit/" + hash
}

// File is the page of a file at a commit or on a branch (rev).
func (w Web) File(rev, file string) string {
	if w.URL == "" {
		return ""
	}
	file = escapePath(file)
	switch w.kind {
	case webGitLab:
		return w.URL + "/-/blob/" + rev + "/" + file
	case webGitea:
		if isHash(rev) {
			return w.URL + "/src/commit/" + rev + "/" + file
		}
		return w.URL + "/src/branch/" + url.PathEscape(rev) + "/" + file
	case webBitbucket:
		return w.URL + "/src/" + rev + "/" + file
	case webSourceHut:
		return w.URL + "/tree/" + rev + "/item/" + file
	}
	return w.URL + "/blob/" + rev + "/" + file
}

var hashLike = regexp.MustCompile(`^[0-9a-f]{40}([0-9a-f]{24})?$`)

func isHash(s string) bool { return hashLike.MatchString(s) }
