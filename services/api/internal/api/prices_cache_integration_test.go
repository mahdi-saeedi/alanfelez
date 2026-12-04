//go:build integration

package api_test

import (
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/api"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/respcache"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
)

// The price list cache must never hand a paid row to a caller who may not see it, whoever filled the cache first.
func TestPriceListCacheNeverCrossesTiers(t *testing.T) {
	mem := respcache.NewMemory()
	e := setup(t, api.WithCache(mem))
	e.grantGold()
	e.seedPrices()

	// Gold asks first, so the cache holds the full list under the "sees all" key.
	if st, _, raw := e.call(http.MethodGet, "/v1/prices", "gold", nil); st != 200 || !strings.Contains(raw, "copper-telecom-free") {
		t.Fatalf("gold: %d, paid row missing: %.200s", st, raw)
	}
	// Anonymous and the free user must still get the locked version: the paid row only by name, never its price.
	for _, who := range []string{"", "user"} {
		st, body, raw := e.call(http.MethodGet, "/v1/prices", who, nil)
		if st != 200 {
			t.Fatalf("%q: %d", who, st)
		}
		if strings.Contains(raw, "7100000") {
			t.Fatalf("%q was served a paid price from the cache: %.300s", who, raw)
		}
		if body["lockedCount"].(float64) < 1 {
			t.Fatalf("%q: lockedCount %v", who, body["lockedCount"])
		}
	}
	// A repeat of the same request is answered from the cache.
	before := mem.Hits()
	e.call(http.MethodGet, "/v1/prices", "", nil)
	if mem.Hits() != before+1 {
		t.Fatalf("a repeated request did not hit the cache (hits %d → %d)", before, mem.Hits())
	}
}

// A price write bumps the generation, so the next request shows the new price at once; until then the cached list is served.
func TestPriceListCacheIsRenewedByABump(t *testing.T) {
	mem := respcache.NewMemory()
	e := setup(t, api.WithCache(mem))
	e.seedPrices()
	_, _, first := e.call(http.MethodGet, "/v1/prices?market=global", "", nil)

	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	if _, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID},
		[]prices.Quote{{Series: "copper-lme", ObservedAt: time.Now().UTC().Truncate(time.Second), Price: 990_000}}, prices.IngestOptions{}); err != nil {
		t.Fatal(err)
	}
	if _, _, raw := e.call(http.MethodGet, "/v1/prices?market=global", "", nil); raw != first {
		t.Fatalf("expected the cached list before the bump")
	}
	mem.Bump()
	if _, _, raw := e.call(http.MethodGet, "/v1/prices?market=global", "", nil); !strings.Contains(raw, "990000") {
		t.Fatalf("the new price is missing after the bump: %.300s", raw)
	}
}

// A locked chart stays locked when the same chart was cached for someone who may read it.
func TestHistoryCacheKeepsTheAccessCheck(t *testing.T) {
	mem := respcache.NewMemory()
	e := setup(t, api.WithCache(mem))
	e.grantGold()
	e.seedPrices()
	if st, _, _ := e.call(http.MethodGet, "/v1/series/copper-telecom-free/points?range=1M", "gold", nil); st != 200 {
		t.Fatalf("gold history: %d", st)
	}
	if st, _, raw := e.call(http.MethodGet, "/v1/series/copper-telecom-free/points?range=1M", "", nil); st == 200 || strings.Contains(raw, "7100000") {
		t.Fatalf("anonymous got a paid history from the cache: %d %.200s", st, raw)
	}
}
