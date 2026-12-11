package keep

import (
	"errors"
	"testing"
)

func TestParse(t *testing.T) {
	n, err := Parse([]byte(`{
		"color": "CERULEAN", "isTrashed": false, "isPinned": true, "isArchived": true,
		"title": "Groceries", "userEditedTimestampUsec": 1700000000000000,
		"createdTimestampUsec": 1690000000000000,
		"labels": [{"name": "Home stuff"}, {"name": "food"}],
		"listContent": [{"text": "Milk", "isChecked": false}, {"text": "Bread\n", "isChecked": true}],
		"attachments": [{"filePath": "abc.jpeg", "mimetype": "image/jpeg"}],
		"annotations": [{"title": "Shop", "url": "https://shop.example", "source": "WEBLINK"}]
	}`))
	if err != nil {
		t.Fatal(err)
	}
	if n.Color != "darkblue" || !n.Pinned || !n.Archived || n.Trashed {
		t.Fatalf("flags: %+v", n)
	}
	if len(n.Labels) != 2 || n.Labels[0] != "Home_stuff" {
		t.Fatalf("labels %q", n.Labels)
	}
	if n.Created.Unix() != 1690000000 || n.Edited.Unix() != 1700000000 {
		t.Fatalf("dates %v %v", n.Created, n.Edited)
	}
	want := "# Groceries\n\n- [ ] Milk\n- [x] Bread\n\n![Image](./abc.jpg)\n\n- [Shop](https://shop.example)\n"
	if got := n.Body([]string{"abc.jpg"}); got != want {
		t.Fatalf("body:\n%s\nwant:\n%s", got, want)
	}
}

func TestParseText(t *testing.T) {
	n, err := Parse([]byte(`{"isTrashed": true, "textContent": "See https://a.example\r\nok", "title": "",
		"userEditedTimestampUsec": 1700000000000000,
		"annotations": [{"url": "https://a.example"}]}`))
	if err != nil {
		t.Fatal(err)
	}
	if !n.Trashed || n.Items != nil || n.Created.IsZero() {
		t.Fatalf("%+v", n)
	}
	if got, want := n.Body(nil), "See https://a.example\nok\n"; got != want {
		t.Fatalf("body %q, want %q", got, want)
	}
}

func TestNotKeep(t *testing.T) {
	for _, data := range []string{`{"notebooks": []}`, `[1, 2]`, `nope`} {
		if _, err := Parse([]byte(data)); !errors.Is(err, ErrNotKeep) {
			t.Errorf("%s: %v", data, err)
		}
	}
}
