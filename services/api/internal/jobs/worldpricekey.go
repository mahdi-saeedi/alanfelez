package jobs

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// StoredWorldPriceKey reads the brsapi.ir key the owner saved in the admin (internal/api/world_price_key.go).
// It is read on every fetch, so a new key works without a restart.
func StoredWorldPriceKey(pool *pgxpool.Pool) func(context.Context) (string, error) {
	return func(ctx context.Context) (string, error) {
		raw, err := dbq.New(pool).GetSetting(ctx, "brsapi_key")
		if errors.Is(err, pgx.ErrNoRows) {
			return "", nil
		}
		if err != nil {
			return "", fmt.Errorf("get brsapi_key: %w", err)
		}
		var v struct {
			Key string `json:"key"`
		}
		if err := json.Unmarshal(raw, &v); err != nil {
			return "", fmt.Errorf("decode brsapi_key: %w", err)
		}
		return v.Key, nil
	}
}
