//go:build integration

package api_test

import (
	"net/http"
	"strings"
	"testing"
)

// The audit log page (admin only) and the SMS credit card (staff).
func TestAdminWatch(t *testing.T) {
	e := setup(t)
	e.call(http.MethodGet, "/v1/me", "gold", nil)
	gold := "00000000-0000-0000-0000-000000000003"
	// Something audited to look for.
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/users/"+gold+"/notes", "support", map[string]any{"body": "x"}); st != 201 {
		t.Fatalf("note: %d", st)
	}

	if st, _, _ := e.call(http.MethodGet, "/v1/admin/audit-log", "", nil); st != 401 {
		t.Fatalf("anonymous: %d", st)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/audit-log", "support", nil); st != 403 {
		t.Fatalf("support reads the audit log: %d", st)
	}
	st, l, raw := e.call(http.MethodGet, "/v1/admin/audit-log?action=customer.", "admin", nil)
	items, _ := l["items"].([]any)
	if st != 200 || len(items) != 1 || l["total"] != float64(1) || !strings.Contains(raw, `"action":"customer.note"`) || !strings.Contains(raw, `"actorName":"support"`) {
		t.Fatalf("audit log: %d %s", st, raw)
	}
	if _, l, _ := e.call(http.MethodGet, "/v1/admin/audit-log?actor=nobody", "admin", nil); len(l["items"].([]any)) != 0 {
		t.Fatal("actor filter ignored")
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/audit-log?from=2026-12-10&to=2026-12-01", "admin", nil); st != 400 {
		t.Fatalf("from after to: %d", st)
	}

	if st, _, _ := e.call(http.MethodGet, "/v1/admin/sms-credit", "user", nil); st != 403 {
		t.Fatalf("customer reads the SMS credit: %d", st)
	}
	if st, c, raw := e.call(http.MethodGet, "/v1/admin/sms-credit", "support", nil); st != 200 || c["configured"] != false {
		t.Fatalf("sms credit without a provider: %d %s", st, raw)
	}
}
