package brsapi

import (
	"context"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/prices/source"
)

const cfg = `{"series":{"copper-lme":"Cu","aluminum-lme":"Al"}}`

func fetch(t *testing.T, url, key string) (int, []int64, error) {
	t.Helper()
	f, err := Factory(url, func(context.Context) (string, error) { return key, nil })([]byte(cfg), source.Deps{})
	if err != nil {
		t.Fatal(err)
	}
	q, err := f.Fetch(t.Context(), time.Now())
	var p []int64
	for _, x := range q {
		p = append(p, x.Price)
	}
	return len(q), p, err
}

func TestFetch(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Query().Get("key") != "good-key" {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}
		_, _ = w.Write([]byte(`{"metal_precious":[],"metal_base":[{"symbol":"Cu","price":12024,"time_unix":1798109388},{"symbol":"Al","price":2627.3,"time_unix":1798109451},{"symbol":"Ni","price":15045.02,"time_unix":1798109487}]}`))
	}))
	defer srv.Close()

	n, p, err := fetch(t, srv.URL, "good-key")
	if err != nil || n != 2 || p[0] != 262730 || p[1] != 1202400 {
		t.Fatalf("got %d %v %v", n, p, err)
	}
	if n, _, err := fetch(t, srv.URL, ""); n != 0 || err != nil {
		t.Fatalf("without a key: %d %v", n, err)
	}
	if _, _, err := fetch(t, srv.URL, "secret-bad"); err == nil || strings.Contains(err.Error(), "secret-bad") {
		t.Fatalf("bad key: %v", err)
	}
	if _, _, err := fetch(t, "http://127.0.0.1:1", "secret-bad"); err == nil || strings.Contains(err.Error(), "secret-bad") {
		t.Fatalf("unreachable: %v", err)
	}
}
