package service

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"
	"time"

	"connectrpc.com/connect"
	"golang.org/x/crypto/ssh"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/config"
)

// settingsFile is what ExportSettings writes: everything needed to set the
// notebooks up again on another device, but not the notes themselves, which
// come from the remotes.
type settingsFile struct {
	// Format version; files of a newer version are refused.
	Githeft  int       `json:"githeft"`
	Exported time.Time `json:"exported"`
	// The file carries private keys and passwords.
	Secrets    bool               `json:"secrets"`
	Notebooks  []exportedNotebook `json:"notebooks"`
	SSHKeys    []exportedKey      `json:"sshKeys,omitempty"`
	KnownHosts string             `json:"knownHosts,omitempty"`
	App        map[string]string  `json:"app,omitempty"`
}

const settingsVersion = 1

type exportedNotebook struct {
	Name string `json:"name"`
	// Only for notebooks opened from a folder; notebooks in the app's
	// storage are cloned into the importing device's storage.
	Path     string          `json:"path,omitempty"`
	Remote   *config.Remote  `json:"remote,omitempty"`
	Mirrors  []config.Remote `json:"mirrors,omitempty"`
	Author   config.Author   `json:"author"`
	AutoSync bool            `json:"autoSync"`
	Squash   *bool           `json:"squashCommits,omitempty"`
	// The note settings below are those that applied when exporting. Unless
	// the device kept its own, the notebook has them too; they only apply
	// on the importing device while it has none.
	SettingsOnDevice bool   `json:"settingsOnDevice,omitempty"`
	NewNoteName      string `json:"newNoteName"`
	DefaultFolder    string `json:"defaultFolder,omitempty"`
	config.NoteSettings
}

type exportedKey struct {
	ID          string `json:"id"`
	PublicKey   string `json:"publicKey"`
	Fingerprint string `json:"fingerprint"`
	PrivateKey  string `json:"privateKey,omitempty"`
	Passphrase  string `json:"passphrase,omitempty"`
}

func (s *Service) ExportSettings(ctx context.Context, req *connect.Request[v1.ExportSettingsRequest]) (*connect.Response[v1.ExportSettingsResponse], error) {
	secrets := req.Msg.IncludeSecrets
	f := settingsFile{Githeft: settingsVersion, Exported: time.Now().UTC().Truncate(time.Second), Secrets: secrets, App: req.Msg.App}

	s.mu.Lock()
	for _, nb := range s.cfg.Notebooks {
		nb = effective(nb)
		e := exportedNotebook{
			Name:             nb.Name,
			Author:           nb.Author,
			AutoSync:         nb.AutoSync,
			Squash:           nb.SquashCommits,
			SettingsOnDevice: nb.SettingsOnDevice,
			NewNoteName:      nb.NewNoteName,
			DefaultFolder:    nb.DefaultFolder,
			NoteSettings:     nb.NoteSettings,
		}
		if !nb.Managed {
			e.Path = nb.Path
		}
		if nb.Remote != nil {
			r := *nb.Remote
			if !secrets {
				r.Password = ""
			}
			e.Remote = &r
		}
		for _, m := range nb.Mirrors {
			if !secrets {
				m.Password = ""
			}
			e.Mirrors = append(e.Mirrors, m)
		}
		f.Notebooks = append(f.Notebooks, e)
	}
	s.mu.Unlock()

	// All keys, also those no notebook uses yet: they are kept in Settings.
	keys, err := s.keys.List()
	if err != nil {
		return nil, err
	}
	for _, k := range keys {
		e := exportedKey{ID: k.ID, PublicKey: k.PublicKey, Fingerprint: k.Fingerprint}
		if secrets {
			priv, pass, err := s.keys.Private(k.ID)
			if err != nil {
				return nil, err
			}
			e.PrivateKey, e.Passphrase = string(priv), pass
		}
		f.SSHKeys = append(f.SSHKeys, e)
	}

	hosts, err := s.hosts.Read()
	if err != nil {
		return nil, err
	}
	f.KnownHosts = hosts

	data, err := json.MarshalIndent(f, "", "  ")
	if err != nil {
		return nil, err
	}
	return ok(&v1.ExportSettingsResponse{
		Data:     append(data, '\n'),
		FileName: "githeft-settings-" + time.Now().Format("20060102") + ".json",
	})
}

