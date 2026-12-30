package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"slices"
	"strconv"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/access"
	"github.com/alanfelez/alanfelez/services/api/internal/auth"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source/brsapi"
)

// priceListTTL and historyTTL are how long a built response stays in the Redis cache (a price write bumps the cache
// generation, so these only bound changes the cache is not told about: product names, hidden rows, bulk SQL loads).
const (
	priceListTTL = 10 * time.Second
	historyTTL   = 30 * time.Second
)

// cached returns the body stored under key (decoded into T), or builds it with build and stores it. The cache is off when
// s.cache is nil. Callers have already checked access: the key must carry everything the body depends on.
func cached[T any](ctx context.Context, s *Server, key string, ttl time.Duration, build func() (T, error)) (T, error) {
	var zero T
	if s.cache == nil {
		return build()
	}
	body, token, ok := s.cache.Lookup(ctx, key)
	if ok {
		var v T
		if json.Unmarshal(body, &v) == nil {
			return v, nil
		}
	}
	v, err := build()
	if err != nil {
		return zero, err
	}
	if b, err := json.Marshal(v); err == nil {
		s.cache.Store(ctx, token, key, b, ttl)
	}
	return v, nil
}

// ListPrices returns the latest price per visible series. Locked series are counted and named, their prices never returned.
func (s *Server) ListPrices(ctx context.Context, req ListPricesRequestObject) (ListPricesResponseObject, error) {
	cur, err := s.tiers.Tier(ctx, auth.FromContext(ctx))
	if err != nil {
		return nil, err
	}
	seeAll := access.Allowed(cur.Tier, access.PricesFull)
	lang := langOf((*string)(req.Params.AcceptLanguage))
	p := req.Params
	str := func(v *string) string {
		if v == nil {
			return ""
		}
		return *v
	}
	baseOnly := p.Base != nil && *p.Base
	// The body depends on the language, the filters and whether the caller sees the paid rows: nothing else (no user data).
	key := fmt.Sprintf("prices|%s|%t|%s|%s|%s|%t", lang, seeAll, str(p.Metal), str(p.Category), str(p.Market), baseOnly)
	out, err := cached(ctx, s, key, priceListTTL, func() (PriceList, error) { return s.buildPriceList(ctx, lang, p, seeAll, baseOnly) })
	if err != nil {
		return nil, err
	}
	// Paid content delivered counts for the refund rule (SCOPE §6): also when the body came from the cache.
	if seeAll && !access.Allowed(access.Free, access.PricesFull) {
		for _, r := range out.Items {
			if !r.Series.IsBase {
				s.billing.RecordUsage(ctx, cur.SubscriptionID, access.PricesFull)
				break
			}
		}
	}
	return ListPrices200JSONResponse{Body: out, Headers: ListPrices200ResponseHeaders{CacheControl: cacheControl(ctx, 5)}}, nil
}

// GetPriceSummary counts the products of each metal for the /prices overview, which shows no price.
func (s *Server) GetPriceSummary(ctx context.Context, _ GetPriceSummaryRequestObject) (GetPriceSummaryResponseObject, error) {
	cur, err := s.tiers.Tier(ctx, auth.FromContext(ctx))
	if err != nil {
		return nil, err
	}
	seeAll := access.Allowed(cur.Tier, access.PricesFull)
	out, err := cached(ctx, s, fmt.Sprintf("prices-summary|%t", seeAll), priceListTTL, func() (PriceSummary, error) { return s.buildPriceSummary(ctx, seeAll) })
	if err != nil {
		return nil, err
	}
	// The overview counts as use of a paid plan, as it did when it loaded the full list (SCOPE §6, refund rule).
	if seeAll && !access.Allowed(access.Free, access.PricesFull) && len(out.Metals) > 0 {
		s.billing.RecordUsage(ctx, cur.SubscriptionID, access.PricesFull)
	}
	return GetPriceSummary200JSONResponse{Body: out, Headers: GetPriceSummary200ResponseHeaders{CacheControl: cacheControl(ctx, 5)}}, nil
}

