//go:build integration

package api_test

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"os"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/alanfelez/alanfelez/services/api/internal/api"
	"github.com/alanfelez/alanfelez/services/api/internal/auth"
	"github.com/alanfelez/alanfelez/services/api/internal/billing"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/payment/mock"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/httpx"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/live"
	"github.com/alanfelez/alanfelez/services/api/internal/testdb"
)

// Tokens understood by the fake verifier.
var principals = map[string]*auth.Principal{
	"admin":   {ID: uid("00000000-0000-0000-0000-00000000000a"), Username: "admin", Roles: []string{auth.RoleStaff, auth.RoleAdmin}},
	"editor":  {ID: uid("00000000-0000-0000-0000-00000000000e"), Username: "editor", Roles: []string{auth.RoleStaff, auth.RoleEditor}},
	"support": {ID: uid("00000000-0000-0000-0000-00000000000c"), Username: "support", Roles: []string{auth.RoleStaff, auth.RoleSupport}},
	"user": {ID: uid("00000000-0000-0000-0000-000000000001"), Username: "09120000001",
		Activity: "trader", Metals: []string{"copper", "zinc"}, Province: "تهران", Company: "بازرگانی نمونه"},
	"silver": {ID: uid("00000000-0000-0000-0000-000000000002"), Username: "09120000002"},
	"gold":   {ID: uid("00000000-0000-0000-0000-000000000003"), Username: "09120000003", GivenName: "Gol", FamilyName: "Test"},
}

type fakeVerifier struct{}

func (fakeVerifier) Verify(_ context.Context, raw string) (*auth.Principal, error) {
	if p, ok := principals[raw]; ok {
		return p, nil
	}
	return nil, errors.New("bad token")
}

func uid(s string) pgtype.UUID {
	var u pgtype.UUID
	if err := u.Scan(s); err != nil {
		panic(err)
	}
	return u
}

type env struct {
	t       *testing.T
	pool    *pgxpool.Pool
	prices  *prices.Service
	billing *billing.Service
	gw      *mock.Gateway
	srv     *httptest.Server
}

func setup(t *testing.T, opts ...api.Option) *env {
	t.Helper()
	pool := testdb.New(t)
	// The launch gift (migration 00296) is on in a fresh database; most tests expect `user` to be on the free plan.
	if _, err := pool.Exec(t.Context(), `UPDATE app.feature_flags SET enabled = false WHERE key = 'launch.gold'`); err != nil {
		t.Fatal(err)
	}
	log := slog.New(slog.NewTextHandler(io.Discard, nil))
	ps := prices.NewService(pool, nil, log)
	gw := mock.NewMemory("http://api.test")
	bs := billing.NewService(billing.Config{Pool: pool, Gateway: gw, CallbackURL: "http://web.test/checkout/callback", Log: log})
	r := chi.NewRouter()
	trusted, _ := httpx.ParsePrefixes([]string{"127.0.0.0/8", "::1/128"}) // the test client may set X-Forwarded-For
	r.Use(httpx.ClientInfo(trusted))
	api.Mount(r, api.NewServer(pool, ps, bs, opts...), fakeVerifier{}, live.NewHub(nil, log), log, trusted)
	srv := httptest.NewServer(r)
	t.Cleanup(srv.Close)
	return &env{t: t, pool: pool, prices: ps, billing: bs, gw: gw, srv: srv}
}

// call does an HTTP request and returns the status and the decoded JSON body.
func (e *env) call(method, path, token string, body any) (int, map[string]any, string) {
	e.t.Helper()
	return e.callH(method, path, token, body, nil)
}

// callH is call with extra request headers.
func (e *env) callH(method, path, token string, body any, headers map[string]string) (int, map[string]any, string) {
	e.t.Helper()
	var rd io.Reader
	if body != nil {
		b, _ := json.Marshal(body)
		rd = bytes.NewReader(b)
	}
	req, _ := http.NewRequestWithContext(e.t.Context(), method, e.srv.URL+path, rd)
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	for k, v := range headers {
		req.Header.Set(k, v)
	}
	res, err := http.DefaultClient.Do(req)
	if err != nil {
		e.t.Fatal(err)
	}
	defer func() { _ = res.Body.Close() }()
	raw, _ := io.ReadAll(res.Body)
	var m map[string]any
	_ = json.Unmarshal(raw, &m)
	return res.StatusCode, m, string(raw)
}