func (s *Service) ImportSettings(ctx context.Context, req *connect.Request[v1.ImportSettingsRequest]) (*connect.Response[v1.ImportSettingsResponse], error) {
	var f settingsFile
	if err := json.Unmarshal(req.Msg.Data, &f); err != nil || f.Githeft == 0 {
		return nil, invalid("not a Githeft settings file")
	}
	if f.Githeft > settingsVersion {
		return nil, invalid("the settings file is from a newer Githeft; update the app first")
	}
	res := &v1.ImportSettingsResponse{HadSecrets: f.Secrets, App: f.App}

	keyIDs, keyErrs, added, err := s.importKeys(f.SSHKeys)
	if err != nil {
		return nil, err
	}
	res.KeysAdded = int32(added)
	if f.KnownHosts != "" {
		if _, err := s.hosts.Merge(f.KnownHosts); err != nil {
			return nil, fmt.Errorf("known hosts: %w", err)
		}
	}

	for _, e := range f.Notebooks {
		r := s.importNotebook(ctx, e, keyIDs, keyErrs, f.Secrets)
		log.Printf("import: notebook %q: %s %s", e.Name, r.Result, r.Message)
		res.Notebooks = append(res.Notebooks, r)
	}
	return ok(res)
}

// importKeys adds the exported keys this device lacks. It returns the ids
// the exported key ids map to here, and why keys could not be added.
func (s *Service) importKeys(exported []exportedKey) (ids map[string]string, errs map[string]error, added int, err error) {
	local, err := s.keys.List()
	if err != nil {
		return nil, nil, 0, err
	}
	byFingerprint := map[string]string{}
	for _, k := range local {
		byFingerprint[k.Fingerprint] = k.ID
	}
	ids, errs = map[string]string{}, map[string]error{}
	for _, e := range exported {
		if id, ok := byFingerprint[e.Fingerprint]; ok {
			ids[e.ID] = id
			continue
		}
		if e.PrivateKey == "" {
			errs[e.ID] = errors.New("its SSH key is not on this device and the file has no private keys")
			continue
		}
		comment := ""
		if _, c, _, _, err := ssh.ParseAuthorizedKey([]byte(e.PublicKey)); err == nil {
			comment = c
		}
		k, err := s.keys.Restore(e.PrivateKey, e.Passphrase, comment)
		if err != nil {
			errs[e.ID] = fmt.Errorf("its SSH key: %w", err)
			continue
		}
		ids[e.ID], byFingerprint[k.Fingerprint] = k.ID, k.ID
		added++
	}
	return ids, errs, added, nil
}

