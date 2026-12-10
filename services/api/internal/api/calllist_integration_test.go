//go:build integration

package api_test

import (
	"net/http"
	"strings"
	"testing"
)

// «لیست تماس»: who bought today, the Friday rule is unit-tested in calllist_test.go.
func TestCallList(t *testing.T) {
	e := setup(t)
	e.call(http.MethodGet, "/v1/me", "gold", nil)
	gold := "00000000-0000-0000-0000-000000000003"
	e.grantGold()

	if st, _, _ := e.call(http.MethodGet, "/v1/admin/call-list?tab=bought&days=0", "", nil); st != 401 {
		t.Fatalf("anonymous: %d", st)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/call-list?tab=bought&days=0", "user", nil); st != 403 {
		t.Fatalf("customer: %d", st)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/call-list?tab=nope", "support", nil); st != 400 && st != 422 {
		t.Fatalf("bad tab: %d", st)
	}
	st, l, raw := e.call(http.MethodGet, "/v1/admin/call-list?tab=bought&days=0", "support", nil)
	items, _ := l["items"].([]any)
	if st != 200 || len(items) != 1 || !strings.Contains(raw, "Gol Test") {
		t.Fatalf("bought today: %d %s", st, raw)
	}
	if _, l, raw := e.call(http.MethodGet, "/v1/admin/call-list?tab=nobuy&days=0", "support", nil); len(l["items"].([]any)) != 0 {
		t.Fatalf("a buyer is on the no-purchase list: %s", raw)
	}

	// A call result on a note shows on the list.
	if st, _, raw := e.call(http.MethodPost, "/v1/admin/users/"+gold+"/notes", "support", map[string]any{"body": "از تجربه راضی بود", "outcome": "will_renew"}); st != 201 {
		t.Fatalf("note with outcome: %d %s", st, raw)
	}
	if _, l, raw := e.call(http.MethodGet, "/v1/admin/call-list?tab=bought&days=0", "support", nil); !strings.Contains(raw2(l), "will_renew") {
		t.Fatalf("outcome not on the list: %s", raw)
	}
	if st, _, raw := e.call(http.MethodPost, "/v1/admin/users/"+gold+"/notes", "support", map[string]any{"body": "x", "outcome": "bogus"}); st == 201 {
		t.Fatalf("a made-up outcome was accepted: %s", raw)
	}

	st, _, raw = e.call(http.MethodGet, "/v1/admin/call-list/export?tab=bought&days=0", "support", nil)
	if st != 200 || !strings.Contains(raw, "09") {
		t.Fatalf("export: %d %s", st, raw)
	}
	if n := e.count(`SELECT count(*) FROM app.audit_log WHERE action = 'calllist.export'`); n != 1 {
		t.Fatalf("export not audited: %d", n)
	}
}
