package jobs

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

func TestFetchUSDToman(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-API-Key") != "k" || r.URL.Query().Get("slugs") != "tether" || r.URL.Query().Get("key") != "" {
			http.Error(w, "no", http.StatusForbidden)
			return
		}
		_, _ = w.Write([]byte(`{"status":"success","data":{"tether":{"price_irt":296056.33}}}`))
	}))
	defer srv.Close()
	got, err := fetchUSDToman(context.Background(), srv.Client(), USDRateConfig{APIKey: "k", BaseURL: srv.URL, Slug: "tether"})
	if err != nil || got != 296056.33 {
		t.Fatalf("got %v, %v", got, err)
	}
	if _, err := fetchUSDToman(context.Background(), srv.Client(), USDRateConfig{APIKey: "bad", BaseURL: srv.URL, Slug: "tether"}); err == nil {
		t.Fatal("a 403 must be an error")
	}
	if _, err := fetchUSDToman(context.Background(), srv.Client(), USDRateConfig{APIKey: "k", BaseURL: srv.URL, Slug: "nothing"}); err == nil {
		t.Fatal("an unknown slug must be an error")
	}
}

func TestCheckUSDRial(t *testing.T) {
	now := time.Date(2026, 12, 17, 10, 0, 0, 0, time.UTC)
	fresh := &usdRateValue{Rial: 2_960_000, UpdatedAt: now.Add(-10 * time.Minute).Format(time.RFC3339)}
	stale := &usdRateValue{Rial: 2_960_000, UpdatedAt: now.Add(-48 * time.Hour).Format(time.RFC3339)}
	cases := []struct {
		name string
		rial int64
		prev *usdRateValue
		ok   bool
	}{
		{"first price", 2_960_000, nil, true},
		{"small move", 2_990_000, fresh, true},
		{"too small (unit mix-up)", 29_600, nil, false},
		{"too big", 900_000_000, nil, false},
		{"big jump on a fresh price", 4_000_000, fresh, false},
		{"big jump on a stale price", 4_000_000, stale, true},
	}
	for _, c := range cases {
		if err := checkUSDRial(c.rial, c.prev, now); (err == nil) != c.ok {
			t.Errorf("%s: err=%v, want ok=%v", c.name, err, c.ok)
		}
	}
}
