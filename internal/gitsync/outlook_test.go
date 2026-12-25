package gitsync

import (
	"context"
	"os"
	"path/filepath"
	"testing"
)

func TestOutlook(t *testing.T) {
	a, b := setup(t)
	if out, err := b.repo.Outlook(10); err != nil || len(out.Pending)+len(out.Outgoing)+len(out.Incoming) != 0 {
		t.Fatalf("fresh clone: %+v %v", out, err)
	}

	// a pushes two commits; b sees them once it fetches.
	a.write("note.md", "changed\n")
	a.sync()
	a.write("new.md", "new\n")
	a.sync()
	if b.repo.Behind() != 0 {
		t.Errorf("behind before fetching: %d", b.repo.Behind())
	}
	if err := b.repo.Fetch(context.Background(), b.rem); err != nil {
		t.Fatal(err)
	}
	if b.repo.Behind() != 2 {
		t.Errorf("behind %d, want 2", b.repo.Behind())
	}

	// b changes, adds and deletes files, and commits one change.
	b.write("other.md", "edited\n")
	b.write("added.md", "added\n")
	if err := os.Remove(filepath.Join(b.repo.Path, "note.md")); err != nil {
		t.Fatal(err)
	}
	b.write("committed.md", "c\n")
	if err := b.repo.Commit("Committed", Signature{}, "committed.md"); err != nil {
		t.Fatal(err)
	}
	out, err := b.repo.Outlook(1)
	if err != nil {
		t.Fatal(err)
	}
	want := []Change{{Path: "added.md", Kind: Added}, {Path: "note.md", Kind: Deleted}, {Path: "other.md", Kind: Modified}}
	if len(out.Pending) != len(want) {
		t.Fatalf("pending %+v", out.Pending)
	}
	for i, w := range want {
		if out.Pending[i].Path != w.Path || out.Pending[i].Kind != w.Kind {
			t.Errorf("pending %d: %+v, want %+v", i, out.Pending[i], w)
		}
	}
	if len(out.Outgoing) != 1 || out.Outgoing[0].Subject != "Committed" || !out.Outgoing[0].Local || out.MoreOutgoing {
		t.Errorf("outgoing %+v more %v", out.Outgoing, out.MoreOutgoing)
	}
	if out.Outgoing[0].Files != 1 || out.Outgoing[0].Additions != 1 {
		t.Errorf("outgoing counts %+v", out.Outgoing[0])
	}
	// The newest first, and one more than the limit.
	if len(out.Incoming) != 1 || out.Incoming[0].Local || !out.MoreIncoming {
		t.Errorf("incoming %+v more %v", out.Incoming, out.MoreIncoming)
	}
	if out, _ := b.repo.Outlook(10); len(out.Incoming) != 2 || out.MoreIncoming {
		t.Errorf("incoming with room %+v", out.Incoming)
	}

	b.sync()
	if out, _ := b.repo.Outlook(10); len(out.Pending)+len(out.Outgoing)+len(out.Incoming) != 0 {
		t.Errorf("after the sync: %+v", out)
	}
	if b.repo.Ahead() != 0 || b.repo.Behind() != 0 {
		t.Errorf("after the sync: ahead %d behind %d", b.repo.Ahead(), b.repo.Behind())
	}
}
