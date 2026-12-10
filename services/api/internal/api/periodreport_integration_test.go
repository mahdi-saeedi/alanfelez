//go:build integration

package api_test

import (
	"archive/zip"
	"bytes"
	"io"
	"net/http"
	"strings"
	"testing"
)

// «گزارش دوره‌ای»: the sales summary and the .xlsx export of a period.
func TestPeriodReport(t *testing.T) {
	e := setup(t)
	e.enablePayments(true)
	st, id, authority, body := e.checkout(customer, "silver", "report-1")
	if st != 201 {
		t.Fatalf("checkout: %d %v", st, body)
	}
	if st, s := e.pay(id, authority, true); st != 200 || s != "paid" {
		t.Fatalf("pay: %d %s", st, s)
	}

	if st, _, _ := e.call(http.MethodGet, "/v1/admin/period-report", "", nil); st != 401 {
		t.Fatalf("anonymous: %d", st)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/period-report", "user", nil); st != 403 {
		t.Fatalf("customer: %d", st)
	}
	if st, _, _ := e.call(http.MethodGet, "/v1/admin/period-report?from=2026-12-10&to=2026-12-01", "support", nil); st != 400 {
		t.Fatalf("from after to: %d", st)
	}
	st, r, raw := e.call(http.MethodGet, "/v1/admin/period-report", "support", nil)
	plans, _ := r["plans"].([]any)
	if st != 200 || r["orders"] != float64(1) || r["buyers"] != float64(1) || len(plans) != 1 || !strings.Contains(raw, `"plan":"silver"`) || !strings.Contains(raw, `"kind":"new"`) {
		t.Fatalf("report: %d %s", st, raw)
	}

	if st, _, _ := e.rawCall(http.MethodGet, "/v1/admin/period-report/export", "user", "", nil); st != 403 {
		t.Fatalf("export as customer: %d", st)
	}
	st2, data, h := e.rawCall(http.MethodGet, "/v1/admin/period-report/export", "support", "", nil)
	if st2 != 200 || !strings.Contains(h.Get("Content-Type"), "spreadsheetml.sheet") || !strings.Contains(h.Get("Content-Disposition"), ".xlsx") {
		t.Fatalf("export: %d %v", st2, h)
	}
	z, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		t.Fatalf("not a zip: %v", err)
	}
	var buyers string
	for _, f := range z.File {
		if f.Name == "xl/worksheets/sheet3.xml" { // the buyers sheet
			rc, _ := f.Open()
			b, _ := io.ReadAll(rc)
			_ = rc.Close()
			buyers = string(b)
		}
	}
	if !strings.Contains(buyers, "09120000001") {
		t.Fatalf("the buyer is not on the buyers sheet: %s", buyers)
	}
	if n := e.auditCount("periodreport.export"); n != 1 {
		t.Fatalf("export not audited: %d", n)
	}
}