func (s *Server) buildPriceSummary(ctx context.Context, seeAll bool) (PriceSummary, error) {
	out := PriceSummary{Metals: []MetalSummary{}}
	rows, err := s.q.ListLatestPrices(ctx, false)
	if err != nil {
		return out, fmt.Errorf("list latest prices: %w", err)
	}
	metals := map[string]int{} // slug -> position in out.Metals
	for _, r := range rows {
		if !r.PriceMinor.Valid {
			continue
		}
		i, ok := metals[r.MetalSlug]
		if !ok {
			i = len(out.Metals)
			metals[r.MetalSlug] = i
			out.Metals = append(out.Metals, MetalSummary{Slug: r.MetalSlug, Categories: []CategoryCount{}})
		}
		m := &out.Metals[i]
		m.Count++
		c := slices.IndexFunc(m.Categories, func(c CategoryCount) bool { return c.Slug == r.CategorySlug })
		if c < 0 {
			c = len(m.Categories)
			m.Categories = append(m.Categories, CategoryCount{Slug: r.CategorySlug})
		}
		m.Categories[c].Count++
		// The time of a price the caller's plan hides is not told either.
		if at := timep(r.ObservedAt); (seeAll || r.IsBase) && at != nil && (m.Newest == nil || at.After(*m.Newest)) {
			m.Newest = at
		}
	}
	return out, nil
}

// moversCount is how many gainers and how many losers the site lists.
const moversCount = 3

// ListPriceMovers ranks every priced series, paid ones included, and returns names and percentages only (owner,
// 2026-12-29: everyone sees which products moved most; their prices stay behind the plan). Nothing depends on the caller.
func (s *Server) ListPriceMovers(ctx context.Context, req ListPriceMoversRequestObject) (ListPriceMoversResponseObject, error) {
	lang := langOf((*string)(req.Params.AcceptLanguage))
	metal := ""
	if req.Params.Metal != nil {
		metal = *req.Params.Metal
	}
	key := fmt.Sprintf("movers|%s|%s", lang, metal)
	out, err := cached(ctx, s, key, priceListTTL, func() (PriceMovers, error) { return s.buildMovers(ctx, lang, metal) })
	if err != nil {
		return nil, err
	}
	return ListPriceMovers200JSONResponse{Body: out, Headers: ListPriceMovers200ResponseHeaders{CacheControl: cacheControl(ctx, 5)}}, nil
}

func (s *Server) buildMovers(ctx context.Context, lang, metal string) (PriceMovers, error) {
	out := PriceMovers{Gainers: []PriceMover{}, Losers: []PriceMover{}}
	rows, err := s.q.ListLatestPrices(ctx, false)
	if err != nil {
		return out, fmt.Errorf("list latest prices: %w", err)
	}
	var refs []SeriesRef
	var movers []prices.Mover
	for _, r := range rows {
		if !r.PriceMinor.Valid || (metal != "" && metal != r.MetalSlug) {
			continue
		}
		row := priceRow(lang, r)
		if row.Change == nil || row.ObservedAt == nil {
			continue
		}
		m := prices.Mover{Index: len(refs), Market: r.MarketSlug, ObservedAt: *row.ObservedAt, BP: row.Change.Bp}
		if row.PreviousAt != nil {
			m.PreviousAt = *row.PreviousAt
		}
		refs = append(refs, row.Series)
		movers = append(movers, m)
	}
	gainers, losers := prices.PickMovers(movers, moversCount)
	for _, m := range gainers {
		out.Gainers = append(out.Gainers, PriceMover{Series: refs[m.Index], Bp: m.BP})
	}
	for _, m := range losers {
		out.Losers = append(out.Losers, PriceMover{Series: refs[m.Index], Bp: m.BP})
	}
	return out, nil
}

// buildPriceList reads the latest prices and shapes the response for a caller who sees all rows (seeAll) or only the base ones.
func (s *Server) buildPriceList(ctx context.Context, lang string, p ListPricesParams, seeAll, baseOnly bool) (PriceList, error) {
	rows, err := s.q.ListLatestPrices(ctx, false)
	if err != nil {
		return PriceList{}, fmt.Errorf("list latest prices: %w", err)
	}
	offers := map[string][]dbq.ListPriceOffersRow{}
	if seeAll {
		if offers, err = s.seriesOffers(ctx); err != nil {
			return PriceList{}, err
		}
	}
	out := PriceList{Items: make([]PriceRow, 0, len(rows)), LockedSeries: []SeriesRef{}}
	for _, r := range rows {
		// A row without any price yet stays off the site (and out of the calculator and charts) until staff enter its
		// first price: new products from the admin appear by themselves, with no empty "—" rows before that.
		if !r.PriceMinor.Valid {
			continue
		}
		if (p.Metal != nil && *p.Metal != r.MetalSlug) || (p.Category != nil && *p.Category != r.CategorySlug) ||
			(p.Market != nil && *p.Market != r.MarketSlug) || (baseOnly && !r.IsBase) {
			continue
		}
		if !seeAll && !r.IsBase {
			out.LockedCount++
			// Names only, for the 🔒 rows; the price is never in the response.
			out.LockedSeries = append(out.LockedSeries, priceRow(lang, r).Series)
			continue
		}
		row := priceRow(lang, r)
		// The sellers' names and phone numbers go out only with a price the plan includes, never with a free one.
		if seeAll && r.MarketSlug == offerMarket {
			row.Offers = currentOffers(offers[r.Slug], r.PriceMinor)
		}
		out.Items = append(out.Items, row)
	}
	if out.LockedCount > 0 {
		averages, err := s.lockedAverages(ctx, out.LockedSeries)
		if err != nil {
			return PriceList{}, err
		}
		out.LockedAverages = &averages
		plan, _ := access.RequiredTier(access.PricesFull)
		out.LockedFeature = &FeatureLock{Feature: string(access.PricesFull), RequiredPlan: Tier(plan)}
	}
	return out, nil
}

