//go:build integration

package api_test

import (
	"encoding/json"
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
)

// A hidden market price gives away its monthly average and nothing else (owner, 2026-12-30).
func TestLockedMonthlyAverage(t *testing.T) {
	e := setup(t)
	e.seedPrices()
	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	now := time.Now().UTC().Truncate(time.Second)
	day := 24 * time.Hour
	if _, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID}, []prices.Quote{
		{Series: "copper-telecom-free", ObservedAt: now.Add(-40 * day), Price: 5_000_000}, // too old to count
		{Series: "copper-telecom-free", ObservedAt: now.Add(-3 * day), Price: 6_900_000},
		{Series: "copper-telecom-free", ObservedAt: now.Add(-2 * day), Price: 7_000_000},
	}, prices.IngestOptions{}); err != nil {
		t.Fatal(err)
	}

	for _, tok := range []string{"", "user"} {
		st, body, raw := e.call(http.MethodGet, "/v1/prices", tok, nil)
		if st != http.StatusOK {
			t.Fatalf("%q: status %d", tok, st)
		}
		got, _ := json.Marshal(body["lockedAverages"])
		// 6,900,000 + 7,000,000 + 7,100,000 (today), one close a day.
		if !strings.Contains(string(got), `{"amount":"7000000","series":"copper-telecom-free"}`) {
			t.Fatalf("%q: averages: %s", tok, got)
		}
		// copper-red-free has two days inside the month: no average, it would be nearly the price itself.
		if strings.Contains(string(got), "copper-red-free") {
			t.Fatalf("%q: an average from too few days: %s", tok, got)
		}
		if strings.Contains(raw, "7100000") || strings.Contains(raw, "6464000") {
			t.Fatalf("%q: a current locked price leaked: %s", tok, raw)
		}
	}
}