func (s *Service) importNotebook(ctx context.Context, e exportedNotebook, keyIDs map[string]string, keyErrs map[string]error, secrets bool) *v1.ImportedNotebook {
	r := &v1.ImportedNotebook{Name: e.Name}
	fail := func(result v1.ImportResult, err error) *v1.ImportedNotebook {
		r.Result, r.Message = result, err.Error()
		var ce *connect.Error
		if errors.As(err, &ce) {
			r.Message = ce.Message()
		}
		return r
	}

	p := &v1.Notebook{
		Name:             e.Name,
		Author:           &v1.Author{Name: e.Author.Name, Email: e.Author.Email},
		AutoSync:         e.AutoSync,
		SquashCommits:    e.Squash == nil || *e.Squash,
		SettingsOnDevice: e.SettingsOnDevice,
		NewNoteName:      v1.NewNoteName_NEW_NOTE_NAME_TITLE,
		DefaultFolder:    e.DefaultFolder,
	}
	if e.NewNoteName == "datetime" {
		p.NewNoteName = v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME
	}
	noteSettingsToProto(e.NoteSettings, p)
	var keyErr error
	if rm := e.Remote; rm != nil {
		p.Remote = &v1.Remote{
			Url:      rm.URL,
			AuthType: authFromConfig(rm.AuthType),
			Username: rm.Username,
			Password: rm.Password,
			Branch:   rm.Branch,
		}
		if rm.AuthType == "ssh" {
			p.Remote.SshKeyId = keyIDs[rm.SSHKeyID]
			if p.Remote.SshKeyId == "" {
				keyErr = keyErrs[rm.SSHKeyID]
				if keyErr == nil {
					keyErr = errors.New("its SSH key is not in the file")
				}
			}
		}
	}
	for _, m := range e.Mirrors {
		mp := &v1.Remote{Url: m.URL, AuthType: authFromConfig(m.AuthType), Username: m.Username, Password: m.Password}
		if m.AuthType == "ssh" {
			// A mirror whose key did not come along is left out.
			if mp.SshKeyId = keyIDs[m.SSHKeyID]; mp.SshKeyId == "" {
				continue
			}
		}
		p.Mirrors = append(p.Mirrors, mp)
	}

	existing := s.findImported(e)
	switch {
	case existing != nil:
		r.Result, p.Id = v1.ImportResult_IMPORT_RESULT_UPDATED, existing.ID
		if keyErr != nil && existing.Remote != nil {
			// Keep the key this device already uses for it.
			p.Remote.SshKeyId = existing.Remote.SSHKeyID
		}
	case e.Path != "" && s.AllowExistingPaths && isDir(filepath.Join(e.Path, ".git")):
		nb, err := s.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
			Name: e.Name, Source: &v1.CreateNotebookRequest_ExistingPath{ExistingPath: e.Path}, Author: p.Author,
		}))
		if err != nil {
			return fail(v1.ImportResult_IMPORT_RESULT_FAILED, err)
		}
		r.Result, p.Id = v1.ImportResult_IMPORT_RESULT_OPENED, nb.Msg.Id
		if keyErr != nil {
			// Opened anyway; the key can be chosen in its settings.
			r.Message = keyErr.Error() + "; choose one in its settings"
		}
	case p.Remote == nil:
		return fail(v1.ImportResult_IMPORT_RESULT_SKIPPED, errors.New("it has no remote to clone it from"))
	case keyErr != nil:
		return fail(v1.ImportResult_IMPORT_RESULT_SKIPPED, keyErr)
	default:
		nb, err := s.CreateNotebook(ctx, connect.NewRequest(&v1.CreateNotebookRequest{
			Name: e.Name, Source: &v1.CreateNotebookRequest_CloneRemote{CloneRemote: p.Remote}, Author: p.Author,
		}))
		if err != nil {
			if !secrets && e.Remote.AuthType == "https" {
				err = fmt.Errorf("%w (the file has no passwords; clone it by hand)", err)
			}
			return fail(v1.ImportResult_IMPORT_RESULT_FAILED, err)
		}
		r.Result, p.Id = v1.ImportResult_IMPORT_RESULT_CLONED, nb.Msg.Id
	}
	r.NotebookId = p.Id

	if p.Remote != nil && p.Remote.AuthType == v1.AuthType_AUTH_TYPE_SSH && p.Remote.SshKeyId == "" {
		// UpdateNotebook refuses an SSH remote without key: leave the remote
		// as it is and only take the rest.
		nb, _, err := s.notebook(p.Id)
		if err != nil {
			return fail(v1.ImportResult_IMPORT_RESULT_FAILED, err)
		}
		p.Remote = toProto(nb).Remote
		if p.Remote != nil && p.Remote.AuthType == v1.AuthType_AUTH_TYPE_SSH && p.Remote.SshKeyId == "" {
			s.updateWithoutRemote(p)
			return r
		}
	}
	// Importing commits nothing: settings the notebook keeps win, the
	// exported ones only apply while it has none.
	if _, err := s.update(ctx, p, noteSettingsChange{fallback: true}); err != nil {
		return fail(v1.ImportResult_IMPORT_RESULT_FAILED, err)
	}
	return r
}

// updateWithoutRemote takes the settings of p except the remote, for an
// SSH remote that still lacks its key.
func (s *Service) updateWithoutRemote(p *v1.Notebook) {
	s.mu.Lock()
	defer s.mu.Unlock()
	nb, found := s.cfg.Find(p.Id)
	if !found {
		return
	}
	if p.Name != "" {
		nb.Name = p.Name
	}
	nb.Author = config.Author{Name: p.Author.Name, Email: p.Author.Email}
	nb.AutoSync = p.AutoSync
	nb.SquashCommits = &p.SquashCommits
	nb.SettingsOnDevice = p.SettingsOnDevice
	nb.NewNoteName = "title"
	if p.NewNoteName == v1.NewNoteName_NEW_NOTE_NAME_DATE_TIME {
		nb.NewNoteName = "datetime"
	}
	if folder, err := cleanPath(p.DefaultFolder, true); err == nil {
		nb.DefaultFolder = folder
	}
	if n, err := noteSettingsFromProto(p); err == nil {
		nb.NoteSettings = n
	}
	if err := s.saveConfig(); err != nil {
		log.Printf("import: save config: %v", err)
	}
}

// findImported returns the notebook here that an exported one stands for:
// the same remote, or the same folder.
func (s *Service) findImported(e exportedNotebook) *config.Notebook {
	s.mu.Lock()
	defer s.mu.Unlock()
	for i := range s.cfg.Notebooks {
		nb := &s.cfg.Notebooks[i]
		if e.Remote != nil && nb.Remote != nil && sameRemote(e.Remote.URL, nb.Remote.URL) {
			c := *nb
			return &c
		}
		if e.Path != "" && filepath.Clean(e.Path) == filepath.Clean(nb.Path) {
			c := *nb
			return &c
		}
	}
	return nil
}

func sameRemote(a, b string) bool {
	norm := func(u string) string {
		return strings.TrimSuffix(strings.TrimRight(strings.TrimSpace(u), "/"), ".git")
	}
	return norm(a) == norm(b)
}

func isDir(p string) bool {
	fi, err := os.Stat(p)
	return err == nil && fi.IsDir()
}