// lockedAverages gives the monthly average of the hidden series (access.AverageDays): the only number about them that
// goes out. Worked out once every ten minutes for all of them.
func (s *Server) lockedAverages(ctx context.Context, locked []SeriesRef) ([]PriceAverage, error) {
	all, err := cached(ctx, s, "price-averages", 10*time.Minute, func() (map[string]string, error) {
		rows, err := s.q.ListPriceAverages(ctx, dbq.ListPriceAveragesParams{
			Since:   pgtype.Timestamptz{Time: time.Now().AddDate(0, 0, -access.AverageDays), Valid: true},
			MinDays: access.AverageMinDays,
		})
		if err != nil {
			return nil, fmt.Errorf("list price averages: %w", err)
		}
		m := make(map[string]string, len(rows))
		for _, r := range rows {
			m[r.Slug] = strconv.FormatInt(r.AverageMinor, 10)
		}
		return m, nil
	})
	if err != nil {
		return nil, err
	}
	out := []PriceAverage{}
	for _, sr := range locked {
		if amount, ok := all[sr.Slug]; ok {
			out = append(out, PriceAverage{Series: sr.Slug, Amount: amount})
		}
	}
	return out, nil
}

// ListSeriesPoints returns downsampled history, limited by the caller's tier.
func (s *Server) ListSeriesPoints(ctx context.Context, req ListSeriesPointsRequestObject) (ListSeriesPointsResponseObject, error) {
	sr, err := s.q.GetSeriesBySlug(ctx, req.Slug)
	if errors.Is(err, pgx.ErrNoRows) || (err == nil && !sr.Active) {
		return ListSeriesPoints404ApplicationProblemPlusJSONResponse(notFound(ctx, "series")), nil
	}
	if err != nil {
		return nil, fmt.Errorf("get series: %w", err)
	}
	cur, err := s.tiers.Tier(ctx, auth.FromContext(ctx))
	if err != nil {
		return nil, err
	}
	if !sr.IsBase && !access.Allowed(cur.Tier, access.PricesFull) {
		return ListSeriesPoints403ApplicationProblemPlusJSONResponse{ProblemApplicationProblemPlusJSONResponse(lockedProblem(ctx, access.PricesFull))}, nil
	}
	// The history of market prices is paid (client, 2026-10-28, owner OK): with it a free user could rebuild the
	// day-by-day domestic prices. The history of world prices and of the exchange is open to everyone (client, 2026-12-01).
	if !access.OpenHistory(sr.MarketSlug, sr.MarketScope) && !access.Allowed(cur.Tier, access.ChartFull) {
		return ListSeriesPoints403ApplicationProblemPlusJSONResponse{ProblemApplicationProblemPlusJSONResponse(lockedProblem(ctx, access.ChartFull))}, nil
	}
	rng := Range1M
	if req.Params.Range != nil {
		rng = *req.Params.Range
	}
	r := prices.Range(rng)
	if _, err := r.Days(); err != nil {
		return ListSeriesPointsdefaultApplicationProblemPlusJSONResponse{Body: badRequest(ctx, "unknown range"), StatusCode: 400}, nil
	}
	if !r.AllowedBy(access.Limit(cur.Tier, access.ChartHistoryDays)) {
		return ListSeriesPoints403ApplicationProblemPlusJSONResponse{ProblemApplicationProblemPlusJSONResponse(lockedProblem(ctx, access.ChartFull))}, nil
	}

	if !sr.IsBase {
		s.billing.RecordUsage(ctx, cur.SubscriptionID, access.PricesFull)
	}
	if !r.AllowedBy(access.Limit(access.Free, access.ChartHistoryDays)) {
		s.billing.RecordUsage(ctx, cur.SubscriptionID, access.ChartFull)
	}

	lang := langOf((*string)(req.Params.AcceptLanguage))
	// The access checks above have passed, so the body is the same for every caller who got here.
	key := fmt.Sprintf("points|%s|%s|%s", sr.Slug, rng, lang)
	hist, err := cached(ctx, s, key, historyTTL, func() (SeriesHistory, error) { return s.buildHistory(ctx, sr, rng, r, lang) })
	if err != nil {
		return nil, err
	}
	return ListSeriesPoints200JSONResponse(hist), nil
}

