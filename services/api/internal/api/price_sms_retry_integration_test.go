//go:build integration

package api_test

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/alerts"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/notify"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
)

// scriptSMS answers each Send with the next scripted error (nil = delivered) and counts the calls.
type scriptSMS struct {
	results []error
	calls   int
}

func (s *scriptSMS) Name() string { return "script" }
func (s *scriptSMS) Send(context.Context, string, notify.Message) (int, error) {
	s.calls++
	if len(s.results) == 0 {
		return 0, nil
	}
	err := s.results[0]
	s.results = s.results[1:]
	return 0, err
}

// A price SMS that fails for a temporary reason is tried again (up to 3 attempts, 10 minutes apart) and a refusal of the
// message itself is final (owner, 2026-12-14: six refused alerts were simply lost).
func TestPriceSMSRetries(t *testing.T) {
	e := setup(t)
	e.seedPrices()
	e.grantGold()
	e.call(http.MethodGet, "/v1/me", "gold", nil)
	if _, err := e.pool.Exec(t.Context(), `INSERT INTO app.subscription_sms_metals (subscription_id, metal_id)
		SELECT s.id, m.id FROM app.subscriptions s, market.metals m WHERE s.user_id = '00000000-0000-0000-0000-000000000003' AND m.slug = 'copper'`); err != nil {
		t.Fatal(err)
	}
	sms := &scriptSMS{}
	svc := alerts.NewService(e.pool, sms, "https://alanfelez.ir", slog.New(slog.NewTextHandler(io.Discard, nil)))
	noon := func() time.Time {
		y, m, d := time.Now().In(prices.Tehran).AddDate(0, 0, 1).Date()
		return time.Date(y, m, d, 12, 0, 0, 0, prices.Tehran)
	}
	if _, err := svc.AutoAt(t.Context(), noon()); err != nil { // first run: the cursors start now
		t.Fatal(err)
	}
	src, _ := dbq.New(e.pool).GetSourceBySlug(t.Context(), "test")
	now := time.Now().UTC().Truncate(time.Second)
	change := func(price int64, after time.Duration) {
		t.Helper()
		if _, err := e.prices.Ingest(t.Context(), prices.Origin{SourceID: src.ID}, []prices.Quote{{Series: "copper-telecom-free", ObservedAt: now.Add(after), Price: price}}, prices.IngestOptions{}); err != nil {
			t.Fatal(err)
		}
	}
	older := func() { // pretend the last attempt was 11 minutes ago
		t.Helper()
		if _, err := e.pool.Exec(t.Context(), `UPDATE app.notifications SET created_at = created_at - interval '11 minutes'`); err != nil {
			t.Fatal(err)
		}
	}
	run := func() int {
		t.Helper()
		n, err := svc.AutoAt(t.Context(), noon())
		if err != nil {
			t.Fatal(err)
		}
		return n
	}
	count := func(where string) int { return e.count(`SELECT count(*) FROM app.notifications WHERE ` + where) }
	down := notify.TemporaryError{Err: errors.New("sms.ir unreachable")}

	// Temporary failures: attempt 1 and 2 fail, attempt 3 goes through.
	sms.results = []error{down, down, nil}
	change(7_150_000, 0)
	if run() != 0 || sms.calls != 1 || count("status = 'failed' AND dedupe_key LIKE '%#try1'") != 1 {
		t.Fatalf("attempt 1: calls %d", sms.calls)
	}
	if run() != 0 || sms.calls != 1 {
		t.Fatalf("retried before the wait: calls %d", sms.calls)
	}
	older()
	if run() != 0 || sms.calls != 2 || count("dedupe_key LIKE '%#try2'") != 1 {
		t.Fatalf("attempt 2: calls %d", sms.calls)
	}
	older()
	if run() != 1 || sms.calls != 3 || count("status = 'sent'") != 1 {
		t.Fatalf("attempt 3: calls %d", sms.calls)
	}
	older()
	if run() != 0 || sms.calls != 3 {
		t.Fatalf("sent again after success: calls %d", sms.calls)
	}

	// Three temporary failures in a row: the third is the final, logged failed; nothing more.
	sms.results, sms.calls = []error{down, down, down}, 0
	change(7_160_000, time.Second)
	for i := 0; i < 3; i++ {
		older()
		run()
	}
	older()
	if run() != 0 || sms.calls != 3 || count("status = 'failed' AND dedupe_key NOT LIKE '%#try%'") != 1 {
		t.Fatalf("final failure: calls %d", sms.calls)
	}

	// A refusal of the message itself is final at once and is not tried again.
	sms.results, sms.calls = []error{errors.New("sms.ir refused the message: HTTP 400")}, 0
	change(7_170_000, 2*time.Second)
	run()
	older()
	if run() != 0 || sms.calls != 1 {
		t.Fatalf("a refused message was tried again: calls %d", sms.calls)
	}
}