// seedPrices publishes two days of prices for a base and a non-base series through the automated path.
func (e *env) seedPrices() {
	e.t.Helper()
	q := dbq.New(e.pool)
	if _, err := e.pool.Exec(e.t.Context(), `INSERT INTO market.sources (slug, name_fa, provider) VALUES ('test', 'آزمایشی', 'test')`); err != nil {
		e.t.Fatal(err)
	}
	src, err := q.GetSourceBySlug(e.t.Context(), "test")
	if err != nil {
		e.t.Fatal(err)
	}
	now := time.Now().UTC().Truncate(time.Second)
	quotes := []prices.Quote{
		{Series: "copper-red-free", ObservedAt: now.Add(-100 * 24 * time.Hour), Price: 6_000_000},
		{Series: "copper-red-free", ObservedAt: now.Add(-24 * time.Hour), Price: 6_400_000},
		{Series: "copper-red-free", ObservedAt: now.Add(-time.Minute), Price: 6_464_000},
		{Series: "copper-lme", ObservedAt: now.Add(-time.Minute), Price: 980_000},
		{Series: "copper-telecom-free", ObservedAt: now.Add(-time.Minute), Price: 7_100_000}, // a paid (non-base) series
	}
	res, err := e.prices.Ingest(e.t.Context(), prices.Origin{SourceID: src.ID}, quotes, prices.IngestOptions{})
	if err != nil {
		e.t.Fatal(err)
	}
	for _, r := range res {
		if r.Outcome != prices.Stored {
			e.t.Fatalf("seed quote %d: %s %s", r.Index, r.Outcome, r.Message)
		}
	}
}

