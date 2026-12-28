// Package gitsync keeps a notebook's working tree in a git repository and
// syncs it with a remote: commit, fetch, merge, push. Everything runs on
// go-git, so it needs no git binary (there is none on Android).
package gitsync

import (
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"path"
	"path/filepath"
	"slices"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/config"
	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/format/gitignore"
	"github.com/go-git/go-git/v5/plumbing/format/index"
	"github.com/go-git/go-git/v5/plumbing/object"
	"github.com/go-git/go-git/v5/plumbing/transport"
	"github.com/go-git/go-git/v5/storage"
	"github.com/go-git/go-git/v5/storage/memory"

	"github.com/kvth/githeft/internal/notes"
)

const remoteName = "origin"

// DefaultBranch is the branch of new repositories.
const DefaultBranch = "main"

// Remote is where a repository syncs to.
type Remote struct {
	URL string
	// Branch to clone; empty: the remote's default branch. Syncs always
	// sync the branch that is checked out.
	Branch string
	Auth   *Auth
	// Depth clones only the latest commits; 0 clones the whole history.
	Depth int
}

// Repo is a git working tree. Its methods are safe for concurrent use; git
// operations on one repository run one at a time.
type Repo struct {
	Path  string
	Hosts *KnownHosts
	repo  *git.Repository
	mu    sync.Mutex
}

// Open opens an existing working tree.
func Open(dir string, hosts *KnownHosts) (*Repo, error) {
	r, err := git.PlainOpen(dir)
	if err != nil {
		return nil, fmt.Errorf("open %s: %w", dir, err)
	}
	return &Repo{Path: dir, Hosts: hosts, repo: r}, nil
}

// Init creates an empty repository.
func Init(dir string, hosts *KnownHosts) (*Repo, error) {
	r, err := git.PlainInitWithOptions(dir, &git.PlainInitOptions{
		InitOptions: git.InitOptions{DefaultBranch: plumbing.NewBranchReferenceName(DefaultBranch)},
	})
	if err != nil {
		return nil, err
	}
	return &Repo{Path: dir, Hosts: hosts, repo: r}, nil
}

// Clone clones remote into dir. An empty remote repository gives an empty
// local one that pushes to it on the first sync.
func Clone(ctx context.Context, dir string, remote Remote, hosts *KnownHosts) (*Repo, error) {
	auth, err := remote.Auth.method(remote.URL, hosts)
	if err != nil {
		return nil, err
	}
	opts := &git.CloneOptions{URL: remote.URL, Auth: auth, RemoteName: remoteName, Depth: remote.Depth}
	if remote.Branch != "" {
		opts.ReferenceName = plumbing.NewBranchReferenceName(remote.Branch)
	}
	r, err := git.PlainCloneContext(ctx, dir, false, opts)
	if errors.Is(err, plumbing.ErrReferenceNotFound) && remote.Branch == "" {
		// The remote's HEAD names a branch that does not exist; take the
		// branch ListRemote considers the default instead.
		os.RemoveAll(dir)
		_, branch, lerr := ListRemote(ctx, remote, hosts)
		if lerr != nil {
			return nil, lerr
		}
		if branch != "" {
			remote.Branch = branch
			return Clone(ctx, dir, remote, hosts)
		}
	}
	if errors.Is(err, transport.ErrEmptyRemoteRepository) {
		if err := os.RemoveAll(dir); err != nil {
			return nil, err
		}
		repo, err := Init(dir, hosts)
		if err != nil {
			return nil, err
		}
		if remote.Branch != "" && remote.Branch != DefaultBranch {
			head := plumbing.NewSymbolicReference(plumbing.HEAD, plumbing.NewBranchReferenceName(remote.Branch))
			if err := repo.repo.Storer.SetReference(head); err != nil {
				return nil, err
			}
		}
		return repo, repo.SetRemoteURL(remote.URL)
	}
	if err != nil {
		os.RemoveAll(dir)
		return nil, explainAuth(err, remote.Auth)
	}
	return &Repo{Path: dir, Hosts: hosts, repo: r}, nil
}

