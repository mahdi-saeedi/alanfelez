//go:build integration

package api_test

import (
	"net/http"
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/subscription"
)

// The launch gift: free Gold until the end of 30 Azar for accounts with a mobile number and no plan.
func TestLaunchGold(t *testing.T) {
	giftRunning(t)
	e := setup(t)
	tier := func(tok string) any {
		_, b, _ := e.call(http.MethodGet, "/v1/me/entitlements", tok, nil)
		return b["tier"]
	}
	setFlag := func(on bool) {
		if _, err := e.pool.Exec(t.Context(), `UPDATE app.feature_flags SET enabled = $1 WHERE key = 'launch.gold'`, on); err != nil {
			t.Fatal(err)
		}
	}

	// Off: nobody gets it and the site shows no banner.
	if tier("user") != "free" {
		t.Fatal("gift given while the flag is off")
	}
	if _, site, _ := e.call(http.MethodGet, "/v1/site", "", nil); site["launchGold"] != nil {
		t.Fatalf("banner while off: %v", site["launchGold"])
	}

	// On: the site says so, a mobile account gets Gold, a staff account does not, anonymous stays free.
	setFlag(true)
	if _, site, _ := e.call(http.MethodGet, "/v1/site", "", nil); site["launchGold"] == nil {
		t.Fatal("no banner while on")
	}
	if tier("user") != "gold" {
		t.Fatal("mobile account did not get the gift")
	}
	if tier("admin") != "free" || tier("") != "free" {
		t.Fatal("staff or anonymous got the gift")
	}
	// Once only, and it ends where the site says.
	if tier("user") != "gold" || e.count(`SELECT count(*) FROM app.subscriptions WHERE note = 'launch-gift'`) != 1 {
		t.Fatal("the gift was given twice")
	}
	// A paying account is left alone.
	grant := map[string]any{"userId": "00000000-0000-0000-0000-000000000002", "plan": "silver", "days": 30, "note": "paid"}
	if st, _, _ := e.call(http.MethodPost, "/v1/admin/subscriptions", "admin", grant); st != 201 {
		t.Fatalf("grant: %d", st)
	}
	if tier("silver") != "silver" || e.count(`SELECT count(*) FROM app.subscriptions WHERE note = 'launch-gift'`) != 1 {
		t.Fatal("an account with a plan got the gift")
	}
	// Ended gift is not given again, even with the flag on.
	_, _ = e.pool.Exec(t.Context(), `UPDATE app.subscriptions SET starts_at = now() - interval '2 days', ends_at = now() - interval '1 day' WHERE note = 'launch-gift'`)
	if tier("user") != "free" {
		t.Fatal("an ended gift came back")
	}
}

// Buying is open during the gift (owner, 2026-12-28): what is bought starts when the gift ends, even for an account
// that has not been seen before the quote.
func TestLaunchGoldThenBuy(t *testing.T) {
	giftRunning(t)
	e := setup(t)
	if _, err := e.pool.Exec(t.Context(), `UPDATE app.feature_flags SET enabled = true WHERE key = 'launch.gold'`); err != nil {
		t.Fatal(err)
	}
	for plan, kind := range map[string]string{"gold": "renewal", "silver": "downgrade"} {
		st, q, raw := e.call(http.MethodPost, "/v1/checkout/quote", "user", map[string]any{"plan": plan, "period": "month"})
		if st != 200 {
			t.Fatalf("%s: %d %s", plan, st, raw)
		}
		starts, err := time.Parse(time.RFC3339, q["startsAt"].(string))
		if err != nil || !starts.Equal(subscription.LaunchGoldEnds) || q["kind"] != kind {
			t.Fatalf("%s: starts %v kind %v", plan, q["startsAt"], q["kind"])
		}
	}
}