func TestLockedSeriesNeverReachTheFreeTier(t *testing.T) {
	e := setup(t)
	e.seedPrices()
	// IME (بورس کالا) prices are free (the plan table, 2026-10-26).
	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	now := time.Now().UTC().Truncate(time.Second)
	if _, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID}, []prices.Quote{
		{Series: "aluminum-ingot-ime", ObservedAt: now.Add(-100 * 24 * time.Hour), Price: 2_000_000},
		{Series: "aluminum-ingot-ime", ObservedAt: now.Add(-24 * time.Hour), Price: 2_100_000},
		{Series: "aluminum-ingot-ime", ObservedAt: now.Add(-time.Minute), Price: 2_121_000},
		// A row is listed once it has a price (rows without one stay off the site).
		{Series: "rebar-16-global", ObservedAt: now.Add(-time.Minute), Price: 55_000},
		{Series: "brass-yellow-global", ObservedAt: now.Add(-time.Minute), Price: 750_000},
		{Series: "cast-iron-scrap-global", ObservedAt: now.Add(-time.Minute), Price: 40_000},
	}, prices.IngestOptions{}); err != nil {
		t.Fatal(err)
	}

	if n := e.count(`SELECT count(*) FROM market.price_series WHERE slug = 'aluminum-bauxite-free'`); n != 1 {
		t.Fatalf("product list seed: aluminum-bauxite-free rows = %d", n)
	}
	for _, tok := range []string{"", "user"} {
		st, body, raw := e.call(http.MethodGet, "/v1/prices", tok, nil)
		if st != http.StatusOK {
			t.Fatalf("%q: status %d", tok, st)
		}
		// Domestic day prices (free market, Iran iron market) are Silver and Gold since 2026-10-26: listed by name in
		// lockedSeries for the 🔒 rows, never among the items and never with their prices.
		itemsJSON, _ := json.Marshal(body["items"])
		if strings.Contains(string(itemsJSON), "copper-telecom-free") || strings.Contains(string(itemsJSON), "copper-red-free") ||
			strings.Contains(raw, "7100000") || strings.Contains(raw, "6464000") {
			t.Fatalf("%q: locked series leaked: %s", tok, raw)
		}
		lockedJSON, _ := json.Marshal(body["lockedSeries"])
		if !strings.Contains(string(lockedJSON), `"slug":"copper-red-free"`) || len(body["lockedSeries"].([]any)) != int(body["lockedCount"].(float64)) {
			t.Fatalf("%q: lockedSeries: %s", tok, lockedJSON)
		}
		// Global (LME) prices are free for everyone (client, 2026-10-25).
		if !strings.Contains(raw, `"slug":"copper-lme"`) || !strings.Contains(raw, "980000") {
			t.Fatalf("%q: the free tier must see LME prices: %s", tok, raw)
		}
		for _, g := range []string{"rebar-16-global", "brass-yellow-global", "cast-iron-scrap-global"} {
			if !strings.Contains(raw, `"slug":"`+g+`"`) {
				t.Fatalf("%q: the free tier must see the global series %s", tok, g)
			}
		}
		// The client's product list (seed 45) is loaded, but a row with no price yet isn't listed, not even locked.
		if strings.Contains(raw, "aluminum-bauxite-free") {
			t.Fatalf("%q: a row without a price is listed: %s", tok, raw)
		}
		if body["lockedCount"].(float64) < 1 {
			t.Fatalf("%q: lockedCount = %v", tok, body["lockedCount"])
		}
		// The base series has the price, the daily change and the source.
		items := body["items"].([]any)
		var alu map[string]any
		for _, it := range items {
			if m := it.(map[string]any); m["series"].(map[string]any)["slug"] == "aluminum-ingot-ime" {
				alu = m
			}
		}
		if alu == nil || alu["price"].(map[string]any)["amount"] != "2121000" {
			t.Fatalf("%q: IME aluminium row = %v", tok, alu)
		}
		if ch := alu["change"].(map[string]any); ch["amount"] != "21000" || ch["bp"].(float64) != 100 {
			t.Fatalf("%q: change = %v, want +21000 / 100 bp", tok, ch)
		}
		// The source is the market, not the feed behind it (client, 2026-10-28).
		if alu["source"] != "بورس کالای ایران" {
			t.Fatalf("%q: source = %v", tok, alu["source"])
		}
	}

	// Non-base history is locked for free, and so is the history of market prices (client, 2026-10-28); the history of the
	// exchange and of the world prices is open to free users, every range (client, 2026-12-01).
	if st, body, _ := e.call(http.MethodGet, "/v1/series/copper-telecom-free/points", "user", nil); st != 403 || body["code"] != "FEATURE_LOCKED" || body["feature"] != "prices.full" || body["requiredPlan"] != "silver" {
		t.Fatalf("free non-base history: %d %v", st, body)
	}
	if st, body, _ := e.call(http.MethodGet, "/v1/series/aluminum-ingot-ime/points?range=MAX", "", nil); st != 200 || body["series"].(map[string]any)["slug"] != "aluminum-ingot-ime" {
		t.Fatalf("free IME history: %d %v", st, body)
	}
	if st, body, _ := e.call(http.MethodGet, "/v1/series/copper-lme/points?range=MAX", "", nil); st != 200 {
		t.Fatalf("free world MAX: %d %v", st, body)
	}
	if st, body, _ := e.call(http.MethodGet, "/v1/series/copper-red-free/points?range=1M", "", nil); st != 403 || body["code"] != "FEATURE_LOCKED" {
		t.Fatalf("free market history must stay locked: %d %v", st, body)
	}
	if st, body, _ := e.call(http.MethodGet, "/v1/series/copper-lme/points?range=1M", "", nil); st != 200 || body["series"].(map[string]any)["slug"] != "copper-lme" {
		t.Fatalf("free world 1M: %d %v", st, body)
	}
}

