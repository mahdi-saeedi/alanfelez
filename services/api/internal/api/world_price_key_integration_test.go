//go:build integration

package api_test

import (
	"strings"
	"testing"
)

// The brsapi.ir key: admin only, write-only (never returned or audited), and removable.
func TestWorldPriceKey(t *testing.T) {
	e := setup(t)
	for _, tok := range []string{"", "gold", "editor"} {
		if st, _, _ := e.call("GET", "/v1/admin/world-price-key", tok, nil); st != 401 && st != 403 {
			t.Fatalf("read as %q: %d", tok, st)
		}
		if st, _, _ := e.call("PUT", "/v1/admin/world-price-key", tok, map[string]any{"key": "abc123"}); st != 401 && st != 403 {
			t.Fatalf("write as %q: %d", tok, st)
		}
	}
	st, body, raw := e.call("PUT", "/v1/admin/world-price-key", "admin", map[string]any{"key": " SecretKey123 "})
	if st != 200 || body["configured"] != true || strings.Contains(raw, "SecretKey123") {
		t.Fatalf("save: %d %s", st, raw)
	}
	var audited int
	if err := e.pool.QueryRow(t.Context(), `SELECT count(*) FROM app.audit_log WHERE action = 'world_price_key.update' AND to_jsonb(audit_log)::text NOT LIKE '%SecretKey123%'`).Scan(&audited); err != nil || audited != 1 {
		t.Fatalf("audit: %d %v", audited, err)
	}
	if st, _, _ := e.call("PUT", "/v1/admin/world-price-key", "admin", map[string]any{"key": "two words"}); st != 400 {
		t.Fatalf("key with a space: %d", st)
	}
	if st, body, raw := e.call("PUT", "/v1/admin/world-price-key", "admin", map[string]any{"key": ""}); st != 200 || body["configured"] != false {
		t.Fatalf("remove: %d %s", st, raw)
	}
}
