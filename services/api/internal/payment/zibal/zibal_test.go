package zibal

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/alanfelez/alanfelez/services/api/internal/payment"
)

// answers serves the given body per API path and records what was sent.
func answers(t *testing.T, merchant string, byPath map[string]string) (*Gateway, map[string]map[string]any) {
	t.Helper()
	sent := map[string]map[string]any{}
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		var body map[string]any
		_ = json.NewDecoder(r.Body).Decode(&body)
		sent[r.URL.Path] = body
		_, _ = w.Write([]byte(byPath[r.URL.Path]))
	}))
	t.Cleanup(srv.Close)
	return New(srv.URL, func(context.Context) (string, error) { return merchant, nil }), sent
}

func TestRequest(t *testing.T) {
	g, sent := answers(t, "secret-code", map[string]string{"/v1/request": `{"result":100,"trackId":15966442233311}`})
	s, err := g.Request(t.Context(), payment.Request{OrderID: "o1", AmountRial: 5_000_000, CallbackURL: "https://x/cb", Mobile: "+989121234567"})
	if err != nil || s.Authority != "15966442233311" || !strings.HasSuffix(s.RedirectURL, "/start/15966442233311") {
		t.Fatalf("%+v %v", s, err)
	}
	if b := sent["/v1/request"]; b["merchant"] != "secret-code" || b["amount"] != float64(5_000_000) || b["mobile"] != "09121234567" {
		t.Fatalf("sent %v", b)
	}
}

func TestRequestRefused(t *testing.T) {
	g, _ := answers(t, "secret-code", map[string]string{"/v1/request": `{"result":115}`})
	_, err := g.Request(t.Context(), payment.Request{AmountRial: 5000})
	if !errors.Is(err, payment.ErrUnavailable) || !strings.Contains(err.Error(), "115") || strings.Contains(err.Error(), "secret-code") {
		t.Fatal(err)
	}
	g, sent := answers(t, "", nil)
	if _, err := g.Request(t.Context(), payment.Request{}); !errors.Is(err, payment.ErrUnavailable) || len(sent) != 0 {
		t.Fatalf("no merchant code: %v %v", err, sent)
	}
}

func TestVerify(t *testing.T) {
	for name, c := range map[string]struct {
		verify, inquiry string
		ref             string
		err             error
	}{
		"paid":               {verify: `{"result":100,"amount":7000,"refNumber":445566,"cardNumber":"62741****44"}`, ref: "445566"},
		"paid, no receipt":   {verify: `{"result":100,"amount":7000,"refNumber":null}`, ref: "123"},
		"again":              {verify: `{"result":201}`, inquiry: `{"result":100,"status":1,"amount":7000,"refNumber":"9"}`, ref: "9"},
		"again, refunded":    {verify: `{"result":201}`, inquiry: `{"result":100,"status":15,"amount":7000}`, err: payment.ErrDeclined},
		"not paid":           {verify: `{"result":202}`, err: payment.ErrDeclined},
		"other amount":       {verify: `{"result":100,"amount":1000}`, err: payment.ErrDeclined},
		"busy":               {verify: `{"result":-1}`, err: payment.ErrUnavailable},
		"wrong server IP":    {verify: `{"result":115}`, err: payment.ErrUnavailable},
		"not even an answer": {verify: `<html>`, err: payment.ErrUnavailable},
	} {
		g, _ := answers(t, "m", map[string]string{"/v1/verify": c.verify, "/v1/inquiry": c.inquiry})
		v, err := g.Verify(t.Context(), "123", 7000)
		if !errors.Is(err, c.err) || v.RefID != c.ref {
			t.Errorf("%s: %+v %v", name, v, err)
		}
	}
}

func TestCallback(t *testing.T) {
	g := New(BaseURL, nil)
	if a, ok := g.Callback(map[string]string{"trackId": "5", "success": "1"}); a != "5" || !ok {
		t.Fatal(a, ok)
	}
	if _, ok := g.Callback(map[string]string{"trackId": "5", "success": "0"}); ok {
		t.Fatal("cancelled payment reported as paid")
	}
}
