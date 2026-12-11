package linkpreview

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestGet(t *testing.T) {
	png := []byte("\x89PNG\r\n\x1a\nfake")
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/page":
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			w.Write([]byte(`<!doctype html><html><head><title> Fallback
				title </title>
				<meta property="og:title" content="Real &amp; title">
				<meta name="description" content="About it">
				<meta property="og:image" content="/img.png">
				</head><body><meta property="og:title" content="ignored"></body></html>`))
		case "/plain":
			w.Write([]byte(`<html><head><title>Only a title</title></head></html>`))
		case "/img.png":
			w.Header().Set("Content-Type", "image/png")
			w.Write(png)
		default:
			http.NotFound(w, r)
		}
	}))
	defer srv.Close()

	f := New(true)
	p, err := f.Get(context.Background(), srv.URL+"/page")
	if err != nil {
		t.Fatal(err)
	}
	if p.Title != "Real & title" || p.Description != "About it" || string(p.Image) != string(png) || p.ImageType != "image/png" {
		t.Fatalf("%+v", p)
	}
	p, err = f.Get(context.Background(), srv.URL+"/plain")
	if err != nil || p.Title != "Only a title" || p.Image != nil {
		t.Fatalf("%+v %v", p, err)
	}
	if _, err := f.Get(context.Background(), srv.URL+"/missing"); err == nil {
		t.Fatal("no error for a missing page")
	}
}

func TestLocalRefused(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte(`<title>secret</title>`))
	}))
	defer srv.Close()
	f := New(false)
	if _, err := f.Get(context.Background(), srv.URL); !errors.Is(err, ErrNotPublic) {
		t.Fatalf("local address fetched: %v", err)
	}
	for _, u := range []string{"file:///etc/passwd", "ftp://example.com/", "notaurl"} {
		if _, err := f.Get(context.Background(), u); !errors.Is(err, ErrNotPublic) {
			t.Errorf("%s: %v", u, err)
		}
	}
}
