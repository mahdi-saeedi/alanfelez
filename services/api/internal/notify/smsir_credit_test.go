package notify

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestSmsIrCredit(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/credit" || r.Header.Get("x-api-key") != "k" {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}
		_, _ = w.Write([]byte(`{"status":1,"message":"موفق","data":123456.5}`))
	}))
	defer srv.Close()
	got, err := SmsIr{BaseURL: srv.URL, APIKey: "k"}.Credit(context.Background())
	if err != nil || got != 123456.5 {
		t.Fatalf("credit = %v, %v", got, err)
	}
	if _, err := (SmsIr{BaseURL: srv.URL, APIKey: "wrong"}).Credit(context.Background()); err == nil {
		t.Fatal("a refused key must be an error")
	}
	if _, err := (SmsIr{BaseURL: srv.URL}).Credit(context.Background()); err == nil {
		t.Fatal("no key must be an error")
	}
}
