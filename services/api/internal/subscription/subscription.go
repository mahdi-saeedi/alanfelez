// Package subscription answers "which tier does this caller have right now?" (SCOPE §6).
// Anonymous callers and users without an active subscription are free. The feature matrix itself
// lives in internal/access; this package only resolves the tier.
package subscription

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/access"
	"github.com/alanfelez/alanfelez/services/api/internal/auth"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// LaunchGoldEnds is when the launch gift ends: the end of 11 Dey 1405 (2 Jan 2027 00:00 in Tehran, UTC+3:30). It was the end of
// 30 Azar, then 1 Dey; the owner extended it to 11 Dey on 2026-12-22 (migrations 00323 and 00324 moved the gifts already given).
var LaunchGoldEnds = time.Date(2027, time.January, 1, 20, 30, 0, 0, time.UTC)

var iranMobile = regexp.MustCompile(`^09\d{9}$`)

// Resolver looks up the caller's current plan.
type Resolver struct{ q dbq.Querier }

// NewResolver returns a resolver backed by q.
func NewResolver(q dbq.Querier) *Resolver { return &Resolver{q: q} }

// Current is the caller's tier and, for paid tiers, when it ends.
type Current struct {
	Tier           access.Tier
	EndsAt         *time.Time
	SubscriptionID pgtype.UUID // the subscription granting Tier (not valid for free)
}

// Tier resolves the caller's tier. p may be nil (anonymous).
func (r *Resolver) Tier(ctx context.Context, p *auth.Principal) (Current, error) {
	if p == nil {
		return Current{Tier: access.Free}, nil
	}
	row, err := r.q.ActiveSubscription(ctx, p.ID)
	if errors.Is(err, pgx.ErrNoRows) && r.launchGift(ctx, p) {
		row, err = r.q.ActiveSubscription(ctx, p.ID)
	}
	if errors.Is(err, pgx.ErrNoRows) {
		return Current{Tier: access.Free}, nil
	}
	if err != nil {
		return Current{}, fmt.Errorf("subscription: active: %w", err)
	}
	t := access.Tier(row.PlanCode)
	if !t.Valid() {
		return Current{Tier: access.Free}, nil
	}
	end := row.EndsAt.Time
	return Current{Tier: t, EndsAt: &end, SubscriptionID: row.ID}, nil
}

// launchGift gives a free account its launch Gold (see migration 00296) and says whether it did. Only accounts that
// signed up with a mobile number get it (staff don't), and only until LaunchGoldEnds. An error just means no gift now.
func (r *Resolver) launchGift(ctx context.Context, p *auth.Principal) bool {
	if !iranMobile.MatchString(p.Username) || !time.Now().Before(LaunchGoldEnds) {
		return false
	}
	n, err := r.q.GrantLaunchGold(ctx, dbq.GrantLaunchGoldParams{
		UserID: p.ID, EndsAt: pgtype.Timestamptz{Time: LaunchGoldEnds, Valid: true},
	})
	return err == nil && n > 0
}
