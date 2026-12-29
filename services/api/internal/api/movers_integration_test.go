//go:build integration

package api_test

import (
	"net/http"
	"strings"
	"testing"
)

// The movers rank paid series for everyone (owner, 2026-12-29), but never send their price or the amount it moved.
func TestPriceMoversShowPaidSeriesWithoutPrices(t *testing.T) {
	e := setup(t)
	e.seedPrices()
	st, _, raw := e.call(http.MethodGet, "/v1/prices/movers", "", nil)
	if st != 200 || !strings.Contains(raw, "copper-red-free") {
		t.Fatalf("anonymous: %d %.500s", st, raw)
	}
	for _, secret := range []string{"6464000", "6400000", "64000", `"amount"`, `"price"`} {
		if strings.Contains(raw, secret) {
			t.Fatalf("anonymous was served %s: %.500s", secret, raw)
		}
	}
}
