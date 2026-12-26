package gitsync

import "testing"

// Compacting a clone, which has a pack already, and reading and syncing
// right after, in the same process.
func TestCompactWithPacks(t *testing.T) {
	a, b := setup(t)
	a.write("note.md", "x\ny\n")
	a.commit("Edit", "note.md")
	a.sync()
	b.sync()
	if _, err := b.repo.Revert(b.log("")[0].Hash, Signature{}); err != nil {
		t.Fatal(err)
	}
	b.sync()
	if st, _ := b.repo.Storage(); st.Packs < 1 {
		t.Fatalf("no pack to start with: %+v", st)
	}
	if err := b.repo.Compact(); err != nil {
		t.Fatal(err)
	}
	if st, _ := b.repo.Storage(); st.Packs != 1 || st.LooseObjects != 0 {
		t.Errorf("after %+v", st)
	}
	if len(b.log("")) < 3 {
		t.Errorf("history after compacting: %v", subjects(b.log("")))
	}
	b.write("other.md", "after compacting\n")
	b.commit("After", "other.md")
	b.sync()
	a.sync()
	if a.read("other.md") != "after compacting\n" {
		t.Errorf("synced %q", a.read("other.md"))
	}
}
