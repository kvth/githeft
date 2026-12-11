// Package linkpreview fetches what a link preview shows of a web page: its
// title, description and image, from the Open Graph and Twitter meta tags
// or else the <title>.
package linkpreview

import (
	"context"
	"errors"
	"fmt"
	"io"
	"mime"
	"net"
	"net/http"
	"net/url"
	"strings"
	"sync"
	"syscall"
	"time"

	"golang.org/x/net/html"
)

type Preview struct {
	// URL is the page's address after redirects.
	URL         string
	Title       string
	Description string
	SiteName    string
	Image       []byte
	ImageType   string
}

const (
	maxPage  = 1 << 20
	maxImage = 2 << 20
	keep     = time.Hour
	maxCache = 500
)

// ErrNotPublic is returned for addresses that are not public http(s) ones:
// previews never reach into the local network.
var ErrNotPublic = errors.New("not a public web address")

// Fetcher fetches previews and keeps them for an hour.
type Fetcher struct {
	client *http.Client

	mu    sync.Mutex
	cache map[string]entry
}

type entry struct {
	p    Preview
	err  error
	when time.Time
}

// New returns a Fetcher that only connects to public addresses. With
// allowLocal it connects anywhere, for tests.
func New(allowLocal bool) *Fetcher {
	dialer := &net.Dialer{Timeout: 10 * time.Second}
	if !allowLocal {
		dialer.Control = func(network, address string, _ syscall.RawConn) error {
			host, _, err := net.SplitHostPort(address)
			if err != nil {
				return err
			}
			ip := net.ParseIP(host)
			if ip == nil || !public(ip) {
				return fmt.Errorf("%s: %w", host, ErrNotPublic)
			}
			return nil
		}
	}
	// No proxy: the address check needs to see where the page really is.
	transport := &http.Transport{
		DialContext:           dialer.DialContext,
		TLSHandshakeTimeout:   10 * time.Second,
		ResponseHeaderTimeout: 10 * time.Second,
		MaxIdleConns:          10,
		IdleConnTimeout:       30 * time.Second,
	}
	return &Fetcher{
		client: &http.Client{
			Transport: transport,
			Timeout:   20 * time.Second,
			CheckRedirect: func(req *http.Request, via []*http.Request) error {
				if len(via) >= 5 {
					return errors.New("too many redirects")
				}
				if req.URL.Scheme != "http" && req.URL.Scheme != "https" {
					return ErrNotPublic
				}
				return nil
			},
		},
		cache: map[string]entry{},
	}
}

func public(ip net.IP) bool {
	return !(ip.IsLoopback() || ip.IsPrivate() || ip.IsUnspecified() || ip.IsLinkLocalUnicast() ||
		ip.IsLinkLocalMulticast() || ip.IsInterfaceLocalMulticast() || ip.IsMulticast() ||
		// Carrier-grade NAT, 100.64.0.0/10.
		(ip.To4() != nil && ip.To4()[0] == 100 && ip.To4()[1]&0xc0 == 64))
}

// Get returns the preview of the page at raw.
func (f *Fetcher) Get(ctx context.Context, raw string) (Preview, error) {
	u, err := url.Parse(strings.TrimSpace(raw))
	if err != nil || (u.Scheme != "http" && u.Scheme != "https") || u.Host == "" {
		return Preview{}, ErrNotPublic
	}
	key := u.String()
	f.mu.Lock()
	e, ok := f.cache[key]
	f.mu.Unlock()
	if ok && time.Since(e.when) < keep {
		return e.p, e.err
	}
	p, err := f.fetch(ctx, u)
	if ctx.Err() != nil {
		return p, err // not the page's fault; try again next time
	}
	f.mu.Lock()
	if len(f.cache) >= maxCache {
		for k, e := range f.cache {
			if time.Since(e.when) >= keep || len(f.cache) >= maxCache {
				delete(f.cache, k)
			}
		}
	}
	f.cache[key] = entry{p, err, time.Now()}
	f.mu.Unlock()
	return p, err
}