// On the launch gift the price-SMS metals are free (owner, 2026-12-14); on any other plan they are bought.
func TestGiftSmsMetalsFree(t *testing.T) {
	giftRunning(t)
	e := setup(t)
	pick := map[string]any{"metals": []string{"copper", "zinc"}}
	// No gift yet (flag off, free plan): refused.
	if st, _, _ := e.call(http.MethodPost, "/v1/me/sms-settings/gift-metals", "user", pick); st != 409 {
		t.Fatalf("without the gift: %d", st)
	}
	if _, err := e.pool.Exec(t.Context(), `UPDATE app.feature_flags SET enabled = true WHERE key = 'launch.gold'`); err != nil {
		t.Fatal(err)
	}
	e.call(http.MethodGet, "/v1/me/entitlements", "user", nil) // the first look gives the gift
	if _, s, raw := e.call(http.MethodGet, "/v1/me/sms-settings", "user", nil); s["giftFree"] != true {
		t.Fatalf("settings on the gift: %s", raw)
	}
	st, s, raw := e.call(http.MethodPost, "/v1/me/sms-settings/gift-metals", "user", pick)
	if st != 200 || len(s["metals"].([]any)) != 2 {
		t.Fatalf("free metals: %d %s", st, raw)
	}
	if e.count(`SELECT count(*) FROM app.orders`) != 0 {
		t.Fatal("a free choice made an order")
	}
	if st, _, _ := e.call(http.MethodPost, "/v1/me/sms-settings/gift-metals", "user", map[string]any{"metals": []string{"copper"}}); st != 200 {
		t.Fatalf("a metal already chosen is ignored: %d", st)
	}
	if st, _, _ := e.call(http.MethodPost, "/v1/me/sms-settings/gift-metals", "user", map[string]any{"metals": []string{"gold-bar"}}); st != 400 {
		t.Fatalf("unknown metal: %d", st)
	}
}

// After the launch gift, a first registration gets a week of Gold (owner, 2026-12-30), once per mobile.
func TestWelcomeGold(t *testing.T) {
	old := subscription.LaunchGoldEnds
	subscription.LaunchGoldEnds = time.Now().Add(-time.Hour).UTC().Truncate(time.Second)
	t.Cleanup(func() { subscription.LaunchGoldEnds = old })
	e := setup(t)
	tier := func(tok string) any {
		_, b, _ := e.call(http.MethodGet, "/v1/me/entitlements", tok, nil)
		return b["tier"]
	}
	gifts := func() int { return e.count(`SELECT count(*) FROM app.subscriptions WHERE note = 'welcome-gift'`) }

	if tier("user") != "free" {
		t.Fatal("gift given while the flag is off")
	}
	if _, err := e.pool.Exec(t.Context(), `UPDATE app.feature_flags SET enabled = true WHERE key = 'welcome.gold'`); err != nil {
		t.Fatal(err)
	}
	if _, site, _ := e.call(http.MethodGet, "/v1/site", "", nil); site["welcomeGold"] == nil {
		t.Fatal("no banner while on")
	}
	// An account that was here before the launch gift ended is not new.
	if _, err := e.pool.Exec(t.Context(), `INSERT INTO app.users (id, username, created_at) VALUES ('00000000-0000-0000-0000-000000000002', 'old', now() - interval '3 days')
		ON CONFLICT (id) DO UPDATE SET created_at = excluded.created_at`); err != nil {
		t.Fatal(err)
	}
	if tier("silver") != "free" || gifts() != 0 {
		t.Fatal("an old account got the welcome gift")
	}
	if tier("admin") != "free" || tier("") != "free" {
		t.Fatal("staff or anonymous got the gift")
	}
	first, again := tier("user"), tier("user")
	if first != "gold" || again != "gold" || gifts() != 1 {
		t.Fatal("a new account must get the gift once")
	}
	if e.count(`SELECT count(*) FROM app.subscriptions WHERE note = 'welcome-gift' AND ends_at BETWEEN now() + interval '6 days' AND now() + interval '8 days'`) != 1 {
		t.Fatal("the gift is not one week")
	}
	// The SMS metals stay a paid add-on on the welcome week.
	if st, _, _ := e.call(http.MethodPost, "/v1/me/sms-settings/gift-metals", "user", map[string]any{"metals": []string{"copper"}}); st != 409 {
		t.Fatalf("free SMS metals on the welcome week: %d", st)
	}
	// An ended gift does not come back.
	_, _ = e.pool.Exec(t.Context(), `UPDATE app.subscriptions SET starts_at = now() - interval '9 days', ends_at = now() - interval '1 day' WHERE note = 'welcome-gift'`)
	if tier("user") != "free" || gifts() != 1 {
		t.Fatal("an ended gift came back")
	}
}

// giftRunning keeps the gift's end in the future, so these tests still pass after the real one (11 Dey 1405).
func giftRunning(t *testing.T) {
	old := subscription.LaunchGoldEnds
	subscription.LaunchGoldEnds = time.Now().Add(72 * time.Hour).UTC().Truncate(time.Second)
	t.Cleanup(func() { subscription.LaunchGoldEnds = old })
}
