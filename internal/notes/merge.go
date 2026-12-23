package notes

import (
	"slices"
	"strings"

	"gopkg.in/yaml.v3"

	"github.com/kvth/githeft/internal/merge"
)

// Merge merges two edits of a note, the front matter key by key (Align) and
// the rest line by line.
func Merge(base, ours, theirs string, o Options) (string, bool) {
	ours, theirs = Align(base, ours, theirs, o)
	return merge.Lines(base, ours, theirs)
}

// Align merges the front matter of two edits of a note key by key and
// gives both versions the result, so that merging or comparing them line by
// line only finds the keys both changed differently. Keys only one side
// changed take that side's value. When both changed the modified date, both
// get the later one (nearly every concurrent edit does that); when both
// changed the tags, the tags each side added or removed are added or
// removed. Keys keep the order ours has them in. Files without front matter
// on both sides, or with front matter that is not plain "key: value" YAML,
// come back unchanged.
func Align(base, ours, theirs string, o Options) (string, string) {
	od, td := Parse(ours), Parse(theirs)
	if !od.HasFront || !td.HasFront {
		return ours, theirs
	}
	bf, ok1 := frontKeys(Parse(base).Front)
	of, ok2 := frontKeys(od.Front)
	tf, ok3 := frontKeys(td.Front)
	if !ok1 || !ok2 || !ok3 {
		return ours, theirs
	}

	// Ours' keys, and theirs' new ones after the key they follow there.
	order := slices.Clone(of.keys)
	for i, k := range tf.keys {
		if _, ok := of.blocks[k]; ok {
			continue
		}
		at := 0
		for p := i - 1; p >= 0; p-- {
			if n := slices.Index(order, tf.keys[p]); n >= 0 {
				at = n + 1
				break
			}
		}
		order = slices.Insert(order, at, k)
	}

	oFront, tFront := of.head, tf.head
	for _, k := range order {
		bv, bok := bf.blocks[k]
		ov, ook := of.blocks[k]
		tv, tok := tf.blocks[k]
		switch {
		case ook == tok && ov == tv:
			tv = ov
		case ook == bok && ov == bv:
			ov, ook = tv, tok
		case tok == bok && tv == bv:
			tv, tok = ov, ook
		case ook && tok && k == o.modified():
			if later, ok := laterDate(k, ov, tv); ok {
				ov, tv = later, later
			}
		case k == o.Tags():
			ov = mergeTags(k, bv, ov, tv)
			tv, ook, tok = ov, ov != "", ov != ""
		}
		if ook {
			oFront += ov
		}
		if tok {
			tFront += tv
		}
	}
	od.Front, td.Front = oFront+of.tail, tFront+tf.tail
	return od.String(), td.String()
}

// front is front matter cut into its top-level keys.
type front struct {
	// head is what comes before the first key, tail the blank lines and
	// comments after the last value.
	head, tail string
	keys       []string
	// blocks has each key's lines: comments before it, the "key:" line
	// and its value's.
	blocks map[string]string
}

// frontKeys cuts front matter into its keys. ok is false for YAML it cannot
// cut that way, such as a key given twice.
func frontKeys(s string) (front, bool) {
	f := front{blocks: map[string]string{}}
	var cur string
	for _, l := range splitLines(s) {
		t := strings.TrimSpace(l)
		key, _, isKey := strings.Cut(l, ":")
		if isKey && l[0] != ' ' && l[0] != '\t' && l[0] != '-' && l[0] != '#' {
			key = strings.Trim(strings.TrimSpace(key), `"'`)
			if _, dup := f.blocks[key]; dup || key == "" {
				return f, false
			}
			cur = key
			f.keys = append(f.keys, key)
			f.blocks[key] = f.tail + l
			f.tail = ""
			continue
		}
		switch {
		case cur == "":
			f.head += l
		case t == "" || strings.HasPrefix(t, "#"):
			// Blank lines and comments go with the key after them, or
			// with the value when it goes on, or end the front matter.
			f.tail += l
		default:
			f.blocks[cur] += f.tail + l
			f.tail = ""
		}
	}
	// What YAML makes of it must be the same keys.
	values := Doc{Front: s, HasFront: true}.Values()
	if len(values) != len(f.keys) {
		return f, false
	}
	for _, k := range f.keys {
		if _, ok := values[k]; !ok {
			return f, false
		}
		if !strings.HasSuffix(f.blocks[k], "\n") {
			f.blocks[k] += "\n"
		}
	}
	return f, true
}

// value parses the lines of one key.
func value(block string) Doc {
	return Doc{Front: block, HasFront: true}
}

// laterDate returns the block of the two with the later date.
func laterDate(key, a, b string) (string, bool) {
	av, ok1 := value(a).Get(key)
	bv, ok2 := value(b).Get(key)
	if !ok1 || !ok2 {
		return "", false
	}
	at, _, ok1 := ParseTime(av)
	bt, _, ok2 := ParseTime(bv)
	if !ok1 || !ok2 {
		return "", false
	}
	if bt.After(at) {
		return b, true
	}
	return a, true
}

// mergeTags gives ours' tags with the ones theirs added and without the ones
// theirs removed, as the lines of the key; "" for no tags. A side's lines are
// kept when they already have the result.
func mergeTags(key, base, ours, theirs string) string {
	b, o, t := value(base).Tags(key), value(ours).Tags(key), value(theirs).Tags(key)
	var tags []string
	for _, tag := range o {
		if !slices.Contains(b, tag) || slices.Contains(t, tag) {
			tags = append(tags, tag)
		}
	}
	for _, tag := range t {
		if !slices.Contains(b, tag) && !slices.Contains(tags, tag) {
			tags = append(tags, tag)
		}
	}
	switch {
	case len(tags) == 0:
		return ""
	case sameSet(tags, o):
		return ours
	case sameSet(tags, t):
		return theirs
	}
	n := &yaml.Node{Kind: yaml.SequenceNode, Style: yaml.FlowStyle}
	for _, tag := range tags {
		n.Content = append(n.Content, &yaml.Node{Kind: yaml.ScalarNode, Value: tag})
	}
	out, err := yaml.Marshal(n)
	if err != nil {
		return ours
	}
	// Comments before the key stay.
	var lead string
	for _, l := range splitLines(ours) {
		if t := strings.TrimSpace(l); t != "" && !strings.HasPrefix(t, "#") {
			break
		}
		lead += l
	}
	return lead + key + ": " + strings.TrimSpace(string(out)) + "\n"
}

func sameSet(a, b []string) bool {
	if len(a) != len(b) {
		return false
	}
	for _, x := range a {
		if !slices.Contains(b, x) {
			return false
		}
	}
	return true
}
