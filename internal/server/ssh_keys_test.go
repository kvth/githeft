package server

import (
	"context"
	"crypto/ed25519"
	"crypto/rand"
	"encoding/pem"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"
	"golang.org/x/crypto/ssh"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
)

func TestSSHKeysAndHostKeys(t *testing.T) {
	ctx := context.Background()
	dir := t.TempDir()
	c := client(t, dir)

	used, err := c.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{Comment: "githeft@used"}))
	if err != nil {
		t.Fatal(err)
	}
	spare, err := c.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{Type: v1.SshKeyType_SSH_KEY_TYPE_RSA}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
		Name:   "Work",
		Source: &v1.CreateNotebookRequest_Empty{Empty: true},
		Remote: &v1.Remote{Url: "git@githeft.invalid:me/work.git", AuthType: v1.AuthType_AUTH_TYPE_SSH, SshKeyId: used.Msg.Id},
	})); err != nil {
		t.Fatal(err)
	}

	list, err := c.ListSshKeys(ctx, connect.NewRequest(&v1.ListSshKeysRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if len(list.Msg.Keys) != 2 {
		t.Fatalf("keys: %v", list.Msg.Keys)
	}

	// A key a notebook uses stays.
	_, err = c.DeleteSshKey(ctx, connect.NewRequest(&v1.DeleteSshKeyRequest{Id: used.Msg.Id}))
	if connect.CodeOf(err) != connect.CodeFailedPrecondition || !strings.Contains(err.Error(), "Work") {
		t.Fatalf("deleting a used key: %v", err)
	}
	if _, err := c.DeleteSshKey(ctx, connect.NewRequest(&v1.DeleteSshKeyRequest{Id: spare.Msg.Id})); err != nil {
		t.Fatal(err)
	}
	list, err = c.ListSshKeys(ctx, connect.NewRequest(&v1.ListSshKeysRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if len(list.Msg.Keys) != 1 || list.Msg.Keys[0].Id != used.Msg.Id {
		t.Fatalf("keys after deleting: %v", list.Msg.Keys)
	}
	if _, err := c.DeleteSshKey(ctx, connect.NewRequest(&v1.DeleteSshKeyRequest{Id: spare.Msg.Id})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("deleting it again: %v", err)
	}
	if _, err := c.DeleteSshKey(ctx, connect.NewRequest(&v1.DeleteSshKeyRequest{Id: "../config"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("deleting a bad id: %v", err)
	}

	// Host keys: a line with two hosts lists both; forgetting one host
	// leaves the others.
	pub := strings.Join(strings.Fields(used.Msg.PublicKey)[:2], " ")
	hosts := "a.invalid,b.invalid " + pub + "\n[c.invalid]:2222 " + pub + "\n# a comment\n"
	if err := os.WriteFile(filepath.Join(dir, "known_hosts"), []byte(hosts), 0o600); err != nil {
		t.Fatal(err)
	}
	hk, err := c.ListHostKeys(ctx, connect.NewRequest(&v1.ListHostKeysRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for _, k := range hk.Msg.Keys {
		if k.Type != "ssh-ed25519" || k.Fingerprint != used.Msg.Fingerprint {
			t.Fatalf("host key: %v", k)
		}
		got = append(got, k.Host)
	}
	if strings.Join(got, " ") != "a.invalid b.invalid [c.invalid]:2222" {
		t.Fatalf("hosts: %v", got)
	}
	if _, err := c.ForgetHostKey(ctx, connect.NewRequest(&v1.ForgetHostKeyRequest{Host: "[c.invalid]:2222"})); err != nil {
		t.Fatal(err)
	}
	hk, err = c.ListHostKeys(ctx, connect.NewRequest(&v1.ListHostKeysRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if len(hk.Msg.Keys) != 2 {
		t.Fatalf("after forgetting: %v", hk.Msg.Keys)
	}
}

func TestSSHKeyNamesAndReuse(t *testing.T) {
	ctx := context.Background()
	c := client(t, t.TempDir())

	gen, err := c.GenerateSshKey(ctx, connect.NewRequest(&v1.GenerateSshKeyRequest{Comment: "githeft@phone"}))
	if err != nil {
		t.Fatal(err)
	}
	if gen.Msg.Name != "githeft@phone" {
		t.Fatalf("name of a generated key: %q", gen.Msg.Name)
	}

	// Renaming changes the comment of the public key, on one line.
	renamed, err := c.RenameSshKey(ctx, connect.NewRequest(&v1.RenameSshKeyRequest{Id: gen.Msg.Id, Name: " Work\nlaptop "}))
	if err != nil {
		t.Fatal(err)
	}
	if renamed.Msg.Name != "Work laptop" || !strings.HasSuffix(renamed.Msg.PublicKey, " Work laptop") ||
		renamed.Msg.Fingerprint != gen.Msg.Fingerprint {
		t.Fatalf("renamed: %v", renamed.Msg)
	}
	got, err := c.GetSshKey(ctx, connect.NewRequest(&v1.GetSshKeyRequest{Id: gen.Msg.Id}))
	if err != nil || got.Msg.Name != "Work laptop" {
		t.Fatalf("after renaming: %v %v", got, err)
	}
	if _, err := c.RenameSshKey(ctx, connect.NewRequest(&v1.RenameSshKeyRequest{Id: "0123456789abcdef"})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("renaming a missing key: %v", err)
	}

	// Importing a key twice gives the stored one, not a copy.
	_, priv, _ := ed25519.GenerateKey(rand.Reader)
	block, err := ssh.MarshalPrivateKey(priv, "")
	if err != nil {
		t.Fatal(err)
	}
	pemKey := string(pem.EncodeToMemory(block))
	first, err := c.ImportSshKey(ctx, connect.NewRequest(&v1.ImportSshKeyRequest{PrivateKey: pemKey, Name: "GitHub"}))
	if err != nil {
		t.Fatal(err)
	}
	if first.Msg.Name != "GitHub" {
		t.Fatalf("imported name: %q", first.Msg.Name)
	}
	again, err := c.ImportSshKey(ctx, connect.NewRequest(&v1.ImportSshKeyRequest{PrivateKey: pemKey, Name: "other"}))
	if err != nil {
		t.Fatal(err)
	}
	if again.Msg.Id != first.Msg.Id || again.Msg.Name != "GitHub" {
		t.Fatalf("imported again: %v, first %v", again.Msg, first.Msg)
	}
	list, err := c.ListSshKeys(ctx, connect.NewRequest(&v1.ListSshKeysRequest{}))
	if err != nil || len(list.Msg.Keys) != 2 {
		t.Fatalf("keys: %v %v", list, err)
	}

	// One key for two notebooks.
	for _, name := range []string{"A", "B"} {
		if _, err := c.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
			Name:   name,
			Source: &v1.CreateNotebookRequest_Empty{Empty: true},
			Remote: &v1.Remote{Url: "git@githeft.invalid:me/" + name + ".git", AuthType: v1.AuthType_AUTH_TYPE_SSH, SshKeyId: first.Msg.Id},
		})); err != nil {
			t.Fatal(err)
		}
	}
	_, err = c.DeleteSshKey(ctx, connect.NewRequest(&v1.DeleteSshKeyRequest{Id: first.Msg.Id}))
	if connect.CodeOf(err) != connect.CodeFailedPrecondition || !strings.Contains(err.Error(), "A, B") {
		t.Fatalf("deleting a key two notebooks use: %v", err)
	}
}
