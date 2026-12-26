package service

import (
	"testing"

	"github.com/kvth/githeft/internal/notes"
)

func TestSearch(t *testing.T) {
	docs := map[string]*searchDoc{
		"a": {rel: "work/Plans.md", info: notes.Info{Title: "Plans for 2027", Tags: []string{"work", "projects/garden"}}, text: ptr("# Plans for 2027\n\nBuy seeds, dig the beds.\nCall Anna.\n")},
		"b": {rel: "home/shopping.md", info: notes.Info{Title: "Shopping", Tags: []string{"home"}}, text: ptr("# Shopping\n\nseeds, bread, milk\n")},
		"c": {rel: "journal/2026-12-26.md", info: notes.Info{Title: "Saturday"}, text: ptr("Dug the beds with Anna in the garden. Phone 555-1234.\n")},
	}
	for _, c := range []struct {
		q    string
		want string
	}{
		{"seeds", "ab"},
		{"SEEDS beds", "a"},
		{`"dig the beds"`, "a"},
		{`"the beds"`, "ac"},
		{"anna -seeds", "c"},
		{"tag:work", "a"},
		{"tag:#projects", "a"},
		{"tag:projects/garden", "a"},
		{"-tag:work seeds", "b"},
		{"path:journal", "c"},
		{"file:shopping", "b"},
		{"file:work", ""},
		{"title:saturday", "c"},
		{"title:seeds", ""},
		{"content:journal", ""},
		{"milk OR anna", "abc"},
		{"bread OR (garden beds)", "bc"},
		{"seeds -(dig OR milk)", ""},
		{"-(dig OR milk)", "c"},
		{`/\d{3}-\d{4}/`, "c"},
		{`/^call/`, ""},
		{`/(?m)^call/`, "a"},
		{`/(?-i)Anna/ /(?-i)anna/`, ""},
		{`path:/^home\//`, "b"},
		{`tag:/^pro/`, "a"},
		{"c++", ""},
		{"https://example.com", ""},
		{"OR", "abc"},
		{"()", "abc"},
		{"seeds)", "ab"},
		{`"" tag:`, ""},
	} {
		s, err := parseSearch(c.q)
		if err != nil {
			t.Errorf("%q: %v", c.q, err)
			continue
		}
		got := ""
		for _, k := range []string{"a", "b", "c"} {
			if s == nil || s.match(docs[k]) {
				got += k
			}
		}
		if got != c.want {
			t.Errorf("%q found %q, want %q", c.q, got, c.want)
		}
	}
	if _, err := parseSearch("/a(b/"); err == nil {
		t.Error("an invalid regex is no error")
	}
}

func ptr(s string) *string { return &s }