// buildHistory reads the downsampled points of a series for a range.
func (s *Server) buildHistory(ctx context.Context, sr dbq.GetSeriesBySlugRow, rng ChartRange, r prices.Range, lang string) (SeriesHistory, error) {
	now := s.now().UTC()
	hist := SeriesHistory{Series: seriesRef(lang, seriesInfoOf(sr)), Range: rng, From: now, To: now, Points: []SeriesPoint{}}
	first, err := s.q.FirstPointAt(ctx, sr.ID)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return hist, fmt.Errorf("first point: %w", err)
	}
	if !first.Valid {
		return hist, nil
	}
	since, bucket, err := prices.Window(r, now, first.Time)
	if err != nil {
		return hist, err
	}
	if since.Before(first.Time) {
		since = first.Time
	}
	pts, err := s.q.SeriesPoints(ctx, dbq.SeriesPointsParams{
		SeriesID: sr.ID, Since: pgtype.Timestamptz{Time: since, Valid: true}, Until: pgtype.Timestamptz{Time: now, Valid: true},
		BucketSeconds: int32(bucket), //nolint:gosec // bucket sizes are small constants (prices.bucketSteps)
	})
	if err != nil {
		return hist, fmt.Errorf("series points: %w", err)
	}
	hist.From, hist.IntervalSeconds = since.UTC(), bucket
	for _, p := range pts {
		hist.Points = append(hist.Points, SeriesPoint{T: p.T.Time.UTC(), Amount: i64s(p.PriceMinor)})
	}
	return hist, nil
}

// GetEntitlements returns the evaluated feature map; the UIs render 🔒 from it and never keep their own matrix.
func (s *Server) GetEntitlements(ctx context.Context, _ GetEntitlementsRequestObject) (GetEntitlementsResponseObject, error) {
	p := auth.FromContext(ctx)
	cur, err := s.tiers.Tier(ctx, p)
	if err != nil {
		return nil, err
	}
	features := map[string]bool{}
	for f, ok := range access.Entitlements(cur.Tier) {
		features[string(f)] = ok
	}
	body := Entitlements{
		Authenticated: p != nil,
		Tier:          Tier(cur.Tier),
		TierEndsAt:    cur.EndsAt,
		Features:      features,
		Limits:        map[string]int{string(access.ChartHistoryDays): access.Limit(cur.Tier, access.ChartHistoryDays)},
	}
	return GetEntitlements200JSONResponse{Body: body, Headers: GetEntitlements200ResponseHeaders{CacheControl: strp("private, no-store")}}, nil
}

// Snapshot is the SSE bootstrap: the latest price of every active series (internal/prices/live).
func (s *Server) Snapshot(ctx context.Context) ([]prices.Event, error) {
	rows, err := s.q.ListLatestPrices(ctx, false)
	if err != nil {
		return nil, fmt.Errorf("snapshot: %w", err)
	}
	out := make([]prices.Event, 0, len(rows))
	for _, r := range rows {
		if !r.PriceMinor.Valid {
			continue
		}
		ev := prices.Event{
			PointID: r.PointID.Int64, SeriesID: r.ID, Series: r.Slug, IsBase: r.IsBase, Currency: r.Currency, Unit: r.Unit,
			Price: r.PriceMinor.Int64, ObservedAt: r.ObservedAt.Time.UTC(),
		}
		ev.PrevClose = listedPrevClose(r)
		out = append(out, ev)
	}
	return out, nil
}

// SeesAllSeries reports whether the caller may see every series (for the SSE stream).
func (s *Server) SeesAllSeries(ctx context.Context) (bool, error) {
	cur, err := s.tiers.Tier(ctx, auth.FromContext(ctx))
	if err != nil {
		return false, err
	}
	return access.Allowed(cur.Tier, access.PricesFull), nil
}