// ListRemote returns the branches of a remote and its default branch, to
// check URL and credentials.
func ListRemote(ctx context.Context, remote Remote, hosts *KnownHosts) (branches []string, defaultBranch string, err error) {
	auth, err := remote.Auth.method(remote.URL, hosts)
	if err != nil {
		return nil, "", err
	}
	rem := git.NewRemote(memory.NewStorage(), &config.RemoteConfig{Name: remoteName, URLs: []string{remote.URL}})
	refs, err := rem.ListContext(ctx, &git.ListOptions{Auth: auth})
	if errors.Is(err, transport.ErrEmptyRemoteRepository) {
		return nil, "", nil
	}
	if err != nil {
		return nil, "", explainAuth(err, remote.Auth)
	}
	for _, ref := range refs {
		switch {
		case ref.Name() == plumbing.HEAD && ref.Type() == plumbing.SymbolicReference:
			defaultBranch = ref.Target().Short()
		case ref.Name().IsBranch():
			branches = append(branches, ref.Name().Short())
		}
	}
	sort.Strings(branches)
	if !slices.Contains(branches, defaultBranch) {
		defaultBranch = ""
	}
	if defaultBranch == "" && len(branches) > 0 {
		defaultBranch = branches[0]
		for _, b := range branches {
			if b == "main" || b == "master" {
				defaultBranch = b
				break
			}
		}
	}
	return branches, defaultBranch, nil
}

// SetRemoteURL points origin at url, or removes origin for an empty url.
func (r *Repo) SetRemoteURL(url string) error {
	defer r.lock()()
	if rem, err := r.repo.Remote(remoteName); err == nil {
		if url != "" && len(rem.Config().URLs) == 1 && rem.Config().URLs[0] == url {
			return nil
		}
		if err := r.repo.DeleteRemote(remoteName); err != nil {
			return err
		}
	}
	if url == "" {
		return nil
	}
	_, err := r.repo.CreateRemote(&config.RemoteConfig{
		Name:  remoteName,
		URLs:  []string{url},
		Fetch: []config.RefSpec{config.RefSpec("+refs/heads/*:refs/remotes/" + remoteName + "/*")},
	})
	return err
}

// RemoteURL returns the URL of origin, or "".
func (r *Repo) RemoteURL() string {
	rem, err := r.repo.Remote(remoteName)
	if err != nil || len(rem.Config().URLs) == 0 {
		return ""
	}
	return rem.Config().URLs[0]
}

// Branch returns the branch HEAD points to, or while an older commit is
// checked out the branch to go back to.
func (r *Repo) Branch() string {
	head, err := r.repo.Reference(plumbing.HEAD, false)
	if err == nil && head.Type() == plumbing.SymbolicReference {
		return head.Target().Short()
	}
	if ref, err := r.repo.Reference(returnRef, false); err == nil && ref.Type() == plumbing.SymbolicReference {
		return ref.Target().Short()
	}
	for _, b := range []string{DefaultBranch, "master"} {
		if _, err := r.repo.Reference(plumbing.NewBranchReferenceName(b), false); err == nil {
			return b
		}
	}
	return DefaultBranch
}

// lock serializes git operations on the repository, within the process and
// across processes.
func (r *Repo) lock() (unlock func()) {
	r.mu.Lock()
	release := r.fileLock()
	return func() {
		release()
		r.mu.Unlock()
	}
}

// Signature is the author of commits.
type Signature struct{ Name, Email string }

func (s Signature) object() *object.Signature {
	if s.Name == "" {
		s.Name = "Githeft"
	}
	if s.Email == "" {
		s.Email = "githeft@localhost"
	}
	return &object.Signature{Name: s.Name, Email: s.Email, When: time.Now()}
}

// Commit stages paths (relative, with forward slashes; deleted files are
// removed from the index) and commits them. Nothing staged means no commit.
func (r *Repo) Commit(msg string, author Signature, paths ...string) error {
	defer r.lock()()
	if _, detached := r.detached(); detached {
		return ErrDetached
	}
	wt, err := r.repo.Worktree()
	if err != nil {
		return err
	}
	if err := r.stage(wt, paths); err != nil {
		return err
	}
	return r.commit(wt, msg, author, nil)
}