func TestPaidTierAfterManualGrant(t *testing.T) {
	e := setup(t)
	e.seedPrices()

	grant := map[string]any{"userId": "00000000-0000-0000-0000-000000000002", "plan": "silver", "days": 30, "note": "test"}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/subscriptions", "editor", grant); st != 403 {
		t.Fatalf("editor must not grant subscriptions: %d", st)
	}
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/subscriptions", "admin", grant); st != 201 || body["plan"] != "silver" {
		t.Fatalf("grant: %d %v", st, body)
	}

	if st, body, _ := e.call(http.MethodGet, "/v1/series/aluminum-ingot-ime/points?range=1M", "silver", nil); st != 200 || body["series"] == nil {
		t.Fatalf("silver IME history: %d %v", st, body)
	}

	st, body, _ := e.call(http.MethodGet, "/v1/me/entitlements", "silver", nil)
	if st != 200 || body["tier"] != "silver" || body["features"].(map[string]any)["prices.full"] != true || body["authenticated"] != true {
		t.Fatalf("entitlements: %d %v", st, body)
	}
	st, body, raw := e.call(http.MethodGet, "/v1/prices", "silver", nil)
	if st != 200 || body["lockedCount"].(float64) != 0 || !strings.Contains(raw, "copper-lme") {
		t.Fatalf("silver prices: %d %v", st, body)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/series/copper-red-free/points?range=MAX", "silver", nil); st != 200 {
		t.Fatalf("silver MAX: %d", st)
	}
	var n int
	if err := e.pool.QueryRow(t.Context(), `SELECT count(*) FROM app.audit_log WHERE action = 'subscription.grant'`).Scan(&n); err != nil || n != 1 {
		t.Fatalf("audit rows = %d, %v", n, err)
	}
}

func TestAdminRoles(t *testing.T) {
	e := setup(t)
	price := map[string]any{"series": "iron-rebar-free", "amount": "345000"}
	cases := []struct {
		method, path, token string
		body                any
		want                int
	}{
		{http.MethodGet, "/v1/admin/series", "", nil, 401},
		{http.MethodGet, "/v1/admin/series", "user", nil, 403},
		{http.MethodGet, "/v1/admin/series", "support", nil, 200},
		{http.MethodGet, "/v1/admin/sources", "support", nil, 200},
		{http.MethodGet, "/v1/admin/prices/quarantine", "support", nil, 200},
		{http.MethodPost, "/v1/admin/prices", "", price, 401},
		{http.MethodPost, "/v1/admin/prices", "support", price, 403},
		{http.MethodPost, "/v1/admin/prices", "user", price, 403},
		{http.MethodPost, "/v1/admin/prices", "editor", price, 201},
		{http.MethodGet, "/v1/prices", "forged", nil, 401},
	}
	for _, c := range cases {
		if st, body, _ := e.call(c.method, c.path, c.token, c.body); st != c.want {
			t.Errorf("%s %s as %q: %d, want %d (%v)", c.method, c.path, c.token, st, c.want, body)
		}
	}
}

