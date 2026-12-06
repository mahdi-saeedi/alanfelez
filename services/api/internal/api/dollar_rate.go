package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// usdRateSetting is the `usd_rate` site setting: today's dollar price in Rial and when staff typed it.
// One value, no history: each update replaces the last (owner, 2026-12-06).
type usdRateSetting struct {
	Rial      int64  `json:"rial"`
	UpdatedAt string `json:"updated_at"` // RFC 3339, UTC
}

// maxDollarRial is far above any real dollar price; it only catches a typo of extra zeros.
const maxDollarRial = 100_000_000_000

func dollarRateOf(v usdRateSetting) (DollarRate, error) {
	at, err := time.Parse(time.RFC3339, v.UpdatedAt)
	if err != nil {
		return DollarRate{}, fmt.Errorf("usd_rate updated_at: %w", err)
	}
	return DollarRate{Rial: v.Rial, UpdatedAt: at.UTC()}, nil
}

// GetDollarRate returns today's dollar price for the prices page; 404 until staff have set one.
func (s *Server) GetDollarRate(ctx context.Context, _ GetDollarRateRequestObject) (GetDollarRateResponseObject, error) {
	raw, err := s.q.GetSetting(ctx, "usd_rate")
	if errors.Is(err, pgx.ErrNoRows) {
		return fail[GetDollarRatedefaultApplicationProblemPlusJSONResponse](notFound(ctx, "no dollar price set")), nil
	}
	if err != nil {
		return nil, fmt.Errorf("get usd_rate: %w", err)
	}
	var v usdRateSetting
	if err := json.Unmarshal(raw, &v); err != nil || v.Rial <= 0 {
		return fail[GetDollarRatedefaultApplicationProblemPlusJSONResponse](notFound(ctx, "no dollar price set")), nil
	}
	out, err := dollarRateOf(v)
	if err != nil {
		return nil, err
	}
	return GetDollarRate200JSONResponse(out), nil
}

// AdminUpdateDollarRate replaces today's dollar price (staff: editor, admin). Audited; no history is kept.
func (s *Server) AdminUpdateDollarRate(ctx context.Context, req AdminUpdateDollarRateRequestObject) (AdminUpdateDollarRateResponseObject, error) {
	p, pr := requireRoles(ctx, rolesContentWrite...)
	if pr != nil {
		return fail[AdminUpdateDollarRatedefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	if req.Body.Rial < 1 || req.Body.Rial > maxDollarRial {
		return fail[AdminUpdateDollarRatedefaultApplicationProblemPlusJSONResponse](badRequest(ctx, "the dollar price must be a positive number of Rial")), nil
	}
	v := usdRateSetting{Rial: req.Body.Rial, UpdatedAt: time.Now().UTC().Format(time.RFC3339)}
	raw, err := json.Marshal(v)
	if err != nil {
		return nil, fmt.Errorf("encode usd_rate: %w", err)
	}
	err = s.tx(ctx, func(q *dbq.Queries) error {
		if err := q.PutSetting(ctx, dbq.PutSettingParams{Key: "usd_rate", Value: raw}); err != nil {
			return err
		}
		return audit.Write(ctx, q, actorOf(ctx, p), audit.Entry{Action: "dollar_rate.update", Entity: "site_settings", EntityID: "usd_rate", Data: map[string]any{"rial": v.Rial}})
	})
	if err != nil {
		return nil, fmt.Errorf("save usd_rate: %w", err)
	}
	out, err := dollarRateOf(v)
	if err != nil {
		return nil, err
	}
	return AdminUpdateDollarRate200JSONResponse(out), nil
}
