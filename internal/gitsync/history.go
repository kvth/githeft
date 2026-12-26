package gitsync

import (
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/plumbing"
	fdiff "github.com/go-git/go-git/v5/plumbing/format/diff"
	"github.com/go-git/go-git/v5/plumbing/object"
	"github.com/go-git/go-git/v5/utils/diff"
	"github.com/sergi/go-diff/diffmatchpatch"
)

// ErrDetached is returned for changes and syncs while an older commit is
// checked out.
var ErrDetached = errors.New("an older version of the notebook is shown; go back to the latest version first")

// ErrNoCommit and ErrNotChanged are returned for commits that do not
// exist and files a commit did not change.
var (
	ErrNoCommit   = errors.New("no such commit")
	ErrNotChanged = errors.New("not changed by the commit")
)

// returnRef remembers the branch to go back to while HEAD is detached.
const returnRef plumbing.ReferenceName = "GITHEFT_BRANCH"

// CommitInfo describes a commit for the history.
type CommitInfo struct {
	Hash          string
	Subject, Body string
	Author        Signature
	When          time.Time
	Parents       []string
	// Local commits are not on the remote yet. Without a remote, none are.
	Local bool
	// Lines added and removed, and the files changed, compared with the
	// first parent; set by Log and Show.
	Additions, Deletions, Files int
	// In the history of one file, its path in this commit, which differs
	// from the one asked for before a rename.
	Path string
}

func describe(c *object.Commit) CommitInfo {
	msg := strings.TrimSpace(c.Message)
	subject, body, _ := strings.Cut(msg, "\n")
	info := CommitInfo{
		Hash:    c.Hash.String(),
		Subject: strings.TrimSpace(subject),
		Body:    strings.TrimSpace(body),
		Author:  Signature{Name: c.Author.Name, Email: c.Author.Email},
		When:    c.Author.When,
	}
	for _, p := range c.ParentHashes {
		info.Parents = append(info.Parents, p.String())
	}
	return info
}

// detached returns the commit HEAD points to directly, if it does.
func (r *Repo) detached() (plumbing.Hash, bool) {
	head, err := r.repo.Reference(plumbing.HEAD, false)
	if err != nil || head.Type() != plumbing.HashReference {
		return plumbing.ZeroHash, false
	}
	return head.Hash(), true
}

// Detached reports whether an older commit is checked out.
func (r *Repo) Detached() bool {
	_, ok := r.detached()
	return ok
}

// CheckedOut tells which older commit is checked out, if one is.
func (r *Repo) CheckedOut() (CommitInfo, bool) {
	h, ok := r.detached()
	if !ok {
		return CommitInfo{}, false
	}
	c, err := r.repo.CommitObject(h)
	if err != nil {
		return CommitInfo{Hash: h.String()}, true
	}
	return describe(c), true
}

// onRemote collects the commits the remote branch has, up to a limit; older
// ones count as being there.
func (r *Repo) onRemote() (seen map[plumbing.Hash]bool, complete bool) {
	seen = map[plumbing.Hash]bool{}
	ref, err := r.repo.Reference(plumbing.NewRemoteReferenceName(remoteName, r.Branch()), true)
	if err != nil {
		return seen, true
	}
	iter, err := r.repo.Log(&git.LogOptions{From: ref.Hash()})
	if err != nil {
		return seen, true
	}
	complete = true
	iter.ForEach(func(c *object.Commit) error {
		seen[c.Hash] = true
		if len(seen) >= 20000 {
			complete = false
			return io.EOF
		}
		return nil
	})
	return seen, complete
}

