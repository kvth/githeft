package service

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"testing"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/gitsync"
)

// The benchmarks run on a notebook of GITHEFT_BENCH_NOTES notes (2000 by
// default) in folders of 100, each with front matter, tags and links, the
// whole notebook committed:
//
//	go test ./internal/service -run '^$' -bench . -benchtime 5x

func benchNotes() int {
	if n, err := strconv.Atoi(os.Getenv("GITHEFT_BENCH_NOTES")); err == nil && n > 0 {
		return n
	}
	return 2000
}

func benchNote(i int) string {
	body := ""
	for p := 0; p < 6; p++ {
		body += fmt.Sprintf("Paragraph %d of note %d, with some words to read and a #topic%d tag, "+
			"a link to [[Note %d]] and one to [another](../folder%02d/note_%04d.md). "+
			"Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor.\n\n",
			p, i, i%17, (i*7+p)%2000, (i+p)%20, (i*3+p)%2000)
	}
	return fmt.Sprintf("---\ntitle: Note %d\ntags: [work, idea%d]\ncreated: 2025-01-02T10:00:00+01:00\n"+
		"modified: 2025-03-04T11:00:00+01:00\n---\n\n# Note %d\n\n%s", i, i%31, i, body)
}

// benchNotebook makes a service with one notebook of n notes, committed.
func benchNotebook(b *testing.B, n int) (*Service, string, *book) {
	b.Helper()
	s, err := New(b.TempDir())
	if err != nil {
		b.Fatal(err)
	}
	ctx := context.Background()
	created, err := s.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "bench", Source: &v1.CreateNotebookRequest_Empty{Empty: true}, Author: &v1.Author{Name: "Bench"},
	}))
	if err != nil {
		b.Fatal(err)
	}
	id := created.Msg.Id
	nb, bk, err := s.notebook(id)
	if err != nil {
		b.Fatal(err)
	}
	for i := 0; i < n; i++ {
		rel := filepath.Join(fmt.Sprintf("folder%02d", i/100), fmt.Sprintf("note_%04d.md", i))
		full := filepath.Join(nb.Path, rel)
		os.MkdirAll(filepath.Dir(full), 0o755)
		if err := os.WriteFile(full, []byte(benchNote(i)), 0o644); err != nil {
			b.Fatal(err)
		}
	}
	if _, err := bk.repo.CommitAll("Notes", gitsync.Signature{Name: "Bench", Email: "bench@example.com"}); err != nil {
		b.Fatal(err)
	}
	return s, id, bk
}

func BenchmarkListNotesCold(b *testing.B) {
	s, id, bk := benchNotebook(b, benchNotes())
	req := &v1.ListNotesRequest{NotebookId: id, Recursive: true}
	b.ResetTimer()
	for b.Loop() {
		bk.cache.reset()
		if _, err := s.ListNotes(context.Background(), connect.NewRequest(req)); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkListNotesWarm(b *testing.B) {
	s, id, _ := benchNotebook(b, benchNotes())
	req := &v1.ListNotesRequest{NotebookId: id, Recursive: true}
	s.ListNotes(context.Background(), connect.NewRequest(req))
	b.ResetTimer()
	for b.Loop() {
		if _, err := s.ListNotes(context.Background(), connect.NewRequest(req)); err != nil {
			b.Fatal(err)
		}
	}
}

// A word in the bodies: every note's text is read.
func BenchmarkSearchWarm(b *testing.B) {
	s, id, _ := benchNotebook(b, benchNotes())
	req := &v1.ListNotesRequest{NotebookId: id, Recursive: true, Query: "eiusmod"}
	s.ListNotes(context.Background(), connect.NewRequest(&v1.ListNotesRequest{NotebookId: id, Recursive: true}))
	b.ResetTimer()
	for b.Loop() {
		if _, err := s.ListNotes(context.Background(), connect.NewRequest(req)); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkListTagsCold(b *testing.B) {
	s, id, bk := benchNotebook(b, benchNotes())
	req := &v1.ListTagsRequest{NotebookId: id}
	b.ResetTimer()
	for b.Loop() {
		bk.cache.reset()
		if _, err := s.ListTags(context.Background(), connect.NewRequest(req)); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkBacklinksCold(b *testing.B) {
	s, id, bk := benchNotebook(b, benchNotes())
	req := &v1.GetBacklinksRequest{NotebookId: id, Path: "folder00/note_0001.md"}
	b.ResetTimer()
	for b.Loop() {
		bk.cache.reset()
		if _, err := s.GetBacklinks(context.Background(), connect.NewRequest(req)); err != nil {
			b.Fatal(err)
		}
	}
}

// The uncommitted changes, as the drawer shows them: git status.
func BenchmarkPending(b *testing.B) {
	_, _, bk := benchNotebook(b, benchNotes())
	b.ResetTimer()
	for b.Loop() {
		if _, err := bk.repo.Pending(); err != nil {
			b.Fatal(err)
		}
	}
}

// keepNote is a note as Google Takeout exports it from Keep.
func keepNote(i int) []byte {
	return fmt.Appendf(nil, `{"color": "DEFAULT", "isTrashed": false, "isPinned": %t, "isArchived": false,
		"title": "Keep note %d", "userEditedTimestampUsec": %d, "createdTimestampUsec": %d,
		"labels": [{"name": "keep"}, {"name": "label%d"}],
		"textContent": "Something to remember, number %d.\nWith a second line and a link https://example.com/%d"}`,
		i%10 == 0, i, 1700000000000000+int64(i)*1000000, 1690000000000000+int64(i)*1000000, i%7, i, i)
}

// Importing GITHEFT_BENCH_KEEP Keep notes (300 by default) into the
// notebook, one commit.
func BenchmarkImportKeep(b *testing.B) {
	k := 300
	if n, err := strconv.Atoi(os.Getenv("GITHEFT_BENCH_KEEP")); err == nil && n > 0 {
		k = n
	}
	req := &v1.ImportKeepRequest{Folder: "keep"}
	for i := 0; i < k; i++ {
		req.Files = append(req.Files, &v1.NamedFile{Name: fmt.Sprintf("Takeout/Keep/note%d.json", i), Data: keepNote(i)})
	}
	for b.Loop() {
		b.StopTimer()
		s, id, _ := benchNotebook(b, benchNotes())
		req.NotebookId = id
		b.StartTimer()
		res, err := s.ImportKeep(context.Background(), connect.NewRequest(req))
		if err != nil {
			b.Fatal(err)
		}
		if int(res.Msg.Imported) != k {
			b.Fatalf("imported %d of %d", res.Msg.Imported, k)
		}
	}
}
