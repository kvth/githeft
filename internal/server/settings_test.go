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
)

func TestSettingsExportImport(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	bare := filepath.Join(dir, "remote.git")
	if _, err := git.PlainInit(bare, true); err != nil {
		t.Fatal(err)
	}

	phone := client(t, filepath.Join(dir, "phone"))
	// A notebook cloned over a file:// remote, one with an SSH remote that
	// cannot be reached here, and one that only lives on the phone.
	cloned, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name:   "Notes",
		Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: &v1.Remote{Url: "file://" + bare}},
		Author: &v1.Author{Name: "Phone", Email: "phone@example.com"},
	}))
	if err != nil {
		t.Fatal(err)
	}
	nb := cloned.Msg
	nb.NewNoteName, nb.DefaultFolder, nb.AutoSync = v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME, "inbox", false
	if _, err := phone.UpdateNotebook(ctx, connect.NewRequest(&v1.UpdateNotebookRequest{Notebook: nb})); err != nil {
		t.Fatal(err)
	}
	key, err := phone.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{Comment: "githeft@phone"}))
	if err != nil {
		t.Fatal(err)
	}
	sshRemote := &v1.Remote{Url: "git@githeft.invalid:me/work.git", AuthType: v1.AuthType_AUTH_TYPE_SSH, SshKeyId: key.Msg.Id}
	if _, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "Work", Source: &v1.CreateNotebookRequest_Empty{Empty: true}, Remote: sshRemote,
	})); err != nil {
		t.Fatal(err)
	}
	if _, err := phone.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name: "Diary", Source: &v1.CreateNotebookRequest_Empty{Empty: true},
	})); err != nil {
		t.Fatal(err)
	}
	// A key no notebook uses goes along too, with its name.
	spare, err := phone.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{Comment: "GitHub account"}))
	if err != nil {
		t.Fatal(err)
	}
	hostLine := "githeft.invalid " + strings.Join(strings.Fields(key.Msg.PublicKey)[:2], " ")
	if err := os.WriteFile(filepath.Join(dir, "phone", "known_hosts"), []byte(hostLine+"\n"), 0o600); err != nil {
		t.Fatal(err)
	}

	// Without secrets: no private key in the file.
	plain, err := phone.ExportSettings(ctx, connect.NewRequest(&v1.ExportSettingsRequest{App: map[string]string{"themeMode": "dark"}}))
	if err != nil {
		t.Fatal(err)
	}
	if s := string(plain.Msg.Data); strings.Contains(s, "PRIVATE KEY") || !strings.Contains(s, key.Msg.Fingerprint) ||
		!strings.Contains(s, spare.Msg.Fingerprint) {
		t.Fatalf("export without secrets:\n%s", s)
	}
	laptop := client(t, filepath.Join(dir, "laptop"))
	res, err := laptop.ImportSettings(ctx, connect.NewRequest(&v1.ImportSettingsRequest{Data: plain.Msg.Data}))
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]v1.ImportResult{
		"Notes": v1.ImportResult_IMPORT_RESULT_CLONED,
		"Work":  v1.ImportResult_IMPORT_RESULT_SKIPPED,
		"Diary": v1.ImportResult_IMPORT_RESULT_SKIPPED,
	}
	for _, r := range res.Msg.Notebooks {
		if r.Result != want[r.Name] {
			t.Errorf("%s: %v %q, want %v", r.Name, r.Result, r.Message, want[r.Name])
		}
	}
	if res.Msg.KeysAdded != 0 || res.Msg.HadSecrets || res.Msg.App["themeMode"] != "dark" {
		t.Errorf("import %+v", res.Msg)
	}
	list, err := laptop.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{}))
	if err != nil || len(list.Msg.Notebooks) != 1 {
		t.Fatalf("laptop notebooks %v %v", list, err)
	}
	got := list.Msg.Notebooks[0]
	if got.Name != "Notes" || got.Author.Email != "phone@example.com" || got.AutoSync ||
		got.NewNoteName != v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME || got.DefaultFolder != "inbox" {
		t.Errorf("imported notebook %+v", got)
	}
	hosts, _ := os.ReadFile(filepath.Join(dir, "laptop", "known_hosts"))
	if strings.TrimSpace(string(hosts)) != hostLine {
		t.Errorf("known hosts %q", hosts)
	}

	// With secrets the key comes along; the SSH notebook is still not
	// reachable, so its clone fails, and importing again changes nothing
	// that exists already.
	full, err := phone.ExportSettings(ctx, connect.NewRequest(&v1.ExportSettingsRequest{IncludeSecrets: true}))
	if err != nil {
		t.Fatal(err)
	}
	var f struct {
		SSHKeys []struct{ PrivateKey string } `json:"sshKeys"`
	}
	if err := json.Unmarshal(full.Msg.Data, &f); err != nil || len(f.SSHKeys) != 2 || !strings.Contains(f.SSHKeys[0].PrivateKey, "PRIVATE KEY") {
		t.Fatalf("export with secrets %v:\n%s", err, full.Msg.Data)
	}
	res, err = laptop.ImportSettings(ctx, connect.NewRequest(&v1.ImportSettingsRequest{Data: full.Msg.Data}))
	if err != nil {
		t.Fatal(err)
	}
	want["Notes"], want["Work"] = v1.ImportResult_IMPORT_RESULT_UPDATED, v1.ImportResult_IMPORT_RESULT_FAILED
	for _, r := range res.Msg.Notebooks {
		if r.Result != want[r.Name] {
			t.Errorf("again %s: %v %q, want %v", r.Name, r.Result, r.Message, want[r.Name])
		}
	}
	if res.Msg.KeysAdded != 2 || !res.Msg.HadSecrets {
		t.Errorf("import with secrets %+v", res.Msg)
	}
	keys, err := laptop.ListSshKeys(ctx, connect.NewRequest(&v1.ListSshKeysRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	names := map[string]string{}
	for _, k := range keys.Msg.Keys {
		names[k.Fingerprint] = k.Name
	}
	if names[spare.Msg.Fingerprint] != "GitHub account" || names[key.Msg.Fingerprint] != "githeft@phone" {
		t.Errorf("imported keys %v", keys.Msg.Keys)
	}
	res, err = laptop.ImportSettings(ctx, connect.NewRequest(&v1.ImportSettingsRequest{Data: full.Msg.Data}))
	if err != nil || res.Msg.KeysAdded != 0 {
		t.Errorf("key imported twice: %v %v", res, err)
	}
	if list, _ := laptop.ListNotebooks(ctx, connect.NewRequest(&v1.ListNotebooksRequest{})); len(list.Msg.Notebooks) != 1 {
		t.Errorf("notebooks after importing twice: %v", list.Msg.Notebooks)
	}

	if _, err := laptop.ImportSettings(ctx, connect.NewRequest(&v1.ImportSettingsRequest{Data: []byte(`{"notebooks": []}`)})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Errorf("not a settings file: %v", err)
	}
}