// stage adds paths to the index, or removes them when they are gone.
func (r *Repo) stage(wt *git.Worktree, paths []string) (err error) {
	// go-git reads and writes the whole index for each path; with many
	// paths (an import) that took longer than anything else.
	st := &stagingStorer{Storer: r.repo.Storer}
	defer func() {
		if ferr := st.flush(); err == nil {
			err = ferr
		}
	}()
	staging, err := git.Open(st, wt.Filesystem)
	if err != nil {
		return err
	}
	if wt, err = staging.Worktree(); err != nil {
		return err
	}
	idx, _ := st.Index()
	for _, p := range paths {
		if _, err := os.Lstat(filepath.Join(r.Path, filepath.FromSlash(p))); errors.Is(err, os.ErrNotExist) {
			if _, err := wt.Remove(p); err != nil && !errors.Is(err, os.ErrNotExist) && !strings.Contains(err.Error(), "entry not found") {
				return fmt.Errorf("unstage %s: %w", p, err)
			}
			continue
		}
		if idx != nil {
			if _, err := idx.Entry(p); err != nil && r.ignored(p) {
				// As git add does: an ignored file that is not tracked yet
				// stays out.
				continue
			}
		}
		// Without SkipStatus go-git works out the status of the whole
		// worktree for every file added.
		if err := wt.AddWithOptions(&git.AddOptions{Path: p, SkipStatus: true}); err != nil {
			return fmt.Errorf("stage %s: %w", p, err)
		}
	}
	return nil
}

// stagingStorer keeps the index in memory while paths are staged; flush
// writes it.
type stagingStorer struct {
	storage.Storer
	idx     *index.Index
	changed bool
}

func (s *stagingStorer) Index() (*index.Index, error) {
	if s.idx == nil {
		idx, err := s.Storer.Index()
		if err != nil {
			return nil, err
		}
		s.idx = idx
	}
	return s.idx, nil
}

func (s *stagingStorer) SetIndex(idx *index.Index) error {
	s.idx, s.changed = idx, true
	return nil
}

func (s *stagingStorer) flush() error {
	if !s.changed {
		return nil
	}
	return s.Storer.SetIndex(s.idx)
}

func (r *Repo) commit(wt *git.Worktree, msg string, author Signature, parents []plumbing.Hash) error {
	sig := author.object()
	_, err := wt.Commit(msg, &git.CommitOptions{Author: sig, Committer: committer(sig), Parents: parents})
	if errors.Is(err, git.ErrEmptyCommit) {
		return nil
	}
	return err
}

// Head returns the hash of the current commit; "" before the first one.
func (r *Repo) Head() string {
	defer r.lock()()
	ref, err := r.repo.Head()
	if err != nil {
		return ""
	}
	return ref.Hash().String()
}

// Pending returns the paths with uncommitted changes.
func (r *Repo) Pending() ([]string, error) {
	defer r.lock()()
	return r.pending()
}

func (r *Repo) pending() ([]string, error) {
	wt, err := r.repo.Worktree()
	if err != nil {
		return nil, err
	}
	status, err := wt.Status()
	if err != nil {
		return nil, err
	}
	var paths []string
	for p, s := range status {
		if s.Worktree != git.Unmodified || s.Staging != git.Unmodified {
			paths = append(paths, p)
		}
	}
	sort.Strings(paths)
	return paths, nil
}

// CommitAll commits every change in the working tree, edits made outside
// the app included.
func (r *Repo) CommitAll(msg string, author Signature) (bool, error) {
	defer r.lock()()
	if _, detached := r.detached(); detached {
		return false, ErrDetached
	}
	return r.commitAll(msg, author)
}

func (r *Repo) commitAll(msg string, author Signature) (bool, error) {
	paths, err := r.pending()
	if err != nil || len(paths) == 0 {
		return false, err
	}
	wt, err := r.repo.Worktree()
	if err != nil {
		return false, err
	}
	if err := wt.AddWithOptions(&git.AddOptions{All: true}); err != nil {
		return false, err
	}
	if msg == "" {
		msg = fmt.Sprintf("Changes to %s", strings.Join(paths, ", "))
		if len(paths) > 3 {
			msg = fmt.Sprintf("Changes to %d files", len(paths))
		}
	}
	return true, r.commit(wt, msg, author, nil)
}

