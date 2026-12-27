package api

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"slices"
	"strings"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/content"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// The sellers behind a market price (owner, 2026-12-27): names with a phone number and a price, as many as staff enter
// (maxOffers only stops a broken file). The best offer is the series' price; see migrations 00332 and 00335.
const (
	maxOffers   = 100
	offerMarket = "free" // «بازار»: the only market with sellers
	// The seller with the highest price is listed first for scrap and for every aluminium ingot (owner, 2026-12-27);
	// elsewhere the cheapest.
	scrapCategory       = "scrap"
	aluminumIngotPrefix = "aluminum-ingot-" // product slug
)

var offerPhone = regexp.MustCompile(`^\+?[0-9]{8,15}$`)

// offerList is one series' validated sellers, best first, ready to store. An empty list removes the series' sellers.
type offerList struct {
	seriesID int32
	slug     string
	offers   []PriceOffer
	amounts  []int64
}

// offersOf validates the sellers sent with a manual price and orders them. nil, "" means the price came without any.
// The message is for the staff member; an error is something unexpected.
func (s *Server) offersOf(ctx context.Context, in ManualPriceInput) (*offerList, string, error) {
	if in.Offers == nil {
		return nil, "", nil
	}
	if len(*in.Offers) > maxOffers {
		return nil, fmt.Sprintf("at most %d sellers", maxOffers), nil
	}
	sr, err := s.q.GetSeriesBySlug(ctx, in.Series)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, "unknown series", nil
	}
	if err != nil {
		return nil, "", fmt.Errorf("offers: series: %w", err)
	}
	if sr.MarketSlug != offerMarket && len(*in.Offers) > 0 {
		return nil, "sellers are only for market prices", nil
	}
	type offer struct {
		PriceOffer
		minor int64
	}
	list := make([]offer, 0, len(*in.Offers))
	for i, o := range *in.Offers {
		name, ok := content.Clean(o.Name, 1, 60)
		if !ok {
			return nil, fmt.Sprintf("seller %d: a name of 1 to 60 characters is needed", i+1), nil
		}
		if !offerPhone.MatchString(o.Phone) {
			return nil, fmt.Sprintf("seller %d: the phone number must be 8 to 15 digits", i+1), nil
		}
		minor, ok := parseAmount(o.Amount)
		if !ok {
			return nil, fmt.Sprintf("seller %d: the price must be a positive number", i+1), nil
		}
		list = append(list, offer{PriceOffer{Name: name, Phone: o.Phone, Amount: o.Amount}, minor})
	}
	highestFirst := sr.CategorySlug == scrapCategory || strings.HasPrefix(sr.ProductSlug, aluminumIngotPrefix)
	slices.SortStableFunc(list, func(a, b offer) int {
		x, y := a.minor, b.minor
		if highestFirst {
			x, y = y, x
		}
		switch {
		case x < y:
			return -1
		case x > y:
			return 1
		}
		return 0
	})
	out := &offerList{seriesID: sr.ID, slug: sr.Slug}
	for _, o := range list {
		out.offers, out.amounts = append(out.offers, o.PriceOffer), append(out.amounts, o.minor)
	}
	return out, "", nil
}

// saveOffers replaces a series' sellers, with the audit row, in one transaction.
func (s *Server) saveOffers(ctx context.Context, actor audit.Actor, l *offerList) error {
	return s.tx(ctx, func(q *dbq.Queries) error {
		if err := q.DeletePriceOffers(ctx, l.seriesID); err != nil {
			return fmt.Errorf("delete offers: %w", err)
		}
		for i, o := range l.offers {
			if err := q.InsertPriceOffer(ctx, dbq.InsertPriceOfferParams{
				SeriesID: l.seriesID, Position: int16(i + 1), Name: o.Name, Phone: o.Phone, PriceMinor: l.amounts[i], //nolint:gosec // i < maxOffers
				EnteredBy: actor.ID,
			}); err != nil {
				return fmt.Errorf("insert offer: %w", err)
			}
		}
		return audit.Write(ctx, q, actor, audit.Entry{Action: "price.sellers_set", Entity: "price_series", EntityID: l.slug, Data: map[string]any{"sellers": l.offers}})
	})
}

// seriesOffers returns the stored sellers by series slug, best first.
func (s *Server) seriesOffers(ctx context.Context) (map[string][]dbq.ListPriceOffersRow, error) {
	rows, err := s.q.ListPriceOffers(ctx)
	if err != nil {
		return nil, fmt.Errorf("list price offers: %w", err)
	}
	out := map[string][]dbq.ListPriceOffersRow{}
	for _, r := range rows {
		out[r.SeriesSlug] = append(out[r.SeriesSlug], r)
	}
	return out, nil
}

// currentOffers is a series' seller list if it still belongs to its latest price, else nil: a price entered without
// sellers, voided or held for review leaves the old list out of date.
func currentOffers(rows []dbq.ListPriceOffersRow, latest pgtype.Int8) *[]PriceOffer {
	if len(rows) == 0 || !latest.Valid || rows[0].PriceMinor != latest.Int64 {
		return nil
	}
	out := make([]PriceOffer, len(rows))
	for i, r := range rows {
		out[i] = PriceOffer{Name: r.Name, Phone: r.Phone, Amount: i64s(r.PriceMinor)}
	}
	return &out
}
