package gitsync

import (
	"fmt"
	"sort"
	"strings"
	"unicode/utf8"

	"github.com/go-git/go-git/v5/plumbing"

	"github.com/kvth/githeft/internal/merge"
)

// RevertConflict tells which files a commit's changes cannot be taken back
// from, as they changed in the same places since.
type RevertConflict struct {
	Paths []string
}

func (e *RevertConflict) Error() string {
	return fmt.Sprintf("changed again since in the same places: %s", strings.Join(e.Paths, ", "))
}

// Revert undoes what the commit hash changed, compared with its first
// parent, in a new commit: added files go, deleted ones come back, renamed
// ones get their old name and edits are taken back line by line, keeping
// what changed since elsewhere in the files. When that is not possible for
// a file, nothing changes and the error is a *RevertConflict. A checked out
// older commit is left first. It returns the files that changed.
func (r *Repo) Revert(hash string, author Signature) ([]string, error) {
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
	var head plumbing.Hash
	if ref, err := r.repo.Head(); err == nil {
		head = ref.Hash()
	}
	now, err := r.files(head)
	if err != nil {
		return nil, err
	}
	chs, err := r.changes(c)
	if err != nil {
		return nil, err
	}
	// Files renamed or moved since go by their names now.
	since := map[string]string{}
	if !head.IsZero() {
		if hc, err := r.repo.CommitObject(head); err == nil {
			if moved, err := r.diffCommits(c, hc); err == nil {
				for _, ch := range moved {
					if ch.From.Name != "" && ch.To.Name != "" && ch.From.Name != ch.To.Name {
						since[ch.From.Name] = ch.To.Name
					}
				}
			}
		}
	}
	nameNow := func(name string) string {
		if n, ok := since[name]; ok {
			return n
		}
		return name
	}

	// What to write (nil removes), all worked out before anything changes.
	writes := map[string][]byte{}
	var conflicts []string
	// back takes the edit from before (the parent's version) to after (the
	// commit's) out of the file at path now.
	back := func(path string, before, after plumbing.Hash) ([]byte, bool) {
		cur := now[path]
		if cur == after {
			data, err := r.blob(before)
			return data, err == nil
		}
		b, errB := r.blob(before)
		a, errA := r.blob(after)
		n, errN := r.blob(cur)
		if errB != nil || errA != nil || errN != nil || !text(b) || !text(a) || !text(n) {
			return nil, false
		}
		merged, ok := merge.Lines(string(a), string(n), string(b))
		return []byte(merged), ok
	}
	for _, ch := range chs {
		from, to := ch.From.Name, ch.To.Name
		before, after := ch.From.TreeEntry.Hash, ch.To.TreeEntry.Hash
		switch {
		case from == "":
			// Added: goes again, unless it changed since.
			at := nameNow(to)
			if cur, ok := now[at]; ok {
				if cur != after {
					conflicts = append(conflicts, at)
					continue
				}
				writes[at] = nil
			}
		case to == "":
			// Deleted: comes back, unless there is something else there now.
			if cur, ok := now[from]; ok {
				if cur != before {
					conflicts = append(conflicts, from)
				}
				continue
			}
			data, err := r.blob(before)
			if err != nil {
				return nil, err
			}
			writes[from] = data
		default:
			// Edited, renamed or both; at is where the file is now.
			at := nameNow(to)
			if _, ok := now[at]; !ok {
				conflicts = append(conflicts, at)
				continue
			}
			data, ok := back(at, before, after)
			if !ok {
				conflicts = append(conflicts, at)
				continue
			}
			if from == to {
				// Only edited: the edit goes, the name it has now stays.
				writes[at] = data
				continue
			}
			if _, taken := now[from]; taken {
				conflicts = append(conflicts, from)
				continue
			}
			writes[at] = nil
			writes[from] = data
		}
	}
	if len(conflicts) > 0 {
		sort.Strings(conflicts)
		return nil, &RevertConflict{Paths: conflicts}
	}

	var changed []string
	for p, data := range writes {
		if data == nil {
			err = r.remove(p)
			r.pruneDirs(p)
		} else {
			err = r.write(p, data)
		}
		if err != nil {
			return changed, fmt.Errorf("%s: %w", p, err)
		}
		changed = append(changed, p)
	}
	sort.Strings(changed)
	paths, err := r.pending()
	if err != nil {
		return changed, err
	}
	if len(paths) == 0 {
		// It was undone already.
		return nil, nil
	}
	info := describe(c)
	msg := fmt.Sprintf("Undid “%s”\n\nThis takes back commit %s.", info.Subject, c.Hash)
	wt, err := r.repo.Worktree()
	if err != nil {
		return changed, err
	}
	if err := r.stage(wt, changed); err != nil {
		return changed, err
	}
	return changed, r.commit(wt, msg, author, nil)
}

// text tells files that can be merged line by line from binary ones.
func text(data []byte) bool {
	return utf8.Valid(data) && !strings.ContainsRune(string(data[:min(len(data), 8000)]), 0)
}
