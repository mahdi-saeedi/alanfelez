// Package brsapi reads world metal prices (USD per ton, LME) from brsapi.ir (owner, 2026-12-24).
//
// The API key is not a server secret: the owner types it in the admin panel and it is kept in the
// `brsapi_key` site setting. It has to travel in the request address, so no error from here may carry the address.
package brsapi

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"math"
	"net/http"
	"net/url"
	"sort"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/prices"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source"
)

// Provider is the market.sources.provider value of this adapter.
const Provider = "brsapi"

// BaseURL is the commodity endpoint.
const BaseURL = "https://Api.BrsApi.ir/Market/Commodity.php"

// KeyFunc returns the stored API key, or "" when none has been saved yet.
type KeyFunc func(ctx context.Context) (string, error)

type config struct {
	Series map[string]string `json:"series"` // our series slug -> their symbol, e.g. "copper-lme": "Cu"
}

type fetcher struct {
	cfg  config
	url  string
	key  KeyFunc
	http *http.Client
}

// Factory returns the source.Factory of this adapter.
func Factory(baseURL string, key KeyFunc) source.Factory {
	hc := &http.Client{Timeout: 20 * time.Second}
	return func(raw json.RawMessage, _ source.Deps) (source.Fetcher, error) {
		var c config
		if err := json.Unmarshal(raw, &c); err != nil {
			return nil, fmt.Errorf("brsapi config: %w", err)
		}
		if len(c.Series) == 0 {
			return nil, errors.New("brsapi config: no series")
		}
		return &fetcher{cfg: c, url: baseURL, key: key, http: hc}, nil
	}
}

type item struct {
	Symbol   string  `json:"symbol"`
	Price    float64 `json:"price"`
	TimeUnix int64   `json:"time_unix"`
}

// Fetch implements source.Fetcher. Without a key it returns nothing.
func (f *fetcher) Fetch(ctx context.Context, _ time.Time) ([]prices.Quote, error) {
	key, err := f.key(ctx)
	if err != nil {
		return nil, fmt.Errorf("brsapi: read key: %w", err)
	}
	if key == "" {
		return nil, nil
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, f.url+"?key="+url.QueryEscape(key), nil)
	if err != nil {
		return nil, errors.New("brsapi: build request")
	}
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", "Mozilla/5.0 (compatible; alanfelez)")
	resp, err := f.http.Do(req)
	if err != nil {
		return nil, errors.New("brsapi: the service could not be reached") // err would show the address with the key
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("brsapi: HTTP %d", resp.StatusCode) // the body can repeat the key
	}
	var out struct {
		MetalBase []item `json:"metal_base"`
	}
	if err := json.NewDecoder(io.LimitReader(resp.Body, 1<<20)).Decode(&out); err != nil {
		return nil, errors.New("brsapi: the answer is not the expected JSON")
	}
	return f.quotes(out.MetalBase)
}

func (f *fetcher) quotes(items []item) ([]prices.Quote, error) {
	bySymbol := make(map[string]item, len(items))
	for _, it := range items {
		bySymbol[it.Symbol] = it
	}
	var out []prices.Quote
	for series, symbol := range f.cfg.Series {
		it, ok := bySymbol[symbol]
		if !ok || it.Price <= 0 || it.TimeUnix <= 0 {
			continue
		}
		// The series are in US cents per ton.
		out = append(out, prices.Quote{Series: series, ObservedAt: time.Unix(it.TimeUnix, 0).UTC(), Price: int64(math.Round(it.Price * 100))})
	}
	if len(out) == 0 {
		return nil, errors.New("brsapi: no known metal in the answer")
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Series < out[j].Series })
	return out, nil
}
