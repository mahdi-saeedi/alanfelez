package prices

import (
	"slices"
	"time"
)

// moverMaxGapDays: when the earlier price is older than this, the change is not news of the day (owner, 2026-12-26).
const moverMaxGapDays = 7

// Mover is one series that may appear in «بیشترین رشد» or «بیشترین کاهش». Index points back into the caller's list.
type Mover struct {
	Index      int
	Market     string
	ObservedAt time.Time
	PreviousAt time.Time // zero when unknown
	BP         int       // change in basis points
}

// Iran has no daylight saving, so every calendar day there is 24 hours.
var tehran = time.FixedZone("Asia/Tehran", 3*3600+30*60)

func tehranDay(t time.Time) int64 {
	_, offset := t.In(tehran).Zone()
	return (t.Unix() + int64(offset)) / 86400
}

// PickMovers returns the biggest gainers and losers of the day, at most count of each. «Of the day» (owner, 2026-12-06):
// per market, only the rows priced on that market's latest day with prices, so that the world prices, which come every day,
// don't push out the domestic ones entered by hand. A change against a price more than 7 days older is left out.
func PickMovers(rows []Mover, count int) (gainers, losers []Mover) {
	latest := map[string]int64{}
	for _, r := range rows {
		latest[r.Market] = max(latest[r.Market], tehranDay(r.ObservedAt))
	}
	day := make([]Mover, 0, len(rows))
	for _, r := range rows {
		recent := r.PreviousAt.IsZero() || tehranDay(r.ObservedAt)-tehranDay(r.PreviousAt) <= moverMaxGapDays
		if tehranDay(r.ObservedAt) == latest[r.Market] && recent && r.BP != 0 {
			day = append(day, r)
		}
	}
	slices.SortStableFunc(day, func(a, b Mover) int { return b.BP - a.BP })
	for i := 0; i < len(day) && len(gainers) < count && day[i].BP > 0; i++ {
		gainers = append(gainers, day[i])
	}
	for i := len(day) - 1; i >= 0 && len(losers) < count && day[i].BP < 0; i-- {
		losers = append(losers, day[i])
	}
	return gainers, losers
}
