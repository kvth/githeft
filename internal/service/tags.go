package service

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"

	"connectrpc.com/connect"
	"gopkg.in/yaml.v3"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/gitsync"
	"github.com/kvth/githeft/internal/notes"
)

// tagsFile keeps what belongs to tags rather than notes, in the repository
// so it syncs:
//
//	colors:
//	  work: blue
const tagsFile = gitsync.SettingsDir + "/tags.yaml"

// colorName is what a colour of a note or tag may be called.
var colorName = regexp.MustCompile(`^[a-z]{1,20}$`)

type tagSettings struct {
	// Colors maps tags in lower case to colour names.
	Colors map[string]string `yaml:"colors,omitempty"`
}

func readTagSettings(root string) tagSettings {
	var t tagSettings
	if data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(tagsFile))); err == nil {
		yaml.Unmarshal(data, &t)
	}
	return t
}

func writeTagSettings(root string, t tagSettings) error {
	if len(t.Colors) == 0 {
		err := os.Remove(filepath.Join(root, filepath.FromSlash(tagsFile)))
		if errors.Is(err, os.ErrNotExist) {
			return nil
		}
		return err
	}
	data, err := yaml.Marshal(t)
	if err != nil {
		return err
	}
	return writeFile(root, tagsFile, append([]byte("# Tag colours, set in Githeft.\n"), data...))
}

func (s *Service) ListTags(ctx context.Context, req *connect.Request[v1.ListTagsRequest]) (*connect.Response[v1.ListTagsResponse], error) {
	nb, b, err := s.notebook(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	counts := map[string]int32{}
	names := map[string]string{}
	opts := noteOptions(nb)
	err = walk(nb.Path, extensions(nb), func(rel, full string, fi fs.FileInfo) {
		info, err := b.cache.get(rel, full, fi, opts)
		if err != nil {
			return
		}
		for _, t := range info.Tags {
			k := strings.ToLower(t)
			counts[k]++
			if _, ok := names[k]; !ok {
				names[k] = t
			}
		}
	}, nil)
	if err != nil {
		return nil, err
	}
	colors := readTagSettings(nb.Path).Colors
	res := &v1.ListTagsResponse{}
	for k, n := range counts {
		res.Tags = append(res.Tags, &v1.Tag{Name: names[k], NoteCount: n, Color: colors[k]})
	}
	sort.Slice(res.Tags, func(i, j int) bool {
		return strings.ToLower(res.Tags[i].Name) < strings.ToLower(res.Tags[j].Name)
	})
	return ok(res)
}

// cleanTag checks a tag name from the app: no spaces, no leading #.
func cleanTag(t string) (string, error) {
	t = strings.Trim(strings.TrimPrefix(strings.TrimSpace(t), "#"), "/")
	if t == "" {
		return "", invalid("empty tag")
	}
	if strings.ContainsAny(t, " \t\n,#[]{}") {
		return "", invalid("a tag cannot contain spaces, commas, # or brackets: %q", t)
	}
	return t, nil
}

func (s *Service) RenameTag(ctx context.Context, req *connect.Request[v1.RenameTagRequest]) (*connect.Response[v1.RenameTagResponse], error) {
	from, err := cleanTag(req.Msg.Tag)
	if err != nil {
		return nil, err
	}
	to, err := cleanTag(req.Msg.NewName)
	if err != nil {
		return nil, err
	}
	if notes.TagMatches(to, from) && !strings.EqualFold(to, from) {
		return nil, invalid("#%s cannot go below itself", from)
	}
	paths, err := s.retag(req.Msg.NotebookId, from, to)
	if err != nil {
		return nil, err
	}
	return ok(&v1.RenameTagResponse{Paths: paths})
}

func (s *Service) DeleteTag(ctx context.Context, req *connect.Request[v1.DeleteTagRequest]) (*connect.Response[v1.DeleteTagResponse], error) {
	tag, err := cleanTag(req.Msg.Tag)
	if err != nil {
		return nil, err
	}
	paths, err := s.retag(req.Msg.NotebookId, tag, "")
	if err != nil {
		return nil, err
	}
	return ok(&v1.DeleteTagResponse{Paths: paths})
}

// retag renames the tag from to to in every note, or removes it for an
// empty to, and moves its colours along, in one commit.
func (s *Service) retag(id, from, to string) ([]string, error) {
	nb, b, err := s.writable(id)
	if err != nil {
		return nil, err
	}
	opts := noteOptions(nb)
	var changed []string
	var walkErr error
	err = walk(nb.Path, extensions(nb), func(rel, full string, fi fs.FileInfo) {
		if walkErr != nil {
			return
		}
		info, err := b.cache.get(rel, full, fi, opts)
		if err != nil || !hasTag(info.Tags, strings.ToLower(from)) {
			return
		}
		data, err := os.ReadFile(full)
		if err != nil {
			walkErr = err
			return
		}
		text, ok := notes.RenameTag(string(data), opts.Tags(), from, to)
		if !ok {
			return
		}
		if walkErr = writeFile(nb.Path, rel, []byte(text)); walkErr == nil {
			changed = append(changed, rel)
		}
	}, nil)
	if err == nil {
		err = walkErr
	}

	commit := changed
	settings := readTagSettings(nb.Path)
	moved := false
	for k, c := range settings.Colors {
		if !notes.TagMatches(k, from) {
			continue
		}
		delete(settings.Colors, k)
		if to != "" {
			nk := strings.ToLower(to + k[len(from):])
			if _, taken := settings.Colors[nk]; !taken {
				settings.Colors[nk] = c
			}
		}
		moved = true
	}
	if moved {
		if werr := writeTagSettings(nb.Path, settings); werr != nil && err == nil {
			err = werr
		}
		commit = append(commit, tagsFile)
	}
	// What was changed before an error is committed too.
	if len(commit) > 0 {
		msg := fmt.Sprintf("Renamed tag #%s to #%s", from, to)
		if to == "" {
			msg = fmt.Sprintf("Removed tag #%s", from)
		}
		if cerr := b.repo.Commit(msg, signature(nb), commit...); cerr != nil && err == nil {
			err = cerr
		}
	}
	return changed, err
}

func (s *Service) SetTagColor(ctx context.Context, req *connect.Request[v1.SetTagColorRequest]) (*connect.Response[v1.SetTagColorResponse], error) {
	nb, b, err := s.writable(req.Msg.NotebookId)
	if err != nil {
		return nil, err
	}
	tag, err := cleanTag(req.Msg.Tag)
	if err != nil {
		return nil, err
	}
	color := strings.ToLower(strings.TrimSpace(req.Msg.Color))
	if color == "default" {
		color = ""
	}
	if color != "" && !colorName.MatchString(color) {
		return nil, invalid("%q is no colour", req.Msg.Color)
	}
	settings := readTagSettings(nb.Path)
	key := strings.ToLower(tag)
	if settings.Colors[key] == color {
		return ok(&v1.SetTagColorResponse{})
	}
	if color == "" {
		delete(settings.Colors, key)
	} else {
		if settings.Colors == nil {
			settings.Colors = map[string]string{}
		}
		settings.Colors[key] = color
	}
	if err := writeTagSettings(nb.Path, settings); err != nil {
		return nil, err
	}
	msg := fmt.Sprintf("Changed colour of tag #%s", tag)
	if err := b.repo.Commit(msg, signature(nb), tagsFile); err != nil {
		return nil, err
	}
	return ok(&v1.SetTagColorResponse{})
}