// Ahead counts local commits that are not on the remote branch yet.
func (r *Repo) Ahead() int {
	defer r.lock()()
	local, remote := r.tips()
	commits, _ := r.only(local, remote, 1000)
	return len(commits)
}

// SyncResult tells what a sync did.
type SyncResult struct {
	// Changed lists files the sync changed in the working tree.
	Changed []string
	// Conflicts lists conflict copies: files both sides changed that could
	// not be merged keep the local version, the remote one is saved next to
	// it under this name.
	Conflicts []string
}

// SyncOptions change what a sync does.
type SyncOptions struct {
	// Squash makes the commits not on the remote yet one before pushing
	// them, back to the last merge.
	Squash bool
}

// Sync commits local changes, fetches the remote, merges and pushes.
func (r *Repo) Sync(ctx context.Context, remote Remote, author Signature) (SyncResult, error) {
	return r.SyncWith(ctx, remote, author, SyncOptions{})
}

// SyncWith syncs as Sync does, with options.
func (r *Repo) SyncWith(ctx context.Context, remote Remote, author Signature, opts SyncOptions) (SyncResult, error) {
	defer r.lock()()
	var res SyncResult
	if _, detached := r.detached(); detached {
		return res, ErrDetached
	}
	if _, err := r.commitAll("", author); err != nil {
		return res, fmt.Errorf("commit: %w", err)
	}
	auth, err := remote.Auth.method(remote.URL, r.Hosts)
	if err != nil {
		return res, err
	}
	branch := r.Branch()
	// A push races with other devices: on rejection fetch and merge again.
	for attempt := 0; ; attempt++ {
		err := r.syncOnce(ctx, auth, remote.Auth, branch, author, opts, &res)
		if attempt < 2 && errors.Is(err, errPushRejected) {
			continue
		}
		return res, err
	}
}

var errPushRejected = errors.New("the remote changed during the sync")

func (r *Repo) syncOnce(ctx context.Context, auth transport.AuthMethod, creds *Auth, branch string, author Signature, sync SyncOptions, res *SyncResult) error {
	if err := r.fetch(ctx, auth, creds); err != nil {
		return err
	}
	if sync.Squash {
		if err := r.squash(); err != nil {
			return fmt.Errorf("squash: %w", err)
		}
	}
	localRef := plumbing.NewBranchReferenceName(branch)
	remoteRef := plumbing.NewRemoteReferenceName(remoteName, branch)
	var theirs plumbing.Hash
	if ref, err := r.repo.Reference(remoteRef, true); err == nil {
		theirs = ref.Hash()
	}
	push, err := r.integrate(localRef, theirs, "Merge "+remoteName+"/"+branch, author, res)
	if err != nil || !push {
		return err
	}

	opts := &git.PushOptions{
		RemoteName: remoteName,
		Auth:       auth,
		RefSpecs:   []config.RefSpec{config.RefSpec(localRef.String() + ":" + localRef.String())},
	}
	if r.shallow() && !theirs.IsZero() {
		// go-git's check that this is a fast forward walks the history
		// past where it was cut off and fails. It is one, as theirs was
		// just merged: what has to hold is that the remote still has
		// theirs, which the lease checks.
		opts.ForceWithLease = &git.ForceWithLease{}
	}
	err = r.repo.PushContext(ctx, opts)
	switch {
	case err == nil, errors.Is(err, git.NoErrAlreadyUpToDate):
	case strings.Contains(err.Error(), "non-fast-forward"), strings.Contains(err.Error(), "fetch first"),
		strings.Contains(err.Error(), "rejected"):
		return errPushRejected
	default:
		return fmt.Errorf("push: %w", explainAuth(err, creds))
	}
	if ref, err := r.repo.Reference(localRef, true); err == nil {
		r.repo.Storer.SetReference(plumbing.NewHashReference(remoteRef, ref.Hash()))
	}
	return nil
}

