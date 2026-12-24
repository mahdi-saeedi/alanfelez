package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"
	"unicode"

	"github.com/jackc/pgx/v5"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source/brsapi"
)

// worldPriceKeySetting is the `brsapi_key` site setting (read by the worker, internal/jobs/worldpricekey.go).
// The key is write-only for the API: it is never returned, logged or put in the audit log.
type worldPriceKeySetting struct {
	Key       string `json:"key"`
	UpdatedAt string `json:"updated_at"`
}

// AdminGetWorldPriceKey says whether a key is saved and how the last fetch went (staff: admin).
func (s *Server) AdminGetWorldPriceKey(ctx context.Context, _ AdminGetWorldPriceKeyRequestObject) (AdminGetWorldPriceKeyResponseObject, error) {
	if _, pr := requireRoles(ctx, rolesSettingsWrite...); pr != nil {
		return fail[AdminGetWorldPriceKeydefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	out, err := s.worldPriceKeyState(ctx)
	if err != nil {
		return nil, err
	}
	return AdminGetWorldPriceKey200JSONResponse(out), nil
}

// AdminUpdateWorldPriceKey saves or removes the key (staff: admin). Audited without the key.
func (s *Server) AdminUpdateWorldPriceKey(ctx context.Context, req AdminUpdateWorldPriceKeyRequestObject) (AdminUpdateWorldPriceKeyResponseObject, error) {
	p, pr := requireRoles(ctx, rolesSettingsWrite...)
	if pr != nil {
		return fail[AdminUpdateWorldPriceKeydefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	key := strings.TrimSpace(req.Body.Key)
	if strings.IndexFunc(key, func(r rune) bool { return unicode.IsSpace(r) || r > unicode.MaxASCII }) >= 0 || len(key) > 200 {
		return fail[AdminUpdateWorldPriceKeydefaultApplicationProblemPlusJSONResponse](badRequest(ctx, "the key must be Latin letters and signs without spaces")), nil
	}
	raw, err := json.Marshal(worldPriceKeySetting{Key: key, UpdatedAt: time.Now().UTC().Format(time.RFC3339)})
	if err != nil {
		return nil, fmt.Errorf("encode brsapi_key: %w", err)
	}
	err = s.tx(ctx, func(q *dbq.Queries) error {
		if err := q.PutSetting(ctx, dbq.PutSettingParams{Key: "brsapi_key", Value: raw}); err != nil {
			return err
		}
		return audit.Write(ctx, q, actorOf(ctx, p), audit.Entry{Action: "world_price_key.update", Entity: "site_settings", EntityID: "brsapi_key", Data: map[string]any{"removed": key == ""}})
	})
	if err != nil {
		return nil, fmt.Errorf("save brsapi_key: %w", err)
	}
	out, err := s.worldPriceKeyState(ctx)
	if err != nil {
		return nil, err
	}
	return AdminUpdateWorldPriceKey200JSONResponse(out), nil
}

func (s *Server) worldPriceKeyState(ctx context.Context) (WorldPriceKeyState, error) {
	var out WorldPriceKeyState
	raw, err := s.q.GetSetting(ctx, "brsapi_key")
	switch {
	case errors.Is(err, pgx.ErrNoRows):
	case err != nil:
		return out, fmt.Errorf("get brsapi_key: %w", err)
	default:
		var v worldPriceKeySetting
		if err := json.Unmarshal(raw, &v); err != nil {
			return out, fmt.Errorf("decode brsapi_key: %w", err)
		}
		out.Configured = v.Key != ""
		if at, err := time.Parse(time.RFC3339, v.UpdatedAt); err == nil {
			out.UpdatedAt = &at
		}
	}
	rows, err := s.q.SourceHealth(ctx)
	if err != nil {
		return out, fmt.Errorf("source health: %w", err)
	}
	for _, r := range rows {
		if r.Provider != brsapi.Provider {
			continue
		}
		if r.LastRunAt.Valid {
			ok := r.LastRunStatus == "ok"
			out.LastRunAt, out.LastRunOk = &r.LastRunAt.Time, &ok
		}
		if r.LastError.Valid && r.LastRunStatus != "ok" {
			out.LastError = &r.LastError.String
		}
		if r.LastPointAt.Valid {
			out.LastPointAt = &r.LastPointAt.Time
		}
	}
	return out, nil
}
