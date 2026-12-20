package server

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"connectrpc.com/connect"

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