// fetch updates the remote's branches as seen here. Branches deleted on
// the remote go away here too.
func (r *Repo) fetch(ctx context.Context, auth transport.AuthMethod, creds *Auth) error {
	err := r.repo.FetchContext(ctx, &git.FetchOptions{
		RemoteName: remoteName,
		Auth:       auth,
		RefSpecs:   []config.RefSpec{config.RefSpec("+refs/heads/*:refs/remotes/" + remoteName + "/*")},
		Force:      true,
		Prune:      true,
	})
	if err != nil && !errors.Is(err, git.NoErrAlreadyUpToDate) && !errors.Is(err, transport.ErrEmptyRemoteRepository) {
		return fmt.Errorf("fetch: %w", explainAuth(err, creds))
	}
	return nil
}

// integrate brings the commit theirs into the branch localRef, which is
// checked out: a fast forward when the branch has nothing of its own,
// otherwise a merge commit named msg. push tells whether the branch now has
// commits theirs does not.
func (r *Repo) integrate(localRef plumbing.ReferenceName, theirs plumbing.Hash, msg string, author Signature, res *SyncResult) (push bool, err error) {
	var local plumbing.Hash
	if ref, err := r.repo.Reference(localRef, true); err == nil {
		local = ref.Hash()
	}
	switch {
	case theirs.IsZero() && local.IsZero():
		return false, nil // both empty
	case theirs.IsZero():
		// The remote does not have the branch yet.
		return true, nil
	case local == theirs:
		return false, nil
	case local.IsZero():
		if err := r.checkout(localRef, theirs); err != nil {
			return false, err
		}
		res.Changed = append(res.Changed, r.filesOf(theirs)...)
		return false, nil
	}
	localCommit, err := r.repo.CommitObject(local)
	if err != nil {
		return false, err
	}
	theirCommit, err := r.repo.CommitObject(theirs)
	if err != nil {
		return false, err
	}
	if ok, _ := localCommit.IsAncestor(theirCommit); ok {
		changed, err := r.changedFiles(local, theirs)
		if err != nil {
			return false, err
		}
		if err := r.checkout(localRef, theirs); err != nil {
			return false, err
		}
		res.Changed = append(res.Changed, changed...)
		return false, nil
	}
	if ok, _ := theirCommit.IsAncestor(localCommit); !ok {
		if err := r.merge(localCommit, theirCommit, msg, author, res); err != nil {
			return false, fmt.Errorf("merge: %w", err)
		}
	}
	return true, nil
}

// checkout moves branch to hash and makes the working tree match. The tree
// is clean at this point: everything was committed first.
func (r *Repo) checkout(branch plumbing.ReferenceName, hash plumbing.Hash) error {
	if err := r.repo.Storer.SetReference(plumbing.NewHashReference(branch, hash)); err != nil {
		return err
	}
	wt, err := r.repo.Worktree()
	if err != nil {
		return err
	}
	return wt.Reset(&git.ResetOptions{Commit: hash, Mode: git.HardReset})
}

// files maps each path of a commit's tree to its blob.
func (r *Repo) files(hash plumbing.Hash) (map[string]plumbing.Hash, error) {
	out := map[string]plumbing.Hash{}
	if hash.IsZero() {
		return out, nil
	}
	c, err := r.repo.CommitObject(hash)
	if err != nil {
		return nil, err
	}
	tree, err := c.Tree()
	if err != nil {
		return nil, err
	}
	err = tree.Files().ForEach(func(f *object.File) error {
		out[f.Name] = f.Hash
		return nil
	})
	return out, err
}

func (r *Repo) filesOf(hash plumbing.Hash) []string {
	files, _ := r.files(hash)
	var paths []string
	for p := range files {
		paths = append(paths, p)
	}
	sort.Strings(paths)
	return paths
}

func (r *Repo) changedFiles(from, to plumbing.Hash) ([]string, error) {
	a, err := r.files(from)
	if err != nil {
		return nil, err
	}
	b, err := r.files(to)
	if err != nil {
		return nil, err
	}
	var changed []string
	for p, h := range b {
		if a[p] != h {
			changed = append(changed, p)
		}
	}
	for p := range a {
		if _, ok := b[p]; !ok {
			changed = append(changed, p)
		}
	}
	sort.Strings(changed)
	return changed, nil
}

