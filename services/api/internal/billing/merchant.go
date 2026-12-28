package billing

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/payment"
)

// MerchantSetting is the site setting with the payment gateway's merchant code, typed by an admin. It is write-only for
// the API: never returned, logged or put in the audit log.
const MerchantSetting = "zibal_merchant"

// Merchant is the value of MerchantSetting.
type Merchant struct {
	Code      string `json:"code"`
	UpdatedAt string `json:"updated_at"`
}

// LastErrorSetting is the gateway's last refusal to start a payment, shown to admins next to the merchant code.
const LastErrorSetting = "payment_last_error"

// LastError is the value of LastErrorSetting. Code 0 means no usable answer (no code saved, or the gateway unreachable).
// An empty At means the latest payment started fine.
type LastError struct {
	Code int    `json:"code"`
	At   string `json:"at"`
}

// GetLastError reads it; the zero value when there is none.
func GetLastError(ctx context.Context, q dbq.Querier) (LastError, error) {
	var v LastError
	raw, err := q.GetSetting(ctx, LastErrorSetting)
	if errors.Is(err, pgx.ErrNoRows) {
		return v, nil
	}
	if err != nil {
		return v, fmt.Errorf("get %s: %w", LastErrorSetting, err)
	}
	if err := json.Unmarshal(raw, &v); err != nil {
		return v, fmt.Errorf("decode %s: %w", LastErrorSetting, err)
	}
	return v, nil
}

// noteGateway records how the latest attempt to start a payment went. It is for diagnosis only, so it never fails the
// purchase.
func (s *Service) noteGateway(ctx context.Context, gwErr error) {
	var v LastError
	if gwErr != nil {
		var refused payment.CodeError
		if errors.As(gwErr, &refused) {
			v.Code = refused.Code
		}
		v.At = time.Now().UTC().Format(time.RFC3339)
		s.log.WarnContext(ctx, "payment did not start", "gateway", s.gw.Name(), "code", v.Code, "error", gwErr)
	}
	raw, err := json.Marshal(v)
	if err == nil {
		err = dbq.New(s.pool).PutSetting(ctx, dbq.PutSettingParams{Key: LastErrorSetting, Value: raw})
	}
	if err != nil {
		s.log.WarnContext(ctx, "payment: record gateway result", "error", err)
	}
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