func TestManualEntryGateAndAudit(t *testing.T) {
	e := setup(t)
	e.grantGold()
	at := time.Now().UTC().Add(-time.Hour).Truncate(time.Second)
	post := func(amount string, at time.Time, force bool) (int, map[string]any) {
		st, body, _ := e.call(http.MethodPost, "/v1/admin/prices", "editor",
			map[string]any{"series": "copper-red-free", "amount": amount, "observedAt": at, "force": force})
		return st, body
	}
	if st, body := post("6400000", at, false); st != 201 || body["status"] != "published" {
		t.Fatalf("first: %d %v", st, body)
	}
	if st, _ := post("6400000", at, false); st != 409 {
		t.Fatalf("duplicate: %d", st)
	}
	// +25 % is above the 15 % threshold: refused unless forced.
	if st, body := post("8000000", at.Add(time.Minute), false); st != 422 || body["code"] != "PRICE_JUMP" {
		t.Fatalf("jump: %d %v", st, body)
	}
	if st, body := post("8000000", at.Add(time.Minute), true); st != 201 || body["jumpBp"].(float64) != 2500 {
		t.Fatalf("forced jump: %d %v", st, body)
	}
	if st, _ := post("0", at, false); st != 400 {
		t.Fatalf("zero price: %d", st)
	}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/prices", "editor", map[string]any{"series": "nope", "amount": "1"}); st != 404 {
		t.Fatalf("unknown series: %d", st)
	}
	if st, _ := post("6400000", time.Now().Add(time.Hour), false); st != 400 {
		t.Fatalf("future: %d", st)
	}

	st, body, _ := e.call(http.MethodGet, "/v1/prices", "gold", nil)
	if st != 200 {
		t.Fatal(st)
	}
	for _, it := range body["items"].([]any) {
		m := it.(map[string]any)
		if m["series"].(map[string]any)["slug"] == "copper-red-free" {
			// Manual points show the market as the source, never "manual entry".
			if m["price"].(map[string]any)["amount"] != "8000000" || m["source"] != "بازار" {
				t.Fatalf("latest after manual entry: %v", m)
			}
		}
	}
	var n int
	if err := e.pool.QueryRow(t.Context(), `SELECT count(*) FROM app.audit_log WHERE action = 'price.manual_entry' AND actor_name = 'editor'`).Scan(&n); err != nil || n != 2 {
		t.Fatalf("audit rows = %d (%v), want 2", n, err)
	}
}

func TestBulkDryRunStoresNothing(t *testing.T) {
	e := setup(t)
	items := []map[string]any{
		{"series": "zinc-ingot-ime", "amount": "2600000"},
		{"series": "lead-ingot-ime", "amount": "1900000"},
		{"series": "missing", "amount": "1"},
		{"series": "zinc-ingot-ime", "amount": "x"},
	}
	st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": items, "dryRun": true})
	if st != 200 || body["stored"].(float64) != 0 {
		t.Fatalf("dry run: %d %v", st, body)
	}
	want := []string{"ok", "ok", "invalid", "invalid"}
	for i, it := range body["items"].([]any) {
		if got := it.(map[string]any)["status"]; got != want[i] {
			t.Errorf("row %d: %v, want %s", i, got, want[i])
		}
	}
	var n int
	_ = e.pool.QueryRow(t.Context(), `SELECT count(*) FROM market.price_points`).Scan(&n)
	if n != 0 {
		t.Fatalf("dry run stored %d points", n)
	}
	st, body, _ = e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": items[:2]})
	if st != 200 || body["stored"].(float64) != 2 {
		t.Fatalf("bulk: %d %v", st, body)
	}
}

func TestQuarantineReview(t *testing.T) {
	e := setup(t)
	e.grantGold()
	e.seedPrices()
	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	// An automated +50 % move is stored but held back.
	res, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID},
		[]prices.Quote{{Series: "copper-red-free", ObservedAt: time.Now().UTC().Truncate(time.Second), Price: 9_700_000}}, prices.IngestOptions{})
	if err != nil || res[0].Outcome != prices.Quarantined {
		t.Fatalf("ingest: %v %+v", err, res)
	}
	if _, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil); strings.Contains(raw, "9700000") {
		t.Fatal("a quarantined price was published")
	}
	st, body, _ := e.call(http.MethodGet, "/v1/admin/prices/quarantine", "support", nil)
	items := body["items"].([]any)
	if st != 200 || len(items) != 1 {
		t.Fatalf("quarantine list: %d %v", st, body)
	}
	id := items[0].(map[string]any)["id"].(string)
	if items[0].(map[string]any)["jumpBp"].(float64) < 1500 {
		t.Fatalf("jumpBp: %v", items[0])
	}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/prices/"+id+"/review", "support", map[string]any{"decision": "approve"}); st != 403 {
		t.Fatalf("support must not review: %d", st)
	}
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/"+id+"/review", "editor", map[string]any{"decision": "approve"}); st != 200 || body["status"] != "published" {
		t.Fatalf("approve: %d %v", st, body)
	}
	if _, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil); !strings.Contains(raw, "9700000") {
		t.Fatal("approved price is not the latest")
	}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/prices/"+id+"/review", "editor", map[string]any{"decision": "reject"}); st != 409 {
		t.Fatalf("second review: %d", st)
	}
}