// Log lists commits newest first, from the latest commit of the branch
// even while an older one is checked out. With file set, only those that
// changed it, following it to the names it had before renames and moves.
// offset and limit page through them; more tells whether there are older
// ones.
func (r *Repo) Log(file string, offset, limit int) (commits []CommitInfo, more bool, err error) {
	defer r.lock()()
	ref, err := r.repo.Reference(plumbing.NewBranchReferenceName(r.Branch()), true)
	if errors.Is(err, plumbing.ErrReferenceNotFound) {
		return nil, false, nil // no commits yet
	} else if err != nil {
		return nil, false, err
	}
	iter, err := r.repo.Log(&git.LogOptions{From: ref.Hash(), Order: git.LogOrderCommitterTime})
	if err != nil {
		return nil, false, err
	}
	var remote map[plumbing.Hash]bool
	complete := true
	if r.RemoteURL() != "" {
		remote, complete = r.onRemote()
	}
	n := 0
	name := file
	err = iter.ForEach(func(c *object.Commit) error {
		path := name
		if file != "" {
			changed, before, err := r.touches(c, name)
			if err != nil || !changed {
				return err
			}
			if before != "" {
				// Older commits know it by its old name.
				name = before
			}
		}
		if n++; n <= offset {
			return nil
		}
		if len(commits) == limit {
			more = true
			return io.EOF
		}
		info := describe(c)
		info.Local = remote != nil && complete && !remote[c.Hash]
		info.Path = path
		if err := r.count(&info, c, path); err != nil {
			return err
		}
		commits = append(commits, info)
		return nil
	})
	if errors.Is(err, io.EOF) {
		err = nil
	}
	return commits, more, err
}

// touches tells whether c changed the file called name in it, compared
// with its first parent, and when c renamed or moved it there, the name it
// had before.
func (r *Repo) touches(c *object.Commit, name string) (changed bool, before string, err error) {
	tree, err := c.Tree()
	if err != nil {
		return false, "", err
	}
	entry, _ := tree.FindEntry(name)
	var parentTree *object.Tree
	var parentEntry *object.TreeEntry
	if len(c.ParentHashes) > 0 {
		parent, err := r.repo.CommitObject(c.ParentHashes[0])
		if err != nil {
			return false, "", err
		}
		if parentTree, err = parent.Tree(); err != nil {
			return false, "", err
		}
		parentEntry, _ = parentTree.FindEntry(name)
	}
	switch {
	case entry == nil && parentEntry == nil:
		return false, "", nil
	case entry != nil && parentEntry != nil:
		return entry.Hash != parentEntry.Hash, "", nil
	case entry == nil || parentTree == nil:
		// Deleted, or in the first commit.
		return true, "", nil
	}
	// New here, or here under a new name: only then is it worth looking
	// for renames, at least half the same, as git does.
	opts := *object.DefaultDiffTreeOptions
	opts.RenameScore = 50
	chs, err := object.DiffTreeWithOptions(context.Background(), parentTree, tree, &opts)
	if err != nil {
		return false, "", err
	}
	for _, ch := range chs {
		if ch.To.Name == name && ch.From.Name != "" && ch.From.Name != name {
			return true, ch.From.Name, nil
		}
	}
	return true, "", nil
}

// count fills in how many lines and files c changed; with file set, only
// that file's lines.
func (r *Repo) count(info *CommitInfo, c *object.Commit, file string) error {
	chs, err := r.changes(c)
	if err != nil {
		return err
	}
	for _, ch := range chs {
		if file != "" && ch.To.Name != file && ch.From.Name != file {
			continue
		}
		d, err := describeChange(ch)
		if err != nil {
			return err
		}
		info.Additions += d.Additions
		info.Deletions += d.Deletions
		info.Files++
	}
	return nil
}

// ChangeKind is what a commit did to a file.
type ChangeKind int

const (
	Added ChangeKind = iota + 1
	Modified
	Deleted
	Renamed
)

// Change is a file a commit changed, compared with its first parent.
type Change struct {
	// Path is the path after the commit, or before for deleted files.
	Path, OldPath        string
	Kind                 ChangeKind
	Additions, Deletions int
	Binary               bool
	from, to             plumbing.Hash
}

