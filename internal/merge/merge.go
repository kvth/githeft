// Package merge does three-way merges of text files line by line, the way
// git merges files that both sides changed.
package merge

import (
	"strings"

	"github.com/sergi/go-diff/diffmatchpatch"
)

// Lines merges ours and theirs, both edited from base. ok is false when both
// changed the same lines differently; merged is then not usable.
func Lines(base, ours, theirs string) (merged string, ok bool) {
	if ours == theirs || theirs == base {
		return ours, true
	}
	if ours == base {
		return theirs, true
	}
	var out strings.Builder
	for _, c := range Chunks(base, ours, theirs) {
		switch c.Kind {
		case Conflict:
			return "", false
		case Theirs:
			write(&out, c.Theirs)
		default:
			write(&out, c.Ours)
		}
	}
	return out.String(), true
}

// Kind tells which side changed a chunk.
type Kind int

const (
	// Same: ours and theirs have the same lines, changed or not.
	Same Kind = iota
	// Ours: only ours changed the lines.
	Ours
	// Theirs: only theirs changed the lines.
	Theirs
	// Conflict: both changed them, differently.
	Conflict
)

// Chunk is a run of lines of the three versions, each line keeping its
// "\n". Same chunks have the lines in Ours (and Theirs).
type Chunk struct {
	Kind               Kind
	Base, Ours, Theirs []string
}

// Chunks splits ours and theirs, both edited from base, into the lines they
// share and the places one or both of them changed, in order.
func Chunks(base, ours, theirs string) []Chunk {
	b, o, t := split(base), split(ours), split(theirs)
	mo, mt := match(b, o), match(b, t)

	var out []Chunk
	add := func(c Chunk) {
		if n := len(out); n > 0 && c.Kind == Same && out[n-1].Kind == Same {
			out[n-1].Base = append(out[n-1].Base, c.Base...)
			out[n-1].Ours = append(out[n-1].Ours, c.Ours...)
			out[n-1].Theirs = append(out[n-1].Theirs, c.Theirs...)
			return
		}
		out = append(out, c)
	}
	i, j, k := 0, 0, 0
	for {
		// Lines all three agree on.
		i0, j0, k0 := i, j, k
		for i < len(b) && mo[i] == j && mt[i] == k {
			i, j, k = i+1, j+1, k+1
		}
		if i > i0 {
			add(Chunk{Kind: Same, Base: b[i0:i], Ours: o[j0:j], Theirs: t[k0:k]})
		}
		if i == len(b) && j == len(o) && k == len(t) {
			return out
		}
		// The next base line both sides kept ends the changed chunk.
		i2 := i
		for i2 < len(b) && (mo[i2] < 0 || mt[i2] < 0) {
			i2++
		}
		j2, k2 := len(o), len(t)
		if i2 < len(b) {
			j2, k2 = mo[i2], mt[i2]
		}
		c := Chunk{Base: b[i:i2], Ours: o[j:j2], Theirs: t[k:k2]}
		switch {
		case equal(c.Ours, c.Theirs):
			c.Kind = Same
		case equal(c.Ours, c.Base):
			c.Kind = Theirs
		case equal(c.Theirs, c.Base):
			c.Kind = Ours
		default:
			c.Kind = Conflict
		}
		add(c)
		i, j, k = i2, j2, k2
	}
}

// Compare splits two versions without a known base into the lines they
// share and the places they differ, which are all Conflict chunks.
func Compare(ours, theirs string) []Chunk {
	o, t := split(ours), split(theirs)
	m := match(o, t)
	var out []Chunk
	j := 0
	for i := 0; i < len(o) || j < len(t); {
		i0, j0 := i, j
		for i < len(o) && m[i] == j {
			i, j = i+1, j+1
		}
		if i > i0 {
			out = append(out, Chunk{Kind: Same, Ours: o[i0:i], Theirs: t[j0:j]})
		}
		i0, j0 = i, j
		for i < len(o) && m[i] < 0 {
			i++
		}
		if i < len(o) {
			j = m[i]
		} else {
			j = len(t)
		}
		if i > i0 || j > j0 {
			out = append(out, Chunk{Kind: Conflict, Ours: o[i0:i], Theirs: t[j0:j]})
		}
	}
	return out
}

// split cuts s into lines that keep their "\n".
func split(s string) []string {
	if s == "" {
		return nil
	}
	lines := strings.SplitAfter(s, "\n")
	if lines[len(lines)-1] == "" {
		lines = lines[:len(lines)-1]
	}
	return lines
}

// match maps each line of a to the line of b it is matched with in a
// longest common subsequence, or -1.
func match(a, b []string) []int {
	m := make([]int, len(a))
	for i := range m {
		m[i] = -1
	}
	dmp := diffmatchpatch.New()
	ra, rb, _ := dmp.DiffLinesToRunes(strings.Join(a, ""), strings.Join(b, ""))
	i, j := 0, 0
	for _, d := range dmp.DiffMainRunes(ra, rb, false) {
		n := len([]rune(d.Text))
		switch d.Type {
		case diffmatchpatch.DiffEqual:
			for x := 0; x < n; x++ {
				m[i+x] = j + x
			}
			i, j = i+n, j+n
		case diffmatchpatch.DiffDelete:
			i += n
		case diffmatchpatch.DiffInsert:
			j += n
		}
	}
	return m
}

func equal(a, b []string) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}

func write(out *strings.Builder, lines []string) {
	for _, l := range lines {
		out.WriteString(l)
	}
}
