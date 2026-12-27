package spell

import (
	"slices"
	"strings"
	"time"
	"unicode"
	"unicode/utf8"
)

// Suggest returns up to max spellings for a word that is spelled wrong,
// the likeliest first: the word with its common mistakes (the
// dictionary's replacement table), with two letters swapped, one left out,
// one replaced or one added, as two words, then dictionary words that look
// like it. They keep the word's capitalisation.
func (d *Dict) Suggest(word string, max int) []string {
	word = d.input(word)
	if word == "" || max <= 0 {
		return nil
	}
	deadline := time.Now().Add(1500 * time.Millisecond)
	late := func() bool { return time.Now().After(deadline) }
	// Edits of the word as written, which the check also tries in lower
	// case; a word in capitals as a capitalised one.
	ct := captype(word)
	base := word
	if ct == allCap {
		base = capitalize(strings.ToLower(word))
	}
	type cand struct {
		word  string
		rank  int // 0 for the likeliest kinds of mistakes
		score int // letter pairs in common with the word
	}
	var found []cand
	seen := map[string]bool{word: true}
	try := func(c string, rank int) {
		if seen[c] || late() {
			return
		}
		seen[c] = true
		if d.good(c) {
			found = append(found, cand{c, rank, pairsInCommon(base, c)})
		}
	}

	// Capitals (paris -> Paris), the common mistakes of the language, and
	// letters swapped.
	try(capitalize(base), 0)
	try(strings.ToLower(base), 0)
	rs := []rune(base)
	for _, r := range d.rep {
		for i := 0; ; {
			j := strings.Index(base[i:], r[0])
			if j < 0 {
				break
			}
			try(base[:i+j]+r[1]+base[i+j+len(r[0]):], 0)
			i += j + 1
		}
	}
	for i := 0; i+1 < len(rs); i++ {
		if rs[i] != rs[i+1] {
			c := slices.Clone(rs)
			c[i], c[i+1] = c[i+1], c[i]
			try(string(c), 0)
		}
	}
	// One letter too many, wrong or missing.
	for i := range rs {
		try(string(rs[:i])+string(rs[i+1:]), 1)
	}
	letters := d.try
	if len(letters) == 0 {
		letters = []rune("esianrtolcdugmphbyfvkwz")
	}
	for i := range rs {
		for _, t := range letters {
			if t != rs[i] && unicode.IsUpper(t) == unicode.IsUpper(rs[i]) {
				try(string(rs[:i])+string(t)+string(rs[i+1:]), 1)
			}
		}
	}
	for i := 0; i <= len(rs); i++ {
		for _, t := range letters {
			if !unicode.IsUpper(t) || i == 0 {
				try(string(rs[:i])+string(t)+string(rs[i:]), 1)
			}
		}
	}
	slices.SortStableFunc(found, func(a, b cand) int {
		if a.rank != b.rank {
			return a.rank - b.rank
		}
		return b.score - a.score
	})
	var out []string
	for _, c := range found {
		if len(out) < max {
			out = append(out, c.word)
		}
	}
	// Words that look like it.
	if len(out) < max && !late() {
		for _, c := range d.similar(base, max-len(out)+4, deadline) {
			if ct == initCap {
				c = capitalize(c)
			}
			if len(out) < max && !seen[c] {
				seen[c] = true
				if d.good(c) {
					out = append(out, c)
				}
			}
		}
	}
	// Two words written as one.
	for i := 2; i+2 <= len(rs) && len(out) < max && !late(); i++ {
		a, b := string(rs[:i]), string(rs[i:])
		if d.good(a) && d.good(b) {
			out = append(out, a+" "+b)
		}
	}
	unique := out[:0]
	seenOut := map[string]bool{}
	for _, s := range out {
		if ct == allCap {
			s = strings.ToUpper(s)
		}
		if !seenOut[s] {
			seenOut[s] = true
			unique = append(unique, s)
		}
	}
	return unique
}

// pairsInCommon counts the pairs of neighbouring letters of b that a has
// too, ignoring case.
func pairsInCommon(a, b string) int {
	pairs := func(s string) map[[2]rune]int {
		rs := []rune(strings.ToLower(s))
		m := map[[2]rune]int{}
		for i := 0; i+1 < len(rs); i++ {
			m[[2]rune{rs[i], rs[i+1]}]++
		}
		return m
	}
	pa, n := pairs(a), 0
	for p, c := range pairs(b) {
		n += min(c, pa[p])
	}
	return n
}

// good tells a word right that may be suggested.
func (d *Dict) good(w string) bool {
	f := d.spell(w)
	return f != nil && !f.has(d.noSuggest)
}

// similar finds dictionary words close to w: at most two letters
// different, the closest first.
func (d *Dict) similar(w string, n int, deadline time.Time) []string {
	n0 := utf8.RuneCountInString(w)
	lw := []rune(strings.ToLower(w))
	type cand struct {
		word string
		dist int
	}
	var best []cand
	i := 0
	for word, homs := range d.words {
		if i++; i%4096 == 0 && time.Now().After(deadline) {
			break
		}
		l := utf8.RuneCountInString(word)
		if l < n0-2 || l > n0+2 {
			continue
		}
		usable := false
		for _, f := range homs {
			if !f.has(d.needAffix) && !f.has(d.onlyInCompound) && !f.has(d.forbidden) && !f.has(d.noSuggest) {
				usable = true
			}
		}
		if !usable {
			continue
		}
		dist := distance(lw, []rune(strings.ToLower(word)), 2)
		if dist > 2 {
			continue
		}
		best = append(best, cand{word, dist})
	}
	slices.SortFunc(best, func(a, b cand) int {
		if a.dist != b.dist {
			return a.dist - b.dist
		}
		return strings.Compare(a.word, b.word)
	})
	var out []string
	for _, c := range best {
		if len(out) == n {
			break
		}
		out = append(out, c.word)
	}
	return out
}

// distance is the edit distance of a and b, swaps of neighbours counting
// one, or limit+1 once it is more than limit.
func distance(a, b []rune, limit int) int {
	if abs(len(a)-len(b)) > limit {
		return limit + 1
	}
	prev2 := make([]int, len(b)+1)
	prev := make([]int, len(b)+1)
	cur := make([]int, len(b)+1)
	for j := range prev {
		prev[j] = j
	}
	for i := 1; i <= len(a); i++ {
		cur[0] = i
		low := cur[0]
		for j := 1; j <= len(b); j++ {
			cost := 1
			if a[i-1] == b[j-1] {
				cost = 0
			}
			v := min(prev[j]+1, cur[j-1]+1, prev[j-1]+cost)
			if i > 1 && j > 1 && a[i-1] == b[j-2] && a[i-2] == b[j-1] {
				v = min(v, prev2[j-2]+1)
			}
			cur[j] = v
			low = min(low, v)
		}
		if low > limit {
			return limit + 1
		}
		prev2, prev, cur = prev, cur, prev2
	}
	return prev[len(b)]
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

// Distance is how many letters two words differ by (a swap of neighbours
// counts one), ignoring case; past 3 it is 4.
func Distance(a, b string) int {
	return distance([]rune(strings.ToLower(a)), []rune(strings.ToLower(b)), 3)
}
