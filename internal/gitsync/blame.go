package gitsync

import (
	"container/heap"
	"context"
	"strings"

	"github.com/go-git/go-git/v5/plumbing"
	"github.com/go-git/go-git/v5/plumbing/object"
	"github.com/go-git/go-git/v5/utils/diff"
	"github.com/sergi/go-diff/diffmatchpatch"
)

// BlameRun is a run of lines one commit last changed.
type BlameRun struct {
	// The first line, from 0, and how many.
	Line, Count int
	// Index into the commits of the BlameResult; -1 for lines not
	// committed yet.
	Commit int
	// The file's path in that commit, when it differs.
	Path string
}

// BlameResult tells which commit last changed each line of a file.
type BlameResult struct {
	Runs []BlameRun
	// Newest first.
	Commits []CommitInfo
	// The history was cut off: the oldest commits may stand for older ones.
	CutOff bool
}

// blameMaxCommits keeps a blame of a long history from taking minutes:
// lines still open after that many commits go to the last ones seen.
const blameMaxCommits = 20000

// blameItem is a version of the file at a commit and which of its lines
// (by their index there) are the lines of the result still to place.
type blameItem struct {
	c     *object.Commit
	path  string
	blob  plumbing.Hash
	lines map[int]int
}

type blameQueue []*blameItem

func (q blameQueue) Len() int           { return len(q) }
func (q blameQueue) Less(i, j int) bool { return q[i].c.Committer.When.After(q[j].c.Committer.When) }
func (q blameQueue) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *blameQueue) Push(x any)        { *q = append(*q, x.(*blameItem)) }
func (q *blameQueue) Pop() any {
	old := *q
	it := old[len(old)-1]
	*q = old[:len(old)-1]
	return it
}

// Blame tells for each line of text, the file's content now, which commit
// last changed it, as git blame does: following the file through renames
// and moves, and into the merged branches its lines came from.
func (r *Repo) Blame(file string, text string) (BlameResult, error) {
	defer r.lock()()
	var res BlameResult
	lines := splitLines(text)
	owner := make([]*object.Commit, len(lines))
	ownerPath := make([]string, len(lines))

	head, err := r.repo.Head()
	var start *object.Commit
	if err == nil {
		start, err = r.repo.CommitObject(head.Hash())
	}
	queue := &blameQueue{}
	byKey := map[string]*blameItem{}
	add := func(c *object.Commit, path string, blob plumbing.Hash, lines map[int]int) {
		if len(lines) == 0 {
			return
		}
		key := c.Hash.String() + "\x00" + path
		if it := byKey[key]; it != nil {
			for k, v := range lines {
				it.lines[k] = v
			}
			return
		}
		it := &blameItem{c: c, path: path, blob: blob, lines: lines}
		byKey[key] = it
		heap.Push(queue, it)
	}
	if err == nil {
		if tree, err := start.Tree(); err == nil {
			if entry, err := tree.FindEntry(file); err == nil {
				committed, err := r.blob(entry.Hash)
				if err != nil {
					return res, err
				}
				// Lines that are as committed go to the history, the others
				// are new here.
				add(start, file, entry.Hash, matchLines(string(committed), text, nil))
			}
		}
	}

	visited := 0
	for queue.Len() > 0 {
		it := heap.Pop(queue).(*blameItem)
		delete(byKey, it.c.Hash.String()+"\x00"+it.path)
		visited++
		if visited > blameMaxCommits {
			r.place(it, owner, ownerPath)
			for queue.Len() > 0 {
				r.place(heap.Pop(queue).(*blameItem), owner, ownerPath)
			}
			res.CutOff = true
			break
		}
		cut, err := r.blameParents(it, add)
		if err != nil {
			return res, err
		}
		res.CutOff = res.CutOff || cut
		r.place(it, owner, ownerPath)
	}

	index := map[plumbing.Hash]int{}
	var commits []*object.Commit
	for _, c := range owner {
		if c == nil {
			continue
		}
		if _, ok := index[c.Hash]; !ok {
			index[c.Hash] = -1
			commits = append(commits, c)
		}
	}
	heapSort(commits)
	for i, c := range commits {
		index[c.Hash] = i
		res.Commits = append(res.Commits, describe(c))
	}
	for i := range lines {
		ci, p := -1, ""
		if c := owner[i]; c != nil {
			ci = index[c.Hash]
			if ownerPath[i] != file {
				p = ownerPath[i]
			}
		}
		if n := len(res.Runs); n > 0 && res.Runs[n-1].Commit == ci && res.Runs[n-1].Path == p {
			res.Runs[n-1].Count++
			continue
		}
		res.Runs = append(res.Runs, BlameRun{Line: i, Count: 1, Commit: ci, Path: p})
	}
	return res, nil
}