func (r *Repo) commitObject(hash string) (*object.Commit, error) {
	h := plumbing.NewHash(hash)
	if h.IsZero() || h.String() != strings.ToLower(hash) {
		return nil, fmt.Errorf("%w: %q", ErrNoCommit, hash)
	}
	c, err := r.repo.CommitObject(h)
	if errors.Is(err, plumbing.ErrObjectNotFound) {
		return nil, fmt.Errorf("%w: %s", ErrNoCommit, hash)
	} else if err != nil {
		return nil, err
	}
	return c, nil
}

// changes lists what c changed compared with its first parent, renames
// detected.
func (r *Repo) changes(c *object.Commit) (object.Changes, error) {
	tree, err := c.Tree()
	if err != nil {
		return nil, err
	}
	var parentTree *object.Tree
	if len(c.ParentHashes) > 0 {
		parent, err := r.repo.CommitObject(c.ParentHashes[0])
		if err != nil {
			return nil, err
		}
		if parentTree, err = parent.Tree(); err != nil {
			return nil, err
		}
	}
	return object.DiffTreeWithOptions(context.Background(), parentTree, tree, object.DefaultDiffTreeOptions)
}

func describeChange(ch *object.Change) (Change, error) {
	out := Change{Path: ch.To.Name, OldPath: ch.From.Name, from: ch.From.TreeEntry.Hash, to: ch.To.TreeEntry.Hash}
	switch {
	case ch.From.Name == "":
		out.Kind, out.OldPath = Added, ""
	case ch.To.Name == "":
		out.Kind, out.Path, out.OldPath = Deleted, ch.From.Name, ""
	case ch.From.Name != ch.To.Name:
		out.Kind = Renamed
	default:
		out.Kind, out.OldPath = Modified, ""
	}
	patch, err := ch.Patch()
	if err != nil {
		return out, err
	}
	for _, fp := range patch.FilePatches() {
		if fp.IsBinary() {
			out.Binary = true
			continue
		}
		for _, chunk := range fp.Chunks() {
			switch chunk.Type() {
			case fdiff.Add:
				out.Additions += countLines(chunk.Content())
			case fdiff.Delete:
				out.Deletions += countLines(chunk.Content())
			}
		}
	}
	return out, nil
}

func countLines(s string) int {
	n := strings.Count(s, "\n")
	if s != "" && !strings.HasSuffix(s, "\n") {
		n++
	}
	return n
}

// Show describes a commit and the files it changed, sorted by path.
func (r *Repo) Show(hash string) (CommitInfo, []Change, error) {
	defer r.lock()()
	c, err := r.commitObject(hash)
	if err != nil {
		return CommitInfo{}, nil, err
	}
	info := describe(c)
	if r.RemoteURL() != "" {
		remote, complete := r.onRemote()
		info.Local = complete && !remote[c.Hash]
	}
	chs, err := r.changes(c)
	if err != nil {
		return info, nil, err
	}
	var out []Change
	for _, ch := range chs {
		d, err := describeChange(ch)
		if err != nil {
			return info, nil, err
		}
		out = append(out, d)
		info.Additions += d.Additions
		info.Deletions += d.Deletions
		info.Files++
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Path < out[j].Path })
	return info, out, nil
}

// LineKind tells how a line of a diff changed.
type LineKind int

const (
	Same LineKind = iota + 1
	Add
	Remove
	// Skip stands for unchanged lines left out.
	Skip
)

// Line is one line of a diff. Line numbers count from 1 and are 0 for the
// side a line is not on.
type Line struct {
	Kind             LineKind
	OldLine, NewLine int
	Text             string
	Skipped          int
}

// FileDiff compares a file before and after a commit, line by line. Unless
// whole is set, only the changes with three lines around them are kept.
// Binary files have no lines.
func (r *Repo) FileDiff(hash, file string, whole bool) (Change, []Line, error) {
	defer r.lock()()
	c, err := r.commitObject(hash)
	if err != nil {
		return Change{}, nil, err
	}
	chs, err := r.changes(c)
	if err != nil {
		return Change{}, nil, err
	}
	for _, ch := range chs {
		if ch.To.Name != file && !(ch.To.Name == "" && ch.From.Name == file) {
			continue
		}
		d, err := describeChange(ch)
		if err != nil || d.Binary {
			return d, nil, err
		}
		var before, after []byte
		if !d.from.IsZero() {
			if before, err = r.blob(d.from); err != nil {
				return d, nil, err
			}
		}
		if !d.to.IsZero() {
			if after, err = r.blob(d.to); err != nil {
				return d, nil, err
			}
		}
		return d, diffLines(string(before), string(after), whole), nil
	}
	return Change{}, nil, fmt.Errorf("%s: %w", file, ErrNotChanged)
}

