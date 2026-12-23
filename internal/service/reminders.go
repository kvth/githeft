package service

import (
	"io/fs"
	"path"
	"sort"
	"strings"

	"github.com/kvth/githeft/internal/notes"
)

// NoteReminder is a note's reminder with what its notification shows.
type NoteReminder struct {
	notes.Reminder
	// ID tells the reminders apart: the notebook and the note's path.
	ID       string `json:"id"`
	Notebook string `json:"notebook"`
	// NotebookName is the notebook's name, for the notification.
	NotebookName string `json:"notebookName"`
	Path         string `json:"path"`
	Title        string `json:"title"`
	Excerpt      string `json:"excerpt"`
}

// Reminders lists the reminders of the notes in every notebook, for the
// device to ring at their times. Conflict copies are left out, as they
// would remind a second time.
func (s *Service) Reminders() []NoteReminder {
	s.mu.Lock()
	var ids []string
	for _, nb := range s.cfg.Notebooks {
		ids = append(ids, nb.ID)
	}
	s.mu.Unlock()
	list := []NoteReminder{}
	for _, id := range ids {
		nb, b, err := s.notebook(id)
		if err != nil {
			continue
		}
		opts := noteOptions(nb)
		walk(nb.Path, extensions(nb), func(rel, full string, fi fs.FileInfo) {
			if strings.Contains(path.Base(rel), notes.ConflictMarker) {
				return
			}
			info, err := b.cache.get(rel, full, fi, opts(rel))
			if err != nil || info.Reminder == nil {
				return
			}
			list = append(list, NoteReminder{
				Reminder:     *info.Reminder,
				ID:           nb.ID + "/" + rel,
				Notebook:     nb.ID,
				NotebookName: nb.Name,
				Path:         rel,
				Title:        info.Title,
				Excerpt:      info.Excerpt,
			})
		}, nil)
	}
	sort.Slice(list, func(i, j int) bool { return list[i].ID < list[j].ID })
	return list
}
