package gitsync

import (
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/go-git/go-git/v5"
)

// Storage is what a repository takes on disk, in bytes: its history (the
// .git folder), with the objects stored one by one and in packs.
type Storage struct {
	Total, Loose, Packed int64
	LooseObjects, Packs  int
}

// CompactAt is the number of loose objects from which compacting pays off.
const CompactAt = 2000

// Storage tells what the repository takes on disk.
func (r *Repo) Storage() (Storage, error) {
	var st Storage
	gitDir := filepath.Join(r.Path, ".git")
	objects := filepath.Join(gitDir, "objects")
	err := filepath.WalkDir(gitDir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return nil
		}
		fi, err := d.Info()
		if err != nil {
			return nil
		}
		st.Total += fi.Size()
		rel, _ := filepath.Rel(objects, p)
		rel = filepath.ToSlash(rel)
		switch dir, _, _ := strings.Cut(rel, "/"); {
		case strings.HasPrefix(rel, ".."):
		case dir == "pack":
			st.Packed += fi.Size()
			if strings.HasSuffix(rel, ".pack") {
				st.Packs++
			}
		case len(dir) == 2:
			st.Loose += fi.Size()
			st.LooseObjects++
		}
		return nil
	})
	return st, err
}

// Compact does what git gc does: packs all objects into one file, removes
// the ones stored one by one, and those nothing refers to any more once
// they are two weeks old, and packs the refs.
func (r *Repo) Compact() error {
	defer r.lock()()
	err := r.repo.RepackObjects(&git.RepackConfig{})
	// go-git keeps the packs it just deleted in its index and fails to read
	// objects from them: the repository opens anew, with the new pack. It
	// has every object, also when repacking failed after writing it.
	if fresh, openErr := git.PlainOpen(r.Path); openErr == nil {
		r.repo = fresh
	}
	if err != nil {
		return err
	}
	if err := r.repo.Prune(git.PruneOptions{
		OnlyObjectsOlderThan: time.Now().Add(-14 * 24 * time.Hour),
		Handler:              r.repo.DeleteObject,
	}); err != nil {
		return err
	}
	if s, ok := r.repo.Storer.(interface{ PackRefs() error }); ok {
		if err := s.PackRefs(); err != nil {
			return err
		}
	}
	// Folders of loose objects left empty.
	entries, _ := os.ReadDir(filepath.Join(r.Path, ".git", "objects"))
	for _, e := range entries {
		if e.IsDir() && len(e.Name()) == 2 {
			os.Remove(filepath.Join(r.Path, ".git", "objects", e.Name()))
		}
	}
	return nil
}