func (r *Repo) blob(hash plumbing.Hash) ([]byte, error) {
	b, err := r.repo.BlobObject(hash)
	if err != nil {
		return nil, err
	}
	rd, err := b.Reader()
	if err != nil {
		return nil, err
	}
	defer rd.Close()
	return io.ReadAll(rd)
}

// SettingsFile holds the settings the app keeps in a notebook, in its root
// and in any folder; notebooks kept them in LegacySettingsDir before. When
// both sides changed one and the lines cannot be merged, the local version
// stays without a conflict copy.
const (
	SettingsFile      = ".githeft.yaml"
	LegacySettingsDir = ".githeft"
)

// WordsFile holds the notebook's own words, which spell checking takes as
// right: one a line.
const WordsFile = ".githeft-words"

// Words reads a words file: its lines without blanks, sorted.
func Words(text string) []string {
	var out []string
	for _, l := range strings.Split(text, "\n") {
		if l = strings.TrimSpace(l); l != "" && !strings.HasPrefix(l, "#") {
			out = append(out, l)
		}
	}
	sort.Strings(out)
	return slices.Compact(out)
}

// MergeWords merges two versions of a words file that started from base:
// a word is in it if both have it, or one added it.
func MergeWords(base, ours, theirs string) string {
	b, o, t := set(Words(base)), set(Words(ours)), set(Words(theirs))
	var merged []string
	for w := range o {
		if t[w] || !b[w] {
			merged = append(merged, w)
		}
	}
	for w := range t {
		if !o[w] && !b[w] {
			merged = append(merged, w)
		}
	}
	sort.Strings(merged)
	if len(merged) == 0 {
		return ""
	}
	return strings.Join(merged, "\n") + "\n"
}

func set(words []string) map[string]bool {
	m := make(map[string]bool, len(words))
	for _, w := range words {
		m[w] = true
	}
	return m
}

// IsSettings tells whether the file p holds the app's settings.
func IsSettings(p string) bool {
	return path.Base(p) == SettingsFile || strings.HasPrefix(p, LegacySettingsDir+"/")
}

// merge creates a merge commit named msg of the local and the other branch
// (the remote's, or another one). Files only
// one side changed take that side. Text files both changed are merged line
// by line; when that fails, or for binary files, the local version stays and
// the remote one becomes a conflict copy (except for settings, IsSettings). A file
// deleted on one side and changed on the other is kept, so no edit is ever
// lost.
func (r *Repo) merge(ours, theirs *object.Commit, msg string, author Signature, res *SyncResult) error {
	var baseHash plumbing.Hash
	if bases, err := ours.MergeBase(theirs); err == nil && len(bases) > 0 {
		baseHash = bases[0].Hash
	}
	base, err := r.files(baseHash)
	if err != nil {
		return err
	}
	o, err := r.files(ours.Hash)
	if err != nil {
		return err
	}
	t, err := r.files(theirs.Hash)
	if err != nil {
		return err
	}

	paths := map[string]bool{}
	for p := range t {
		paths[p] = true
	}
	for p := range base {
		paths[p] = true
	}
	stamp := time.Now().Format("20060102-150405")
	for p := range paths {
		bh, th, oh := base[p], t[p], o[p]
		if th == bh || th == oh {
			continue // theirs did not change it, or both made the same change
		}
		switch {
		case oh == bh:
			// Only theirs changed it.
			if th.IsZero() {
				err = r.remove(p)
			} else {
				err = r.writeBlob(p, th)
			}
			res.Changed = append(res.Changed, p)
		case th.IsZero():
			// Theirs deleted what ours changed: keep ours.
		case oh.IsZero():
			// Ours deleted what theirs changed: bring it back.
			err = r.writeBlob(p, th)
			res.Changed = append(res.Changed, p)
		default:
			err = r.mergeFile(p, bh, oh, th, stamp, res)
		}
		if err != nil {
			return fmt.Errorf("%s: %w", p, err)
		}
	}

	wt, err := r.repo.Worktree()
	if err != nil {
		return err
	}
	if err := wt.AddWithOptions(&git.AddOptions{All: true}); err != nil {
		return err
	}
	sig := author.object()
	_, err = wt.Commit(msg, &git.CommitOptions{
		Author: sig, Committer: committer(sig), Parents: []plumbing.Hash{ours.Hash, theirs.Hash}, AllowEmptyCommits: true,
	})
	return err
}

