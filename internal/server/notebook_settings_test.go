package server

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"
	"github.com/go-git/go-git/v5"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/gen/githeft/v1/githeftv1connect"
)

func TestSharedNoteSettings(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	bare := filepath.Join(dir, "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}
	clone := func(c githeftv1connect.GitheftClient, who string) *v1.Notebook {
		t.Helper()
		nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
			Name:   "Notes",
			Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: &v1.Remote{Url: "file://" + bare}},
			Author: &v1.Author{Name: who, Email: who + "@example.com"},
		}))
		if err != nil {
			t.Fatal(err)
		}
		return nb.Msg
	}
	update := func(c githeftv1connect.GitheftClient, nb *v1.Notebook, replace bool) *v1.Notebook {
		t.Helper()
		res, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: nb, ReplaceSharedSettings: replace}))
		if err != nil {
			t.Fatal(err)
		}
		return res.Msg
	}
	sync := func(c githeftv1connect.GitheftClient, nb *v1.Notebook) *v1.SyncStatus {
		t.Helper()
		st, err := c.Sync(ctx, connect.NewRequest(&v1.SyncRequest{NotebookId: nb.Id}))
		if err != nil || st.Msg.Error != "" {
			t.Fatalf("sync: %v %v", st, err)
		}
		return st.Msg
	}
	get := func(c githeftv1connect.GitheftClient, id string) *v1.Notebook {
		t.Helper()
		res, err := c.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
		if err != nil {
			t.Fatal(err)
		}
		for _, nb := range res.Msg.Notebooks {
			if nb.Id == id {
				return nb
			}
		}
		t.Fatalf("no notebook %s", id)
		return nil
	}
	file := func(nb *v1.Notebook) string {
		data, _ := os.ReadFile(filepath.Join(nb.Path, ".githeft", "config.yaml"))
		return string(data)
	}
	ahead := func(c githeftv1connect.GitheftClient, nb *v1.Notebook) int32 {
		t.Helper()
		st, err := c.GetSyncStatus(ctx, connect.NewRequest(&v1.GetSyncStatusRequest{NotebookId: nb.Id}))
		if err != nil {
			t.Fatal(err)
		}
		if st.Msg.PendingChanges != 0 {
			t.Errorf("uncommitted changes: %d", st.Msg.PendingChanges)
		}
		return st.Msg.Ahead
	}

	phone := client(t, filepath.Join(dir, "phone"))
	pnb := clone(phone, "phone")
	if pnb.HasSharedSettings || pnb.SettingsOnDevice {
		t.Errorf("new notebook: %v", pnb)
	}
	// Saving the defaults writes nothing.
	pnb.Name = "Phone notes"
	pnb = update(phone, pnb, false)
	if pnb.HasSharedSettings || ahead(phone, pnb) != 0 {
		t.Errorf("defaults were written: %q", file(pnb))
	}

	// A changed setting goes into the notebook, in a commit.
	pnb.TitleFrom = v1.TitleFrom_TITLE_FROM_FRONT_MATTER
	pnb.NewNoteName = v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME
	pnb.NoteExtensions = []string{".md", ".org"}
	pnb.FrontMatter.Extra = "author: me\nlang: en"
	pnb = update(phone, pnb, false)
	if !pnb.HasSharedSettings || ahead(phone, pnb) != 1 {
		t.Fatalf("not shared: %v", pnb)
	}
	want := "version: 1\nnewNoteName: datetime\nnoteExtensions:\n  - .md\n  - .org\ntitleFrom: frontmatter\nfrontMatter:\n  extra: |-\n    author: me\n    lang: en\n"
	if f := file(pnb); !strings.HasSuffix(f, want) {
		t.Errorf("settings file:\n%s", f)
	}
	cfg, _ := os.ReadFile(filepath.Join(dir, "phone", "config.json"))
	if strings.Contains(string(cfg), "frontmatter") {
		t.Errorf("the device keeps a copy:\n%s", cfg)
	}
	sync(phone, pnb)

	// Another device gets them with the notebook.
	laptop := client(t, filepath.Join(dir, "laptop"))
	lnb := clone(laptop, "laptop")
	if !lnb.HasSharedSettings || lnb.TitleFrom != v1.TitleFrom_TITLE_FROM_FRONT_MATTER || lnb.NewNoteName != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME ||
		strings.Join(lnb.NoteExtensions, ",") != ".md,.org" || lnb.FrontMatter.Extra != "author: me\nlang: en" {
		t.Errorf("cloned settings: %v", lnb)
	}
	// Saving other settings leaves them alone.
	lnb.Author.Name = "Laptop"
	lnb = update(laptop, lnb, false)
	if ahead(laptop, lnb) != 0 {
		t.Error("unchanged settings were committed")
	}

	// Keys of newer versions stay; invalid values are the defaults.
	f := strings.Replace(file(pnb), "titleFrom: frontmatter", "titleFrom: bogus\nfuture: kept", 1) + "  typeKey: kind\n"
	if err := os.WriteFile(filepath.Join(pnb.Path, ".githeft", "config.yaml"), []byte(f), 0o644); err != nil {
		t.Fatal(err)
	}
	sync(phone, pnb)
	sync(laptop, lnb)
	lnb = get(laptop, lnb.Id)
	if lnb.TitleFrom != v1.TitleFrom_TITLE_FROM_HEADING || strings.Join(lnb.NoteExtensions, ",") != ".md,.org" {
		t.Errorf("with an invalid value: %v", lnb)
	}
	lnb.FrontMatter.DateFormat = v1.DateFormat_DATE_FORMAT_UNIX
	lnb = update(laptop, lnb, false)
	if f := file(lnb); !strings.Contains(f, "future: kept") || !strings.Contains(f, "typeKey: kind") || !strings.Contains(f, "dateFormat: unix") ||
		strings.Contains(f, "bogus") {
		t.Errorf("unknown keys lost:\n%s", f)
	}
	sync(laptop, lnb)
	sync(phone, pnb)

	// Both change the same setting: no conflict copy, each keeps its own
	// until one changes it again.
	pnb = get(phone, pnb.Id)
	pnb.FrontMatter.DateFormat = v1.DateFormat_DATE_FORMAT_DATE
	pnb = update(phone, pnb, false)
	lnb.FrontMatter.DateFormat = v1.DateFormat_DATE_FORMAT_NONE
	lnb = update(laptop, lnb, false)
	sync(phone, pnb)
	if st := sync(laptop, lnb); len(st.Conflicts) != 0 {
		t.Errorf("conflict copies: %v", st.Conflicts)
	}
	if got := get(laptop, lnb.Id).FrontMatter.DateFormat; got != v1.DateFormat_DATE_FORMAT_NONE {
		t.Errorf("after the conflict the laptop has %v", got)
	}
	entries, _ := os.ReadDir(filepath.Join(lnb.Path, ".githeft"))
	if len(entries) != 1 {
		t.Errorf("files in .githeft: %v", entries)
	}

	// Settings on the device: nothing is committed and the notebook's
	// changes do not apply.
	lnb = get(laptop, lnb.Id)
	before := file(lnb)
	lnb.SettingsOnDevice = true
	lnb.TitleFrom = v1.TitleFrom_TITLE_FROM_FILE_NAME
	lnb = update(laptop, lnb, false)
	if !lnb.SettingsOnDevice || lnb.TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME || file(lnb) != before {
		t.Errorf("on the device: %v\n%s", lnb, file(lnb))
	}
	sync(phone, pnb)
	pnb = get(phone, pnb.Id)
	pnb.NewNoteName = v1.NewNoteName_NEW_NOTE_NAME_TITLE
	pnb = update(phone, pnb, false)
	sync(phone, pnb)
	sync(laptop, lnb)
	if got := get(laptop, lnb.Id); got.NewNoteName != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME || got.TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME {
		t.Errorf("the notebook's settings reached the device: %v", got)
	}

	// Sharing again takes the notebook's settings…
	lnb.SettingsOnDevice = false
	lnb = update(laptop, lnb, false)
	if lnb.SettingsOnDevice || lnb.TitleFrom != v1.TitleFrom_TITLE_FROM_HEADING || lnb.NewNoteName != v1.NewNoteName_NEW_NOTE_NAME_TITLE || ahead(laptop, lnb) != 0 {
		t.Errorf("joined: %v", lnb)
	}
	// …or replaces them.
	lnb.SettingsOnDevice = true
	lnb.DefaultFolder = "inbox"
	lnb = update(laptop, lnb, false)
	lnb.SettingsOnDevice = false
	lnb = update(laptop, lnb, true)
	if lnb.DefaultFolder != "inbox" || !strings.Contains(file(lnb), "defaultFolder: inbox") || ahead(laptop, lnb) != 1 {
		t.Errorf("replaced: %v\n%s", lnb, file(lnb))
	}
}

