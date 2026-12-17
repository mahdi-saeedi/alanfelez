package jobs

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"math"
	"net/http"
	"net/url"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// The dollar price on the prices page. Every 10 minutes we read the Toman price of one asset (tether by default)
// from api.arzdigital.com and store it in the `usd_rate` site setting, the same place staff type it by hand
// (owner, 2026-12-17). A bad answer never replaces a good price: we keep the last one and log why.
const (
	minUSDToman   = 10_000    // below this the answer is surely wrong (a different asset or a unit mix-up)
	maxUSDToman   = 5_000_000 // above this too
	maxUSDJump    = 0.25      // more than 25 % in one step, against a price younger than a day, is held back
	usdFreshAfter = 24 * time.Hour
)

// USDRateConfig is the ArzDigital connection (empty APIKey = the job is not scheduled).
type USDRateConfig struct {
	APIKey  string
	BaseURL string
	Slug    string
}

// USDRateArgs refreshes the dollar price.
type USDRateArgs struct{}

// Kind implements river.JobArgs.
func (USDRateArgs) Kind() string { return "usd_rate.refresh" }

// USDRateWorker runs USDRateArgs.
type USDRateWorker struct {
	river.WorkerDefaults[USDRateArgs]
	Pool *pgxpool.Pool
	Cfg  USDRateConfig
	HTTP *http.Client
	Log  *slog.Logger
}

// usdRateValue mirrors the `usd_rate` setting written by the admin (internal/api/dollar_rate.go).
type usdRateValue struct {
	Rial      int64  `json:"rial"`
	UpdatedAt string `json:"updated_at"`
}

// Work implements river.Worker. Errors are logged, not returned: the next run is only 10 minutes away.
func (w *USDRateWorker) Work(ctx context.Context, _ *river.Job[USDRateArgs]) error {
	toman, err := fetchUSDToman(ctx, w.HTTP, w.Cfg)
	if err != nil {
		w.Log.WarnContext(ctx, "dollar price not updated: ArzDigital", "err", err)
		return nil
	}
	q := dbq.New(w.Pool)
	var prev *usdRateValue
	switch raw, err := q.GetSetting(ctx, "usd_rate"); {
	case errors.Is(err, pgx.ErrNoRows):
	case err != nil:
		return fmt.Errorf("usd_rate: read: %w", err)
	default:
		var v usdRateValue
		if json.Unmarshal(raw, &v) == nil && v.Rial > 0 {
			prev = &v
		}
	}
	now := time.Now().UTC()
	rial := int64(math.Round(toman)) * 10
	if err := checkUSDRial(rial, prev, now); err != nil {
		w.Log.WarnContext(ctx, "dollar price not updated: answer rejected", "err", err, "toman", toman)
		return nil
	}
	raw, err := json.Marshal(usdRateValue{Rial: rial, UpdatedAt: now.Format(time.RFC3339)})
	if err != nil {
		return fmt.Errorf("usd_rate: encode: %w", err)
	}
	if err := q.PutSetting(ctx, dbq.PutSettingParams{Key: "usd_rate", Value: raw}); err != nil {
		return fmt.Errorf("usd_rate: save: %w", err)
	}
	return nil
}

// checkUSDRial decides whether a new price may replace the stored one.
func checkUSDRial(rial int64, prev *usdRateValue, now time.Time) error {
	if rial < minUSDToman*10 || rial > maxUSDToman*10 {
		return fmt.Errorf("%d Rial is outside the believable range", rial)
	}
	if prev == nil {
		return nil
	}
	at, err := time.Parse(time.RFC3339, prev.UpdatedAt)
	if err != nil || now.Sub(at) > usdFreshAfter {
		return nil // the old price is stale: take the new one
	}
	if jump := math.Abs(float64(rial-prev.Rial)) / float64(prev.Rial); jump > maxUSDJump {
		return fmt.Errorf("jump of %.0f%% from the last price is held back", jump*100)
	}
	return nil
}

// fetchUSDToman reads GET /v1/prices?slugs=<slug> and returns price_irt (Toman).
func fetchUSDToman(ctx context.Context, hc *http.Client, c USDRateConfig) (float64, error) {
	u := fmt.Sprintf("%s/v1/prices?slugs=%s", c.BaseURL, url.QueryEscape(c.Slug))
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, nil)
	if err != nil {
		return 0, fmt.Errorf("build request: %w", err)
	}
	req.Header.Set("X-API-Key", c.APIKey) // the key goes in the header only, never in the address
	resp, err := hc.Do(req)
	if err != nil {
		return 0, fmt.Errorf("request: %w", err)
	}
	defer func() { _ = resp.Body.Close() }()
	body, err := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
	if err != nil {
		return 0, fmt.Errorf("read: %w", err)
	}
	if resp.StatusCode != http.StatusOK {
		return 0, fmt.Errorf("HTTP %d", resp.StatusCode) // the body could echo request details: not logged
	}
	var out struct {
		Status string `json:"status"`
		Data   map[string]struct {
			PriceIRT *float64 `json:"price_irt"`
		} `json:"data"`
	}
	if err := json.Unmarshal(body, &out); err != nil {
		return 0, fmt.Errorf("decode: %w", err)
	}
	d, ok := out.Data[c.Slug]
	if out.Status != "success" || !ok || d.PriceIRT == nil {
		return 0, errors.New("no price in the answer")
	}
	return *d.PriceIRT, nil
}
