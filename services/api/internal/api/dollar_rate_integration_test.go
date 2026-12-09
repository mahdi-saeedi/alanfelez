//go:build integration

package api_test

import (
	"net/http"
	"testing"
)

// The dollar price: public to read, editor/admin to write, one value with no history, every change audited.
func TestDollarRate(t *testing.T) {
	e := setup(t)

	// the migrations leave it at the owner's 293 000 Toman (17 Azar 1405, 00278)
	st, body, raw := e.call(http.MethodGet, "/v1/dollar-rate", "", nil)
	if st != 200 || body["rial"] != float64(2_930_000) || body["updatedAt"] == nil {
		t.Fatalf("anonymous read: %d %s", st, raw)
	}

	in := map[string]any{"rial": 2_950_000}
	for _, who := range []string{"", "user", "support"} { // not staff who write: 401 or 403, value unchanged
		if st, _, _ := e.call(http.MethodPut, "/v1/admin/dollar-rate", who, in); st != 401 && st != 403 {
			t.Fatalf("%q must not write: %d", who, st)
		}
	}
	if _, body, _ := e.call(http.MethodGet, "/v1/dollar-rate", "", nil); body["rial"] != float64(2_930_000) {
		t.Fatalf("a refused write changed the price: %v", body)
	}

	for _, bad := range []int{0, -5, 1_000_000_000_000} {
		if st, _, _ := e.call(http.MethodPut, "/v1/admin/dollar-rate", "editor", map[string]any{"rial": bad}); st != 400 {
			t.Fatalf("rial %d: want 400, got %d", bad, st)
		}
	}

	if st, body, raw := e.call(http.MethodPut, "/v1/admin/dollar-rate", "editor", in); st != 200 || body["rial"] != float64(2_950_000) {
		t.Fatalf("editor write: %d %s", st, raw)
	}
	if _, body, _ := e.call(http.MethodGet, "/v1/dollar-rate", "", nil); body["rial"] != float64(2_950_000) {
		t.Fatalf("read after write: %v", body)
	}
	if n := e.count(`SELECT count(*) FROM app.site_settings WHERE key = 'usd_rate'`); n != 1 {
		t.Fatalf("one row only, got %d", n)
	}
	if n := e.count(`SELECT count(*) FROM app.audit_log WHERE action = 'dollar_rate.update'`); n != 1 {
		t.Fatalf("audit rows: %d", n)
	}
}