// seriesInfo is the descriptive part shared by the series queries.
type seriesInfo struct {
	Slug, Currency, Unit              string
	IsBase                            bool
	ProductSlug, ProductFa            string
	ProductEn                         pgtype.Text
	MetalSlug, MetalFa                string
	MetalEn                           pgtype.Text
	CategorySlug, CategoryFa          string
	CategoryEn                        pgtype.Text
	MarketSlug, MarketFa, MarketScope string
	MarketEn                          pgtype.Text
}

func seriesInfoOf(r dbq.GetSeriesBySlugRow) seriesInfo {
	return seriesInfo{
		Slug: r.Slug, Currency: r.Currency, Unit: r.Unit, IsBase: r.IsBase,
		ProductSlug: r.ProductSlug, ProductFa: r.ProductFa, ProductEn: r.ProductEn,
		MetalSlug: r.MetalSlug, MetalFa: r.MetalFa, MetalEn: r.MetalEn,
		CategorySlug: r.CategorySlug, CategoryFa: r.CategoryFa, CategoryEn: r.CategoryEn,
		MarketSlug: r.MarketSlug, MarketFa: r.MarketFa, MarketScope: r.MarketScope, MarketEn: r.MarketEn,
	}
}

func seriesRef(lang string, i seriesInfo) SeriesRef {
	return SeriesRef{
		Slug:     i.Slug,
		Product:  Localized{Slug: i.ProductSlug, Name: localized(lang, i.ProductFa, i.ProductEn)},
		Metal:    Localized{Slug: i.MetalSlug, Name: localized(lang, i.MetalFa, i.MetalEn)},
		Category: Localized{Slug: i.CategorySlug, Name: localized(lang, i.CategoryFa, i.CategoryEn)},
		Market:   Market{Slug: i.MarketSlug, Name: localized(lang, i.MarketFa, i.MarketEn), Scope: MarketScope(i.MarketScope)},
		Currency: Currency(i.Currency),
		Unit:     Unit(i.Unit),
		IsBase:   i.IsBase,
	}
}

// listedPrevClose is the price a listed row's change is measured from: the last different price for an unchanged world or
// exchange price (the query's step_prev_close_minor, owner 2026-12-13: no «0 %» after staff save a price again), else the previous close.
func listedPrevClose(r dbq.ListLatestPricesRow) *int64 {
	if r.StepPrevCloseMinor > 0 {
		v := r.StepPrevCloseMinor
		return &v
	}
	if r.PrevCloseMinor.Valid {
		v := r.PrevCloseMinor.Int64
		return &v
	}
	return nil
}

func priceRow(lang string, r dbq.ListLatestPricesRow) PriceRow {
	row := PriceRow{Series: seriesRef(lang, seriesInfo{
		Slug: r.Slug, Currency: r.Currency, Unit: r.Unit, IsBase: r.IsBase,
		ProductSlug: r.ProductSlug, ProductFa: r.ProductFa, ProductEn: r.ProductEn,
		MetalSlug: r.MetalSlug, MetalFa: r.MetalFa, MetalEn: r.MetalEn,
		CategorySlug: r.CategorySlug, CategoryFa: r.CategoryFa, CategoryEn: r.CategoryEn,
		MarketSlug: r.MarketSlug, MarketFa: r.MarketFa, MarketScope: r.MarketScope, MarketEn: r.MarketEn,
	})}
	if r.GroupID.Valid {
		row.Series.Group = &ProductGroupRef{Id: int(r.GroupID.Int16), Name: localized(lang, r.GroupFa.String, r.GroupEn), Sort: int(r.GroupSort.Int32)}
	}
	if !r.PriceMinor.Valid {
		return row
	}
	row.Price = &Price{Amount: i64s(r.PriceMinor.Int64), Currency: Currency(r.Currency), Unit: Unit(r.Unit)}
	row.ObservedAt = timep(r.ObservedAt)
	if ch, ok := prices.ChangeFrom(listedPrevClose(r), r.PriceMinor.Int64); ok {
		row.Change = &PriceChange{Amount: i64s(ch.Amount), Bp: int(ch.Bp)}
		if r.PreviousAt.Valid {
			row.PreviousAt = timep(r.PreviousAt)
		}
	}
	// The source shown is the market, one of the three the client names («بورس کالای ایران», «بازار», «قیمت جهانی»;
	// 2026-10-28), never the feed or "manual entry" behind it (SECURITY §6).
	src := localized(lang, r.MarketFa, r.MarketEn)
	// The automatic world prices also name their exchange (owner, 2026-12-24); the feed behind them stays unnamed.
	if r.SourceProvider.String == brsapi.Provider {
		src += " (LME)"
	}
	row.Source = &src
	return row
}

// Range1M is the default chart range.
const Range1M = N1M