// The change carries the date of the price it is measured from (the movers lists skip old ones).
func TestPriceRowSaysWhenThePreviousPriceWas(t *testing.T) {
	e := setup(t)
	e.seedPrices()
	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	now := time.Now().UTC().Truncate(time.Second)
	old := now.Add(-30 * 24 * time.Hour)
	if _, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID}, []prices.Quote{
		{Series: "aluminum-ingot-ime", ObservedAt: old, Price: 2_000_000},
		{Series: "aluminum-ingot-ime", ObservedAt: now.Add(-time.Minute), Price: 2_100_000},
	}, prices.IngestOptions{}); err != nil {
		t.Fatal(err)
	}
	_, body, raw := e.call(http.MethodGet, "/v1/prices", "", nil)
	previous := map[string]string{}
	for _, it := range body["items"].([]any) {
		row := it.(map[string]any)
		at, _ := row["previousAt"].(string)
		previous[row["series"].(map[string]any)["slug"].(string)] = at
	}
	if at, err := time.Parse(time.RFC3339, previous["aluminum-ingot-ime"]); err != nil || !at.Equal(old) {
		t.Fatalf("aluminum-ingot-ime previousAt %q, want %s: %s", previous["aluminum-ingot-ime"], old, raw)
	}
	// copper-lme has one price only: no earlier price, so no date.
	if at, listed := previous["copper-lme"]; !listed || at != "" {
		t.Fatalf("copper-lme previousAt %q: %s", at, raw)
	}
}

// Migration 00328 on a database shaped like the live one: wrong brass values are unpublished, the owner's file takes
// their place (one published price a day), a matching day stays, and nothing after the file's last day changes.
func TestBrassWorldHistoryIsReplacedByTheCorrectedFile(t *testing.T) {
	e := setup(t)
	if _, err := e.pool.Exec(t.Context(), `
		INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
		SELECT s.id, (v.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', v.minor,
		       (SELECT id FROM market.sources WHERE slug = 'world-price'), true
		FROM (VALUES ('2021-11-29', 737000), ('2024-10-01', 713000), ('2026-12-07', 800300)) AS v (d, minor)
		JOIN market.price_series s ON s.slug = 'brass-yellow-global'`); err != nil {
		t.Fatal(err)
	}
	apply := func(sql []byte, err error) {
		if err != nil {
			t.Fatal(err)
		}
		up, _, found := strings.Cut(string(sql), "-- +goose Down")
		if !found {
			t.Fatal("no Down marker")
		}
		if _, err := e.pool.Exec(t.Context(), up); err != nil {
			t.Fatal(err)
		}
	}
	apply(os.ReadFile("../../migrations/00328_brass_world_history_fix.sql"))
	const series = ` FROM market.price_points p JOIN market.price_series s ON s.id = p.series_id
		WHERE s.slug = 'brass-yellow-global' AND p.status = 'published' AND (p.observed_at AT TIME ZONE 'Asia/Tehran')::date `
	for day, minor := range map[string]int{"2021-11-29": 737000, "2024-10-01": 902500, "2026-12-02": 1183000, "2026-12-07": 800300} {
		if n := e.count(`SELECT count(*)` + series + `= '` + day + `' AND p.price_minor = ` + strconv.Itoa(minor)); n != 1 {
			t.Fatalf("%s at %d: %d rows", day, minor, n)
		}
	}
	if n := e.count(`SELECT count(*)` + series + `BETWEEN '2021-11-29' AND '2026-12-02'`); n != 1276 {
		t.Fatalf("published days in the file's range = %d, want 1276", n)
	}
	// The latest price is the newest point, measured from the file's last day.
	if n := e.count(`SELECT count(*) FROM market.price_latest l JOIN market.price_series s ON s.id = l.series_id
		WHERE s.slug = 'brass-yellow-global' AND l.price_minor = 800300 AND l.prev_close_minor = 1183000`); n != 1 {
		t.Fatal("price_latest was not rebuilt")
	}
	// Migration 00329 then takes the low December values off; the latest is the file's last day again.
	apply(os.ReadFile("../../migrations/00329_brass_december_low_values.sql"))
	if n := e.count(`SELECT count(*)` + series + `BETWEEN '2026-12-03' AND '2026-12-23'`); n != 0 {
		t.Fatalf("low December values still published: %d", n)
	}
	if n := e.count(`SELECT count(*) FROM market.price_latest l JOIN market.price_series s ON s.id = l.series_id
		WHERE s.slug = 'brass-yellow-global' AND l.price_minor = 1183000`); n != 1 {
		t.Fatal("price_latest still points at a removed value")
	}
}

