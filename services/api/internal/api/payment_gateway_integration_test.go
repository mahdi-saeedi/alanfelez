//go:build integration

package api_test

import (
	"strings"
	"testing"
)

// The payment merchant code: admin only, write-only (never returned or audited), and removable.
func TestPaymentMerchant(t *testing.T) {
	e := setup(t)
	for _, tok := range []string{"", "user", "editor", "support"} {
		if st, _, _ := e.call("GET", "/v1/admin/payment-gateway", tok, nil); st != 401 && st != 403 {
			t.Fatalf("read by %q: %d", tok, st)
		}
		if st, _, _ := e.call("PUT", "/v1/admin/payment-gateway", tok, map[string]any{"merchant": "abc123"}); st != 401 && st != 403 {
			t.Fatalf("save by %q: %d", tok, st)
		}
	}
	st, body, raw := e.call("PUT", "/v1/admin/payment-gateway", "admin", map[string]any{"merchant": " SecretCode123 "})
	if st != 200 || body["configured"] != true || strings.Contains(raw, "SecretCode123") {
		t.Fatalf("save: %d %s", st, raw)
	}
	var audited int
	if err := e.pool.QueryRow(t.Context(), `SELECT count(*) FROM app.audit_log WHERE action = 'payment_merchant.update' AND to_jsonb(audit_log)::text NOT LIKE '%SecretCode123%'`).Scan(&audited); err != nil || audited != 1 {
		t.Fatalf("audit: %d %v", audited, err)
	}
	if _, _, raw := e.call("GET", "/v1/settings", "", nil); strings.Contains(raw, "SecretCode123") {
		t.Fatalf("public settings leak: %s", raw)
	}
	if _, _, raw := e.call("GET", "/v1/admin/settings", "admin", nil); strings.Contains(raw, "SecretCode123") {
		t.Fatalf("admin settings leak: %s", raw)
	}
	if st, _, _ := e.call("PUT", "/v1/admin/payment-gateway", "admin", map[string]any{"merchant": "two words"}); st != 400 {
		t.Fatalf("code with a space: %d", st)
	}
	if st, body, raw := e.call("PUT", "/v1/admin/payment-gateway", "admin", map[string]any{"merchant": ""}); st != 200 || body["configured"] != false {
		t.Fatalf("remove: %d %s", st, raw)
	}
}