func (f *Fetcher) fetch(ctx context.Context, u *url.URL) (Preview, error) {
	body, final, ctype, err := f.download(ctx, u.String(), maxPage, "text/html,application/xhtml+xml;q=0.9,*/*;q=0.5")
	if err != nil {
		return Preview{}, err
	}
	p := Preview{URL: final.String()}
	if mt, _, _ := mime.ParseMediaType(ctype); strings.HasPrefix(mt, "image/") && len(body) < maxPage {
		// A link straight to an image.
		p.Title = pathName(final)
		p.Image, p.ImageType = body, mt
		return p, nil
	}
	meta := parse(body)
	p.Title = first(meta["og:title"], meta["twitter:title"], meta["title"])
	p.Description = first(meta["og:description"], meta["twitter:description"], meta["description"])
	p.SiteName = first(meta["og:site_name"], final.Hostname())
	if p.Title == "" {
		p.Title = pathName(final)
	}
	if img := first(meta["og:image:secure_url"], meta["og:image"], meta["twitter:image"], meta["twitter:image:src"]); img != "" {
		if iu, err := final.Parse(img); err == nil && (iu.Scheme == "http" || iu.Scheme == "https") {
			data, _, ctype, err := f.download(ctx, iu.String(), maxImage, "image/*")
			mt, _, _ := mime.ParseMediaType(ctype)
			if err == nil && strings.HasPrefix(mt, "image/") {
				p.Image, p.ImageType = data, mt
			}
		}
	}
	return p, nil
}

func (f *Fetcher) download(ctx context.Context, raw string, limit int64, accept string) ([]byte, *url.URL, string, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, raw, nil)
	if err != nil {
		return nil, nil, "", err
	}
	req.Header.Set("Accept", accept)
	// Some sites only give their meta tags to browsers and link unfurlers.
	req.Header.Set("User-Agent", "Mozilla/5.0 (compatible; Githeft link preview)")
	res, err := f.client.Do(req)
	if err != nil {
		return nil, nil, "", err
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK {
		return nil, nil, "", fmt.Errorf("%s: %s", raw, res.Status)
	}
	data, err := io.ReadAll(io.LimitReader(res.Body, limit+1))
	if err != nil {
		return nil, nil, "", err
	}
	if int64(len(data)) > limit {
		if strings.HasPrefix(accept, "image/") {
			return nil, nil, "", fmt.Errorf("%s: image too large", raw)
		}
		data = data[:limit] // the head of a page is enough
	}
	return data, res.Request.URL, res.Header.Get("Content-Type"), nil
}

// parse collects the page's <title> and <meta> tags by name or property,
// lower case. It stops at <body>, where the meta tags have ended.
func parse(page []byte) map[string]string {
	meta := map[string]string{}
	z := html.NewTokenizer(strings.NewReader(string(page)))
	inTitle := false
	for {
		switch z.Next() {
		case html.ErrorToken:
			return meta
		case html.StartTagToken, html.SelfClosingTagToken:
			name, hasAttr := z.TagName()
			switch string(name) {
			case "body":
				return meta
			case "title":
				inTitle = true
			case "meta":
				var key, content string
				for hasAttr {
					var k, v []byte
					k, v, hasAttr = z.TagAttr()
					switch string(k) {
					case "property", "name":
						key = strings.ToLower(strings.TrimSpace(string(v)))
					case "content":
						content = strings.TrimSpace(string(v))
					}
				}
				if key != "" && content != "" {
					if _, seen := meta[key]; !seen {
						meta[key] = content
					}
				}
			}
		case html.TextToken:
			if inTitle {
				if _, seen := meta["title"]; !seen {
					meta["title"] = strings.Join(strings.Fields(string(z.Text())), " ")
				}
			}
		case html.EndTagToken:
			if name, _ := z.TagName(); string(name) == "title" {
				inTitle = false
			}
		}
	}
}

func first(s ...string) string {
	for _, v := range s {
		if v != "" {
			return v
		}
	}
	return ""
}

func pathName(u *url.URL) string {
	p := strings.Trim(u.Path, "/")
	if i := strings.LastIndexByte(p, '/'); i >= 0 {
		p = p[i+1:]
	}
	if p == "" {
		return u.Hostname()
	}
	if s, err := url.PathUnescape(p); err == nil {
		return s
	}
	return p
}
