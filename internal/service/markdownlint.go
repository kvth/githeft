package service

import (
	"context"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"

	"connectrpc.com/connect"

	v1 "github.com/kvth/githeft/gen/githeft/v1"
	"github.com/kvth/githeft/internal/lint"
)

func (s *Service) GetMarkdownProblems(ctx context.Context, req *connect.Request[v1.GetMarkdownProblemsRequest]) (*connect.Response[v1.GetMarkdownProblemsResponse], error) {
	m := req.Msg
	nb, b, err := s.notebook(m.NotebookId)
	if err != nil {
		return nil, err
	}
	var check []string
	if m.Path != "" {
		rel, err := cleanPath(m.Path, false)
		if err != nil {
			return nil, err
		}
		check = []string{rel}
	} else {
		all, err := b.index(nb)
		if err != nil {
			return nil, err
		}
		for _, n := range all {
			check = append(check, n.rel)
		}
		sort.Strings(check)
	}
	// The configuration of each folder, read once.
	type found struct {
		cfg       *lint.Config
		from, why string
	}
	configs := map[string]found{}
	configFor := func(rel string) found {
		dir := path.Dir(rel)
		if f, ok := configs[dir]; ok {
			return f
		}
		cfg, from, err := lint.Find(nb.Path, rel)
		f := found{cfg: cfg, from: from}
		if err != nil {
			f.why = err.Error()
			f.cfg, _ = lint.Parse([]byte(lint.Defaults))
		}
		configs[dir] = f
		return f
	}
	res := &v1.GetMarkdownProblemsResponse{}
	for _, rel := range check {
		var text string
		if m.Path != "" && m.Text != nil {
			text = *m.Text
		} else {
			data, err := os.ReadFile(filepath.Join(nb.Path, filepath.FromSlash(rel)))
			if err != nil {
				continue
			}
			text = string(data)
		}
		f := configFor(rel)
		if m.Path != "" {
			res.Config, res.ConfigError = f.from, f.why
		}
		var lines []string
		for _, p := range lint.Check(text, f.cfg) {
			if lines == nil {
				lines = strings.Split(text, "\n")
			}
			mp := &v1.MarkdownProblem{
				Path: rel, Line: int32(p.Line), Start: int32(p.Start), End: int32(p.End),
				Rule: p.Rule, Alias: p.Alias, Message: p.Message,
				LineText: strings.TrimSuffix(lines[p.Line], "\r"),
			}
			if p.Fix != nil {
				mp.Fix = &v1.MarkdownFix{Start: int32(p.Fix.Start), End: int32(p.Fix.End), Text: p.Fix.Text, Title: p.Fix.Title}
			}
			res.Problems = append(res.Problems, mp)
		}
	}
	return ok(res)
}
