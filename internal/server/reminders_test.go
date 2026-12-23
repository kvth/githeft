package server

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/service"
)

func TestReminders(t *testing.T) {
	dir := t.TempDir()
	c := client(t, dir)
	ctx := context.Background()
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "Home", Source: &v1.CreateNotebookRequest_Empty{Empty: true},
	}))
	if err != nil {
		t.Fatal(err)
	}
	id := nb.Msg.Id
	p := save(t, c, id, "", "# Bins\n\nPut them out.\n")
	save(t, c, id, "", "# Other\n")
	remind := func(value string) (*v1.Note, error) {
		res, err := c.UpdateNoteMeta(ctx, connect.NewRequest(&v1.UpdateNoteMetaRequest{NotebookId: id, Path: p, Remind: &value}))
		if err != nil {
			return nil, err
		}
		return res.Msg, nil
	}
	if _, err := remind("next week"); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("unreadable date: %v", err)
	}
	note, err := remind("2026-12-24 19:00 every week")
	if err != nil {
		t.Fatal(err)
	}
	if r := note.Summary.Reminder; r.GetHour() != 19 || r.GetUnit() != "week" || r.GetEvery() != 1 {
		t.Errorf("summary reminder = %v", r)
	}
	if !strings.Contains(note.Raw, "\nremind: 2026-12-24 19:00 every week\n") {
		t.Errorf("front matter:\n%s", note.Raw)
	}

	// A conflict copy would remind twice.
	nbDir := filepath.Join(dir, "notebooks", id)
	data, err := os.ReadFile(filepath.Join(nbDir, p))
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(nbDir, "bins.conflict-20261224.md"), data, 0o600); err != nil {
		t.Fatal(err)
	}

	svc, err := service.New(dir)
	if err != nil {
		t.Fatal(err)
	}
	list := svc.Reminders()
	if len(list) != 1 {
		t.Fatalf("reminders = %+v", list)
	}
	r := list[0]
	if r.ID != id+"/"+p || r.Title != "Bins" || r.NotebookName != "Home" || r.Excerpt != "Put them out." || r.Day != 24 {
		t.Errorf("reminder = %+v", r)
	}

	if note, err = remind(""); err != nil || note.Summary.Reminder != nil || strings.Contains(note.Raw, "remind:") {
		t.Errorf("removed: %v, %v", note, err)
	}
}
