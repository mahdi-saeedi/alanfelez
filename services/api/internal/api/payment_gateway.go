package api

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"
	"time"
	"unicode"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/billing"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// AdminGetPaymentGateway says which gateway runs and whether a merchant code is saved (staff: admin).
func (s *Server) AdminGetPaymentGateway(ctx context.Context, _ AdminGetPaymentGatewayRequestObject) (AdminGetPaymentGatewayResponseObject, error) {
	if _, pr := requireRoles(ctx, rolesSettingsWrite...); pr != nil {
		return fail[AdminGetPaymentGatewaydefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	out, err := s.paymentGatewayState(ctx)
	if err != nil {
		return nil, err
	}
	return AdminGetPaymentGateway200JSONResponse(out), nil
}

// AdminUpdatePaymentGateway saves or removes the merchant code (staff: admin). Audited without the code.
func (s *Server) AdminUpdatePaymentGateway(ctx context.Context, req AdminUpdatePaymentGatewayRequestObject) (AdminUpdatePaymentGatewayResponseObject, error) {
	p, pr := requireRoles(ctx, rolesSettingsWrite...)
	if pr != nil {
		return fail[AdminUpdatePaymentGatewaydefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	code := strings.TrimSpace(req.Body.Merchant)
	if strings.IndexFunc(code, func(r rune) bool { return unicode.IsSpace(r) || r > unicode.MaxASCII }) >= 0 || len(code) > 100 {
		return fail[AdminUpdatePaymentGatewaydefaultApplicationProblemPlusJSONResponse](badRequest(ctx, "the merchant code must be Latin letters and digits without spaces")), nil
	}
	raw, err := json.Marshal(billing.Merchant{Code: code, UpdatedAt: time.Now().UTC().Format(time.RFC3339)})
	if err != nil {
		return nil, fmt.Errorf("encode merchant: %w", err)
	}
	err = s.tx(ctx, func(q *dbq.Queries) error {
		if err := q.PutSetting(ctx, dbq.PutSettingParams{Key: billing.MerchantSetting, Value: raw}); err != nil {
			return err
		}
		// A new code starts clean: the old refusal was about the old one.
		if err := q.PutSetting(ctx, dbq.PutSettingParams{Key: billing.LastErrorSetting, Value: []byte("{}")}); err != nil {
			return err
		}
		return audit.Write(ctx, q, actorOf(ctx, p), audit.Entry{Action: "payment_merchant.update", Entity: "site_settings", EntityID: billing.MerchantSetting, Data: map[string]any{"removed": code == ""}})
	})
	if err != nil {
		return nil, fmt.Errorf("save merchant: %w", err)
	}
	out, err := s.paymentGatewayState(ctx)
	if err != nil {
		return nil, err
	}
	return AdminUpdatePaymentGateway200JSONResponse(out), nil
}

func (s *Server) paymentGatewayState(ctx context.Context) (PaymentGatewayState, error) {
	v, err := billing.GetMerchant(ctx, s.q)
	if err != nil {
		return PaymentGatewayState{}, err
	}
	out := PaymentGatewayState{Gateway: s.gateway, Configured: v.Code != ""}
	if t, err := time.Parse(time.RFC3339, v.UpdatedAt); err == nil {
		out.UpdatedAt = &t
	}
	last, err := billing.GetLastError(ctx, s.q)
	if err != nil {
		return PaymentGatewayState{}, err
	}
	if t, err := time.Parse(time.RFC3339, last.At); err == nil {
		out.LastErrorCode, out.LastErrorAt = &last.Code, &t
	}
	return out, nil
}
