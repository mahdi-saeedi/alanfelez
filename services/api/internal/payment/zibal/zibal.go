// Package zibal is the Zibal payment gateway (owner, 2026-12-28; follow-up F13). API description:
// https://api.zibal.ir/static/helpdocs/ipg.json. Amounts are Rial. The buyer's money goes back to their card when a
// paid transaction is not verified within 20 minutes, so a lost callback never leaves them charged.
//
// The merchant code is read on every call from where the admin saved it, and it never appears in an error or in the
// stored payment data. Zibal's test merchant «zibal» makes test payments without money.
package zibal

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/payment"
)

// Name selects this gateway (PAYMENTS_GATEWAY) and is stored with each payment.
const Name = "zibal"

// BaseURL is Zibal's gateway, for both the API calls and the hosted payment page.
const BaseURL = "https://gateway.zibal.ir"

// Zibal's result codes used here.
const (
	resultOK              = 100
	resultAlreadyVerified = 201
	resultNotPaid         = 202
	resultUnknownTrack    = 203
	statusVerified        = 1
)

// Gateway implements payment.Gateway.
type Gateway struct {
	merchant func(context.Context) (string, error)
	base     string
	client   *http.Client
}

// New returns the gateway. merchant gives the saved merchant code, "" when none is saved.
func New(base string, merchant func(context.Context) (string, error)) *Gateway {
	return &Gateway{merchant: merchant, base: strings.TrimSuffix(base, "/"), client: &http.Client{Timeout: 15 * time.Second}}
}

var _ payment.Gateway = (*Gateway)(nil)

// Name implements payment.Gateway.
func (g *Gateway) Name() string { return Name }

type answer struct {
	Result     int         `json:"result"`
	TrackID    json.Number `json:"trackId"`
	Status     int         `json:"status"`
	Amount     int64       `json:"amount"`
	RefNumber  any         `json:"refNumber"`
	CardNumber string      `json:"cardNumber"`
}

// call posts to one API method with the merchant code added. Any failure to get an answer is ErrUnavailable.
func (g *Gateway) call(ctx context.Context, path string, body map[string]any) (answer, error) {
	var a answer
	merchant, err := g.merchant(ctx)
	if err != nil {
		return a, fmt.Errorf("zibal: merchant code: %w", err)
	}
	if merchant == "" {
		return a, fmt.Errorf("zibal: no merchant code saved: %w", payment.ErrUnavailable)
	}
	body["merchant"] = merchant
	raw, err := json.Marshal(body)
	if err != nil {
		return a, fmt.Errorf("zibal: encode: %w", err)
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, g.base+path, bytes.NewReader(raw))
	if err != nil {
		return a, fmt.Errorf("zibal: request: %w", err)
	}
	req.Header.Set("Content-Type", "application/json")
	res, err := g.client.Do(req)
	if err != nil {
		return a, fmt.Errorf("zibal %s: %w", path, payment.ErrUnavailable)
	}
	defer func() { _ = res.Body.Close() }()
	dec := json.NewDecoder(res.Body)
	dec.UseNumber()
	if res.StatusCode != http.StatusOK || dec.Decode(&a) != nil {
		return a, fmt.Errorf("zibal %s: HTTP %d: %w", path, res.StatusCode, payment.ErrUnavailable)
	}
	return a, nil
}

// Request implements payment.Gateway.
func (g *Gateway) Request(ctx context.Context, r payment.Request) (payment.Started, error) {
	body := map[string]any{"amount": r.AmountRial, "callbackUrl": r.CallbackURL, "orderId": r.OrderID, "description": r.Description}
	if m, ok := strings.CutPrefix(r.Mobile, "+98"); ok {
		body["mobile"] = "0" + m // Zibal wants 09…; it shows the buyer's saved cards
	}
	a, err := g.call(ctx, "/v1/request", body)
	if err != nil {
		return payment.Started{}, err
	}
	if _, err := strconv.ParseInt(a.TrackID.String(), 10, 64); a.Result != resultOK || err != nil {
		// 115: the server's IP is not the one registered in the Zibal panel; 102–104: the merchant code.
		return payment.Started{}, fmt.Errorf("zibal request: result %d: %w", a.Result, payment.ErrUnavailable)
	}
	return payment.Started{
		Authority:   a.TrackID.String(),
		RedirectURL: g.base + "/start/" + a.TrackID.String(),
		Raw:         map[string]any{"gateway": Name, "trackId": a.TrackID.String()},
	}, nil
}

// Callback implements payment.Gateway: Zibal returns with trackId and success=1 or 0.
func (g *Gateway) Callback(q map[string]string) (string, bool) {
	return q["trackId"], q["success"] == "1"
}

// Verify implements payment.Gateway. A repeated callback gets «already verified»; the inquiry then tells the amount and
// the receipt number.
func (g *Gateway) Verify(ctx context.Context, authority string, amountRial int64) (payment.Verified, error) {
	track, err := strconv.ParseInt(authority, 10, 64)
	if err != nil {
		return payment.Verified{}, payment.ErrDeclined
	}
	a, err := g.call(ctx, "/v1/verify", map[string]any{"trackId": track})
	if err != nil {
		return payment.Verified{}, err
	}
	if a.Result == resultAlreadyVerified {
		if a, err = g.call(ctx, "/v1/inquiry", map[string]any{"trackId": track}); err != nil {
			return payment.Verified{}, err
		}
		if a.Result == resultOK && a.Status != statusVerified {
			return payment.Verified{}, payment.ErrDeclined // reversed or refunded since
		}
	}
	switch a.Result {
	case resultOK:
	case resultNotPaid, resultUnknownTrack:
		return payment.Verified{}, payment.ErrDeclined
	default:
		return payment.Verified{}, fmt.Errorf("zibal verify: result %d: %w", a.Result, payment.ErrUnavailable)
	}
	if a.Amount != amountRial {
		return payment.Verified{}, fmt.Errorf("zibal verify: paid amount differs: %w", payment.ErrDeclined)
	}
	ref := authority
	if a.RefNumber != nil && fmt.Sprint(a.RefNumber) != "" {
		ref = fmt.Sprint(a.RefNumber)
	}
	return payment.Verified{RefID: ref, CardMask: a.CardNumber, Raw: map[string]any{"gateway": Name, "trackId": authority, "refId": ref}}, nil
}