// Notebooks set up before they kept their settings use the device's until
// the settings are saved, which moves them into the notebook.
func TestNoteSettingsFromBefore(t *testing.T) {
	ctx := context.Background()
	data := filepath.Join(t.TempDir(), "data")
	c := client(t, data)
	nb, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{Name: "Old", Source: &v1.CreateNotebookRequest_Empty{Empty: true}}))
	if err != nil {
		t.Fatal(err)
	}
	cfgPath := filepath.Join(data, "config.json")
	raw, err := os.ReadFile(cfgPath)
	if err != nil {
		t.Fatal(err)
	}
	var cfg map[string]any
	if err := json.Unmarshal(raw, &cfg); err != nil {
		t.Fatal(err)
	}
	cfg["notebooks"].([]any)[0].(map[string]any)["titleFrom"] = "filename"
	raw, _ = json.Marshal(cfg)
	if err := os.WriteFile(cfgPath, raw, 0o600); err != nil {
		t.Fatal(err)
	}

	c = client(t, data)
	list, err := c.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	old := list.Msg.Notebooks[0]
	if old.TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME || old.HasSharedSettings {
		t.Fatalf("settings from before: %v", old)
	}
	old.Name = "Renamed"
	up, err := c.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: old}))
	if err != nil {
		t.Fatal(err)
	}
	if !up.Msg.HasSharedSettings || up.Msg.TitleFrom != v1.TitleFrom_TITLE_FROM_FILE_NAME {
		t.Errorf("after saving: %v", up.Msg)
	}
	if f, _ := os.ReadFile(filepath.Join(nb.Msg.Path, ".githeft", "config.yaml")); !strings.Contains(string(f), "titleFrom: filename") {
		t.Errorf("settings file:\n%s", f)
	}
	if raw, _ := os.ReadFile(cfgPath); strings.Contains(string(raw), "filename") {
		t.Errorf("the device keeps a copy:\n%s", raw)
	}
}