// place gives the lines it still has to its commit.
func (r *Repo) place(it *blameItem, owner []*object.Commit, ownerPath []string) {
	for _, out := range it.lines {
		owner[out] = it.c
		ownerPath[out] = it.path
	}
	it.lines = nil
}

// blameParents hands the lines of it that its parents had already on to
// them; what is left is its own. cut tells whether a parent is missing
// because the history was cut off.
func (r *Repo) blameParents(it *blameItem, add func(*object.Commit, string, plumbing.Hash, map[int]int)) (cut bool, err error) {
	type version struct {
		c    *object.Commit
		path string
		blob plumbing.Hash
	}
	var parents []version
	var tree *object.Tree
	for _, ph := range it.c.ParentHashes {
		p, err := r.repo.CommitObject(ph)
		if r.cut(err) {
			cut = true
			continue
		} else if err != nil {
			return cut, err
		}
		ptree, err := p.Tree()
		if err != nil {
			return cut, err
		}
		path := it.path
		entry, err := ptree.FindEntry(path)
		if err != nil {
			// Renamed or moved here?
			if tree == nil {
				if tree, err = it.c.Tree(); err != nil {
					return cut, err
				}
			}
			path = renamedFrom(ptree, tree, it.path)
			if path == "" {
				continue
			}
			if entry, err = ptree.FindEntry(path); err != nil {
				continue
			}
		}
		if entry.Hash == it.blob {
			// The same file there: all of it is the parent's.
			add(p, path, entry.Hash, it.lines)
			it.lines = nil
			return cut, nil
		}
		parents = append(parents, version{p, path, entry.Hash})
	}
	if len(parents) == 0 {
		return cut, nil
	}
	data, err := r.blob(it.blob)
	if err != nil {
		return cut, err
	}
	for _, v := range parents {
		if len(it.lines) == 0 {
			break
		}
		before, err := r.blob(v.blob)
		if err != nil {
			return cut, err
		}
		add(v.c, v.path, v.blob, matchLines(string(before), string(data), it.lines))
	}
	return cut, nil
}

// renamedFrom finds the path the file at path in tree had in parent, when
// it was renamed or moved, at least half the same as git counts it; "" if
// it was new.
func renamedFrom(parent, tree *object.Tree, path string) string {
	opts := *object.DefaultDiffTreeOptions
	opts.RenameScore = 50
	chs, err := object.DiffTreeWithOptions(context.Background(), parent, tree, &opts)
	if err != nil {
		return ""
	}
	for _, ch := range chs {
		if ch.To.Name == path && ch.From.Name != "" && ch.From.Name != path {
			return ch.From.Name
		}
	}
	return ""
}

// matchLines compares two versions of a file line by line. For the lines
// of after that before has too, it returns their index in before mapped to
// pending[their index in after], and takes them out of pending; with
// pending nil, to their index in after.
func matchLines(before, after string, pending map[int]int) map[int]int {
	out := map[int]int{}
	o, n := 0, 0
	for _, d := range diff.Do(before, after) {
		count := len(splitLines(d.Text))
		switch d.Type {
		case diffmatchpatch.DiffEqual:
			for k := 0; k < count; k++ {
				if pending == nil {
					out[o+k] = n + k
				} else if v, ok := pending[n+k]; ok {
					out[o+k] = v
					delete(pending, n+k)
				}
			}
			o, n = o+count, n+count
		case diffmatchpatch.DiffDelete:
			o += count
		case diffmatchpatch.DiffInsert:
			n += count
		}
	}
	return out
}

// splitLines splits a text into its lines, the line ends left out; a text
// ending in a line end has no empty line after it.
func splitLines(s string) []string {
	if s == "" {
		return nil
	}
	return strings.Split(strings.TrimSuffix(s, "\n"), "\n")
}

// heapSort sorts commits newest first.
func heapSort(commits []*object.Commit) {
	h := byTime(commits)
	heap.Init(&h)
	sorted := make([]*object.Commit, 0, len(commits))
	for h.Len() > 0 {
		sorted = append(sorted, heap.Pop(&h).(*object.Commit))
	}
	copy(commits, sorted)
}

// IsText tells text files, which have lines to blame, from binary ones.
func IsText(data []byte) bool { return text(data) }