func (r *Repo) mergeFile(p string, bh, oh, th plumbing.Hash, stamp string, res *SyncResult) error {
	theirsData, err := r.blob(th)
	if err != nil {
		return err
	}
	oursData, err := r.blob(oh)
	if err != nil {
		return err
	}
	var baseData []byte
	if !bh.IsZero() {
		if baseData, err = r.blob(bh); err != nil {
			return err
		}
	}
	if p == WordsFile {
		// Words either side added stay, and words either side took out go.
		res.Changed = append(res.Changed, p)
		return r.write(p, []byte(MergeWords(string(baseData), string(oursData), string(theirsData))))
	}
	if isText(baseData) && isText(oursData) && isText(theirsData) {
		if merged, ok := notes.Merge(string(baseData), string(oursData), string(theirsData), notes.Options{}); ok {
			res.Changed = append(res.Changed, p)
			return r.write(p, []byte(merged))
		}
	}
	if IsSettings(p) {
		// Nobody would see a conflict copy of the app's settings: ours stay.
		return nil
	}
	ext := path.Ext(p)
	copyPath := strings.TrimSuffix(p, ext) + notes.ConflictMarker + stamp + ext
	res.Conflicts = append(res.Conflicts, copyPath)
	res.Changed = append(res.Changed, copyPath)
	return r.write(copyPath, theirsData)
}

func isText(b []byte) bool {
	n := len(b)
	if n > 8000 {
		n = 8000
	}
	for _, c := range b[:n] {
		if c == 0 {
			return false
		}
	}
	return true
}

func (r *Repo) writeBlob(p string, h plumbing.Hash) error {
	data, err := r.blob(h)
	if err != nil {
		return err
	}
	return r.write(p, data)
}

func (r *Repo) write(p string, data []byte) error {
	full := filepath.Join(r.Path, filepath.FromSlash(p))
	if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
		return err
	}
	return os.WriteFile(full, data, 0o644)
}

func (r *Repo) remove(p string) error {
	err := os.Remove(filepath.Join(r.Path, filepath.FromSlash(p)))
	if errors.Is(err, os.ErrNotExist) {
		return nil
	}
	return err
}

// explainAuth makes go-git's transport errors say what to do, knowing which
// credentials were tried.
func explainAuth(err error, a *Auth) error {
	switch {
	case errors.Is(err, transport.ErrAuthenticationRequired) && a != nil && a.Password != "":
		return fmt.Errorf("%w: the user name or password/token was not accepted", err)
	case errors.Is(err, transport.ErrAuthenticationRequired):
		return fmt.Errorf("%w: the remote needs a user name and password or token", err)
	case errors.Is(err, transport.ErrAuthorizationFailed):
		return fmt.Errorf("%w: check the credentials and that they may write to the repository", err)
	case errors.Is(err, transport.ErrRepositoryNotFound):
		return fmt.Errorf("%w: check the URL, and for private repositories the credentials", err)
	case strings.Contains(err.Error(), "unable to authenticate"):
		return fmt.Errorf("%w: add the public key to the git host (as a deploy key with write access)", err)
	}
	return err
}

// ignored tells whether a .gitignore on the way to the file p, or
// .git/info/exclude, ignores it.
func (r *Repo) ignored(p string) bool {
	var patterns []gitignore.Pattern
	read := func(file string, domain []string) {
		data, err := os.ReadFile(file)
		if err != nil {
			return
		}
		for _, line := range strings.Split(string(data), "\n") {
			line = strings.TrimRight(line, "\r")
			if strings.TrimSpace(line) != "" && !strings.HasPrefix(line, "#") {
				patterns = append(patterns, gitignore.ParsePattern(line, domain))
			}
		}
	}
	read(filepath.Join(r.Path, ".git", "info", "exclude"), nil)
	parts := strings.Split(p, "/")
	for i := range parts {
		read(filepath.Join(r.Path, filepath.Join(parts[:i]...), ".gitignore"), parts[:i])
	}
	return len(patterns) > 0 && gitignore.NewMatcher(patterns).Match(parts, false)
}
