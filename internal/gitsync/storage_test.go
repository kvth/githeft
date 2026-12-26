package gitsync

import (
	"fmt"
	"testing"
)

func TestCompact(t *testing.T) {
	a, b := setup(t)
	for i := range 20 {
		name := fmt.Sprintf("n%d.md", i)
		a.write(name, fmt.Sprintf("note %d\n", i))
		a.commit("Added "+name, name)
	}
	before, err := a.repo.Storage()
	if err != nil || before.LooseObjects < 60 || before.Total == 0 {
		t.Fatalf("before %+v %v", before, err)
	}
	if err := a.repo.Compact(); err != nil {
		t.Fatal(err)
	}
	after, _ := a.repo.Storage()
	if after.LooseObjects != 0 || after.Packs != 1 || after.Total >= before.Total {
		t.Errorf("after %+v, before %+v", after, before)
	}
	// Everything is still there, and syncs.
	if got := len(a.log("")); got != 21 {
		t.Errorf("%d commits", got)
	}
	if data, err := a.repo.FileAt(a.log("")[20].Hash, "other.md"); err != nil || string(data) != "other\n" {
		t.Errorf("oldest file %q %v", data, err)
	}
	a.write("n0.md", "changed\n")
	a.commit("Changed n0", "n0.md")
	a.sync()
	b.sync()
	if got := b.read("n19.md"); got != "note 19\n" || b.read("n0.md") != "changed\n" {
		t.Errorf("synced %q", got)
	}
}