// The sellers behind a market price (migration 00332): ordered, priced at the best, shown only with the price.
func TestPriceSellers(t *testing.T) {
	e := setup(t)
	e.grantGold()
	e.seedPrices()
	seller := func(name, amount string) map[string]any {
		return map[string]any{"name": name, "phone": "09121234567", "amount": amount}
	}
	items := []map[string]any{{"series": "copper-red-free", "amount": "1", "force": true, "offers": []any{seller("Ali", "7000000"), seller("Sara", "6500000")}}}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "support", map[string]any{"items": items}); st != 403 {
		t.Fatalf("support may not enter prices: %d", st)
	}
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": items, "dryRun": true}); st != 200 || e.count(`SELECT count(*) FROM market.price_offers`) != 0 {
		t.Fatalf("dry run: %d %v", st, body)
	}
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": items}); st != 200 || body["stored"].(float64) != 1 {
		t.Fatalf("bulk: %d %v", st, body)
	}
	// This series is scrap: the highest comes first, and is the price.
	_, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil)
	a, b := strings.Index(raw, `"Ali"`), strings.Index(raw, `"Sara"`)
	if a < 0 || b < 0 || a > b || !strings.Contains(raw, `"price":{"amount":"7000000"`) {
		t.Fatalf("sellers for gold: %s", raw)
	}
	for _, tok := range []string{"", "user"} {
		if _, _, raw := e.call(http.MethodGet, "/v1/prices", tok, nil); strings.Contains(raw, "09121234567") || strings.Contains(raw, `"Sara"`) {
			t.Fatalf("sellers leaked to %q: %s", tok, raw)
		}
	}
	// A price entered without sellers leaves the old list out of date: it is no longer shown.
	time.Sleep(1100 * time.Millisecond) // a later second: the same one would be the same point
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": []map[string]any{{"series": "copper-red-free", "amount": "6600000", "force": true}}}); st != 200 {
		t.Fatalf("plain price: %d %v", st, body)
	}
	if _, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil); strings.Contains(raw, `"Sara"`) {
		t.Fatalf("stale sellers shown: %s", raw)
	}
	// More than five sellers are all kept (owner, 2026-12-27: no fixed number).
	time.Sleep(1100 * time.Millisecond)
	many := []any{}
	for i := range 12 {
		many = append(many, seller(fmt.Sprintf("seller-%02d", i), fmt.Sprint(6000000+i)))
	}
	if st, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": []map[string]any{{"series": "copper-red-free", "amount": "1", "force": true, "offers": many}}}); st != 200 || e.count(`SELECT count(*) FROM market.price_offers`) != 12 {
		t.Fatalf("twelve sellers: %d %v", st, body)
	}
	if _, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil); !strings.Contains(raw, `"seller-00"`) || !strings.Contains(raw, `"seller-11"`) {
		t.Fatalf("twelve sellers shown: %s", raw)
	}
	// A bad phone number is reported on its row and nothing is stored for it.
	bad := []map[string]any{{"series": "copper-red-free", "amount": "1", "offers": []any{map[string]any{"name": "x", "phone": "12", "amount": "5"}}}}
	if _, body, _ := e.call(http.MethodPost, "/v1/admin/prices/bulk", "editor", map[string]any{"items": bad}); body["items"].([]any)[0].(map[string]any)["status"] != "invalid" {
		t.Fatalf("bad phone: %v", body)
	}
}
