package billing

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// MerchantSetting is the site setting with the payment gateway's merchant code, typed by an admin. It is write-only for
// the API: never returned, logged or put in the audit log.
const MerchantSetting = "zibal_merchant"

// Merchant is the value of MerchantSetting.
type Merchant struct {
	Code      string `json:"code"`
	UpdatedAt string `json:"updated_at"`
}

// GetMerchant reads the saved code; the zero value when none was ever saved.
func GetMerchant(ctx context.Context, q dbq.Querier) (Merchant, error) {
	var v Merchant
	raw, err := q.GetSetting(ctx, MerchantSetting)
	if errors.Is(err, pgx.ErrNoRows) {
		return v, nil
	}
	if err != nil {
		return v, fmt.Errorf("get %s: %w", MerchantSetting, err)
	}
	if err := json.Unmarshal(raw, &v); err != nil {
		return v, fmt.Errorf("decode %s: %w", MerchantSetting, err)
	}
	return v, nil
}

// StoredMerchant gives the gateway the code as saved right now, so a change needs no restart.
func StoredMerchant(pool *pgxpool.Pool) func(context.Context) (string, error) {
	return func(ctx context.Context) (string, error) {
		v, err := GetMerchant(ctx, dbq.New(pool))
		return v.Code, err
	}
}
