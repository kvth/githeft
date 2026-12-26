package service

import (
	"errors"
	"os"
	"path"
	"regexp"
	"regexp/syntax"
	"strings"

	"github.com/kvth/githeft/internal/notes"
)

// A search of the notes, as typed: words that must all be found (in the
// path, the title or the text, any case), "a phrase" found as it is,
// /a regex/, -word for notes without it, OR between alternatives and
// brackets around them. A word, phrase or regex after tag:, path:, file:,
// title: or content: looks only there.
type search interface {
	match(d *searchDoc) bool
}

// searchDoc is a note being searched; its text is read when needed.
type searchDoc struct {
	rel, full string
	info      notes.Info
	text      *string
}

func (d *searchDoc) content() string {
	if d.text == nil {
		data, _ := os.ReadFile(d.full)
		s := string(data)
		d.text = &s
	}
	return *d.text
}

type (
	allOf  []search
	anyOf  []search
	negate struct{ s search }
	// term is one word, phrase or regex, in a field or anywhere.
	term struct {
		field string
		text  string // lower case
		re    *regexp.Regexp
	}
)

func (a allOf) match(d *searchDoc) bool {
	for _, s := range a {
		if !s.match(d) {
			return false
		}
	}
	return true
}

func (a anyOf) match(d *searchDoc) bool {
	for _, s := range a {
		if s.match(d) {
			return true
		}
	}
	return false
}

func (n negate) match(d *searchDoc) bool { return !n.s.match(d) }

func (t term) found(s string) bool {
	if t.re != nil {
		return t.re.MatchString(s)
	}
	return strings.Contains(strings.ToLower(s), t.text)
}

func (t term) match(d *searchDoc) bool {
	switch t.field {
	case "tag":
		for _, tag := range d.info.Tags {
			if t.re != nil {
				if t.re.MatchString(tag) {
					return true
				}
			} else if notes.TagMatches(tag, strings.TrimPrefix(t.text, "#")) {
				return true
			}
		}
		return false
	case "path":
		return t.found(d.rel)
	case "file":
		return t.found(path.Base(d.rel))
	case "title":
		return t.found(d.info.Title)
	case "content":
		return t.found(d.content())
	}
	return t.found(d.rel) || t.found(d.info.Title) || t.found(d.content())
}

var searchFields = map[string]bool{"tag": true, "path": true, "file": true, "title": true, "content": true}

// searchToken is a piece of a search: a bracket, OR, or a term with what
// goes before it.
type searchToken struct {
	open, close, or bool
	not             bool
	t               term
}

// parseSearch reads a search; nil for one that asks for nothing. Regexes
// ignore case unless they start with (?-i).
func parseSearch(q string) (search, error) {
	tokens, err := tokenizeSearch(q)
	if err != nil {
		return nil, err
	}
	p := &searchParser{tokens: tokens}
	var s search
	for p.at < len(p.tokens) {
		// A ) without its ( is skipped.
		if next := p.expr(); next != nil {
			if s == nil {
				s = next
			} else {
				s = allOf{s, next}
			}
		} else {
			p.at++
		}
	}
	return s, nil
}

func tokenizeSearch(q string) ([]searchToken, error) {
	var tokens []searchToken
	r := []rune(q)
	for i := 0; i < len(r); {
		c := r[i]
		switch {
		case c == ' ' || c == '\t' || c == '\n':
			i++
			continue
		case c == '(':
			tokens = append(tokens, searchToken{open: true})
			i++
			continue
		case c == ')':
			tokens = append(tokens, searchToken{close: true})
			i++
			continue
		}
		tok := searchToken{}
		if c == '-' && i+1 < len(r) && r[i+1] != ' ' && r[i+1] != '-' {
			tok.not = true
			i++
			if r[i] == '(' {
				// -( … ) leaves out what the group finds.
				tokens = append(tokens, searchToken{open: true, not: true})
				i++
				continue
			}
		}
		// field:
		for f := range searchFields {
			if strings.HasPrefix(strings.ToLower(string(r[i:min(len(r), i+len(f)+1)])), f+":") && i+len(f)+1 < len(r) && r[i+len(f)+1] != ' ' {
				tok.t.field = f
				i += len(f) + 1
				break
			}
		}
		switch {
		case r[i] == '"':
			j := i + 1
			for j < len(r) && r[j] != '"' {
				j++
			}
			tok.t.text = strings.ToLower(string(r[i+1 : j]))
			i = min(j+1, len(r))
		case r[i] == '/' && closingSlash(r, i+1) > 0:
			j := closingSlash(r, i+1)
			expr := strings.ReplaceAll(string(r[i+1:j]), `\/`, "/")
			if !strings.HasPrefix(expr, "(?-i)") {
				expr = "(?i)" + expr
			}
			re, err := regexp.Compile(expr)
			if err != nil {
				return nil, invalid("the regular expression /%s/ is not valid: %v", string(r[i+1:j]), regexError(err))
			}
			tok.t.re = re
			i = j + 1
		default:
			j := i
			for j < len(r) && r[j] != ' ' && r[j] != '\t' && r[j] != '\n' && r[j] != ')' && (r[j] != '(' || j == i) {
				j++
			}
			word := string(r[i:j])
			i = j
			if word == "OR" && !tok.not && tok.t.field == "" {
				tokens = append(tokens, searchToken{or: true})
				continue
			}
			tok.t.text = strings.ToLower(word)
		}
		if tok.t.text == "" && tok.t.re == nil {
			continue // "" or tag:""
		}
		tokens = append(tokens, tok)
	}
	return tokens, nil
}

// closingSlash finds the / that ends a regex starting at i, or -1.
func closingSlash(r []rune, i int) int {
	for j := i; j < len(r); j++ {
		if r[j] == '\\' {
			j++
			continue
		}
		if r[j] == '/' {
			if j == i {
				return -1 // "//" is no regex
			}
			return j
		}
	}
	return -1
}

func regexError(err error) string {
	var e *syntax.Error
	if errors.As(err, &e) {
		return string(e.Code)
	}
	return err.Error()
}

type searchParser struct {
	tokens []searchToken
	at     int
}

// expr reads alternatives: terms one after the other, OR between them.
func (p *searchParser) expr() search {
	var alts anyOf
	for {
		if s := p.seq(); s != nil {
			alts = append(alts, s)
		}
		if p.at < len(p.tokens) && p.tokens[p.at].or {
			p.at++
			continue
		}
		break
	}
	switch len(alts) {
	case 0:
		return nil
	case 1:
		return alts[0]
	}
	return alts
}

// seq reads terms that must all match, up to an OR or a ).
func (p *searchParser) seq() search {
	var all allOf
	for p.at < len(p.tokens) {
		tok := p.tokens[p.at]
		if tok.or || tok.close {
			break
		}
		p.at++
		var s search
		if tok.open {
			s = p.expr()
			if p.at < len(p.tokens) && p.tokens[p.at].close {
				p.at++
			}
			if s == nil {
				continue
			}
		} else {
			s = tok.t
		}
		if tok.not {
			s = negate{s}
		}
		all = append(all, s)
	}
	switch len(all) {
	case 0:
		return nil
	case 1:
		return all[0]
	}
	return all
}
