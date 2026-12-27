package gitsync

import (
	"strings"
	"time"

	"github.com/go-git/go-git/v5/plumbing/object"
)

// AppCommitter is the committer of the commits Githeft makes; the author
// stays the notebook's. It tells them from commits made by hand.
const AppCommitter = "Githeft"

// marked is when Githeft began naming itself the committer. Older commits
// are told by their messages, which only Githeft words like that.
var marked = time.Date(2026, 12, 28, 0, 0, 0, 0, time.UTC)

// appSubjects begin the subjects of the commits Githeft makes.
var appSubjects = []string{
	"Added ", "Updated ", "Changes to ", "Changed ", "Moved ", "Renamed ", "Deleted ", "Restored ",
	"Removed ", "Emptied the trash", "Imported ", "Took ", "Undid “", "Resolved conflict in ",
	"Pinned ", "Unpinned ", "Set reminder of ", "Merge " + remoteName + "/", "Merge branch ",
}

// committer is the committer of the commits Githeft makes for author.
func committer(author *object.Signature) *object.Signature {
	return &object.Signature{Name: AppCommitter, Email: author.Email, When: author.When}
}

// ByApp tells whether Githeft made the commit, here or on another device.
func ByApp(c *object.Commit) bool {
	if c.Committer.Name == AppCommitter {
		return true
	}
	if !c.Committer.When.Before(marked) || c.Committer.Name != c.Author.Name || c.Committer.Email != c.Author.Email {
		return false
	}
	subject, _, _ := strings.Cut(strings.TrimSpace(c.Message), "\n")
	for _, s := range appSubjects {
		if strings.HasPrefix(subject, s) {
			return true
		}
	}
	return false
}

// Origin picks commits by who made them.
type Origin int

const (
	AnyOrigin Origin = iota
	// AppOrigin: the commits Githeft made.
	AppOrigin
	// ManualOrigin: the commits made by hand.
	ManualOrigin
)

func (o Origin) has(c *object.Commit) bool {
	switch o {
	case AppOrigin:
		return ByApp(c)
	case ManualOrigin:
		return !ByApp(c)
	}
	return true
}
