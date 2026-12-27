// Package config stores the notebooks and their settings in config.json in
// the data directory.
package config

import (
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
)

type Config struct {
	Notebooks []Notebook `json:"notebooks"`
}

type Notebook struct {
	ID   string `json:"id"`
	Name string `json:"name"`
	// Path of the working tree. Managed notebooks live in the data
	// directory and are deleted with the notebook; others were opened from
	// an existing folder and are never deleted by the app.
	Path    string  `json:"path"`
	Managed bool    `json:"managed"`
	Remote  *Remote `json:"remote,omitempty"`
	// Mirrors are other remotes every sync also pushes to, as backups.
	Mirrors []Remote `json:"mirrors,omitempty"`
	Author  Author   `json:"author"`
	// AutoSync syncs after changes and when the app starts.
	AutoSync bool `json:"autoSync"`
	// SquashCommits makes the commits saved since the last sync one before
	// a sync pushes them; unset is on (Squash).
	SquashCommits *bool `json:"squashCommits,omitempty"`
	// SettingsOnDevice keeps the note settings below here. Otherwise the
	// .githeft.yaml in the notebook's root has them, and these only apply while
	// it has none, as they did before notebooks kept their settings.
	SettingsOnDevice bool   `json:"settingsOnDevice,omitempty"`
	NewNoteName      string `json:"newNoteName"` // "title" or "datetime"
	DefaultFolder    string `json:"defaultFolder,omitempty"`
	NoteSettings
}

// NoteSettings say which files are notes and how they are read and
// written. Empty fields mean the defaults.
type NoteSettings struct {
	NoteExtensions []string `json:"noteExtensions,omitempty"`
	// "heading" (the default), "frontmatter" or "filename".
	TitleFrom   string      `json:"titleFrom,omitempty"`
	FrontMatter FrontMatter `json:"frontMatter"`
}

type FrontMatter struct {
	Disabled    bool   `json:"disabled,omitempty"`
	CreatedKey  string `json:"createdKey,omitempty"`
	ModifiedKey string `json:"modifiedKey,omitempty"`
	TagsKey     string `json:"tagsKey,omitempty"`
	// "iso8601" (the default), "iso8601zone", "unix", "unixms", "date" or
	// "none".
	DateFormat string `json:"dateFormat,omitempty"`
	// YAML lines new notes get.
	Extra string `json:"extra,omitempty"`
}

// Squash tells whether a sync makes the commits saved since the last one
// a single commit before pushing: unless switched off.
func (n Notebook) Squash() bool { return n.SquashCommits == nil || *n.SquashCommits }

type Remote struct {
	URL      string `json:"url"`
	AuthType string `json:"authType"` // "none", "ssh" or "https"
	SSHKeyID string `json:"sshKeyId,omitempty"`
	Username string `json:"username,omitempty"`
	Password string `json:"password,omitempty"`
	Branch   string `json:"branch,omitempty"`
}

type Author struct {
	Name  string `json:"name"`
	Email string `json:"email"`
}

// Load reads the config, or returns an empty one if there is none yet.
func Load(path string) (*Config, error) {
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return &Config{}, nil
	}
	if err != nil {
		return nil, err
	}
	var c Config
	if err := json.Unmarshal(data, &c); err != nil {
		return nil, err
	}
	return &c, nil
}

// Save writes the config atomically. It holds passwords, so only the user
// may read it.
func (c *Config) Save(path string) error {
	data, err := json.MarshalIndent(c, "", "  ")
	if err != nil {
		return err
	}
	tmp, err := os.CreateTemp(filepath.Dir(path), ".config-*.json")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name())
	if err := tmp.Chmod(0o600); err != nil {
		tmp.Close()
		return err
	}
	if _, err := tmp.Write(append(data, '\n')); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmp.Name(), path)
}

// Find returns the notebook with the given id.
func (c *Config) Find(id string) (*Notebook, bool) {
	for i := range c.Notebooks {
		if c.Notebooks[i].ID == id {
			return &c.Notebooks[i], true
		}
	}
	return nil, false
}