// CompareText compares two texts line by line, with all lines.
func CompareText(before, after string) []Line { return diffLines(before, after, true) }

// diffLines compares two texts line by line.
func diffLines(before, after string, whole bool) []Line {
	var all []Line
	o, n := 1, 1
	for _, d := range diff.Do(before, after) {
		text := strings.TrimSuffix(d.Text, "\n")
		for _, l := range strings.Split(text, "\n") {
			switch d.Type {
			case diffmatchpatch.DiffEqual:
				all = append(all, Line{Kind: Same, OldLine: o, NewLine: n, Text: l})
				o, n = o+1, n+1
			case diffmatchpatch.DiffDelete:
				all = append(all, Line{Kind: Remove, OldLine: o, Text: l})
				o++
			case diffmatchpatch.DiffInsert:
				all = append(all, Line{Kind: Add, NewLine: n, Text: l})
				n++
			}
		}
	}
	if whole {
		return all
	}
	const context = 3
	keep := make([]bool, len(all))
	for i, l := range all {
		if l.Kind == Same {
			continue
		}
		for j := max(0, i-context); j <= min(len(all)-1, i+context); j++ {
			keep[j] = true
		}
	}
	var out []Line
	for i := 0; i < len(all); {
		if keep[i] {
			out = append(out, all[i])
			i++
			continue
		}
		j := i
		for j < len(all) && !keep[j] {
			j++
		}
		out = append(out, Line{Kind: Skip, OldLine: all[i].OldLine, NewLine: all[i].NewLine, Skipped: j - i})
		i = j
	}
	if len(out) == 1 && out[0].Kind == Skip {
		return nil // nothing changed
	}
	return out
}

// FileAt returns a file as it was at a commit.
func (r *Repo) FileAt(hash, file string) ([]byte, error) {
	defer r.lock()()
	c, err := r.commitObject(hash)
	if err != nil {
		return nil, err
	}
	f, err := c.File(file)
	if errors.Is(err, object.ErrFileNotFound) {
		return nil, os.ErrNotExist
	} else if err != nil {
		return nil, err
	}
	rd, err := f.Reader()
	if err != nil {
		return nil, err
	}
	defer rd.Close()
	return io.ReadAll(rd)
}

// Checkout makes the working tree show an older commit (a detached HEAD),
// or with an empty hash the latest commit of the branch again. Changes are
// committed first; while the older commit is checked out, changes and syncs
// fail with ErrDetached. Checking out the latest commit goes back too.
func (r *Repo) Checkout(hash string, author Signature) error {
	defer r.lock()()
	if hash == "" {
		return r.checkoutBranch()
	}
	c, err := r.commitObject(hash)
	if err != nil {
		return err
	}
	branch := plumbing.NewBranchReferenceName(r.Branch())
	if _, detached := r.detached(); !detached {
		if _, err := r.commitAll("", author); err != nil {
			return fmt.Errorf("commit: %w", err)
		}
		if err := r.repo.Storer.SetReference(plumbing.NewSymbolicReference(returnRef, branch)); err != nil {
			return err
		}
	}
	tip, err := r.repo.Reference(branch, true)
	if err != nil {
		return err
	}
	if tip.Hash() == c.Hash {
		return r.checkoutBranch()
	}
	return r.switchTo(&git.CheckoutOptions{Hash: c.Hash, Force: true}, c.Hash)
}

// checkoutBranch leaves a checked out older commit for the branch's latest.
func (r *Repo) checkoutBranch() error {
	if _, detached := r.detached(); !detached {
		return nil
	}
	branch := plumbing.NewBranchReferenceName(r.Branch())
	tip, err := r.repo.Reference(branch, true)
	if err != nil {
		return err
	}
	if err := r.switchTo(&git.CheckoutOptions{Branch: branch, Force: true}, tip.Hash()); err != nil {
		return err
	}
	if err := r.repo.Storer.RemoveReference(returnRef); err != nil && !errors.Is(err, plumbing.ErrReferenceNotFound) {
		return err
	}
	return nil
}

// switchTo checks out a commit and removes the folders that became empty.
func (r *Repo) switchTo(opts *git.CheckoutOptions, to plumbing.Hash) error {
	var from plumbing.Hash
	if head, err := r.repo.Head(); err == nil {
		from = head.Hash()
	}
	wt, err := r.repo.Worktree()
	if err != nil {
		return err
	}
	if err := wt.Checkout(opts); err != nil {
		return err
	}
	changed, _ := r.changedFiles(from, to)
	for _, p := range changed {
		r.pruneDirs(p)
	}
	return nil
}

// pruneDirs removes the folders of a removed file that are empty now.
func (r *Repo) pruneDirs(p string) {
	if _, err := os.Lstat(filepath.Join(r.Path, filepath.FromSlash(p))); err == nil {
		return
	}
	for dir := path.Dir(p); dir != "." && dir != "/"; dir = path.Dir(dir) {
		if os.Remove(filepath.Join(r.Path, filepath.FromSlash(dir))) != nil {
			return // not empty
		}
	}
}

// Restore brings back files as they were at a commit, or with no paths the
// whole notebook, in a new commit on the branch. Files that did not exist
// then are deleted. A single file can come back as to, like a note under
// its name after a rename. A checked out older commit is left first. It
// returns the files that changed.
func (r *Repo) Restore(hash string, paths []string, to string, author Signature) ([]string, error) {
	defer r.lock()()
	c, err := r.commitObject(hash)
	if err != nil {
		return nil, err
	}
	if err := r.checkoutBranch(); err != nil {
		return nil, err
	}
	if _, err := r.commitAll("", author); err != nil {
		return nil, fmt.Errorf("commit: %w", err)
	}
	then, err := r.files(c.Hash)
	if err != nil {
		return nil, err
	}
	var head plumbing.Hash
	if ref, err := r.repo.Head(); err == nil {
		head = ref.Hash()
	}
	now, err := r.files(head)
	if err != nil {
		return nil, err
	}
	whole := len(paths) == 0
	if whole {
		for p := range then {
			paths = append(paths, p)
		}
		for p := range now {
			if _, ok := then[p]; !ok {
				paths = append(paths, p)
			}
		}
	}
	sort.Strings(paths)
	var changed []string
	for _, p := range paths {
		want := then[p]
		if to != "" && len(paths) == 1 {
			// Back under its name now, as after a rename.
			p = to
		}
		had := now[p]
		if want == had {
			continue
		}
		if want.IsZero() {
			err = r.remove(p)
			r.pruneDirs(p)
		} else {
			err = r.writeBlob(p, want)
		}
		if err != nil {
			return changed, fmt.Errorf("%s: %w", p, err)
		}
		changed = append(changed, p)
	}
	if len(changed) == 0 {
		return nil, nil
	}
	short := c.Hash.String()[:7]
	msg := fmt.Sprintf("Restored the notebook as of %s", short)
	switch {
	case len(changed) == 1:
		msg = fmt.Sprintf("Restored %s as of %s", changed[0], short)
	case !whole:
		msg = fmt.Sprintf("Restored %d files as of %s", len(changed), short)
	}
	if subject := describe(c).Subject; subject != "" {
		msg += "\n\n" + short + ": " + subject
	}
	wt, err := r.repo.Worktree()
	if err != nil {
		return changed, err
	}
	if err := r.stage(wt, changed); err != nil {
		return changed, err
	}
	return changed, r.commit(wt, msg, author, nil)
}
