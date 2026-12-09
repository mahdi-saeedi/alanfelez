-- +goose Up
-- The IME load of the week of 17 Azar (00282) rebuilt the previous close without the 10-day rule of 00099, so a symbol that traded
-- again after months showed a change against the old trade (owner, 2026-12-10: +199 % on the AS9U3 ingot, +144 % on beam 18 Alborz).
-- Same rule as 00099, now for every IME row again: a price has a daily change only when its previous published price is at most
-- 10 days older, otherwise no previous close (the page shows no change). The price SMS sees nothing (updated_at stays).
UPDATE market.price_latest l SET prev_close_minor = NULL, updated_at = l.updated_at
FROM market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE s.id = l.series_id AND l.prev_close_minor IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM market.price_points q
    WHERE q.series_id = l.series_id AND q.status = 'published'
      AND q.observed_at < l.observed_at - interval '12 hours'
      AND q.observed_at >= l.observed_at - interval '10 days');

-- +goose Down
-- Nothing: the previous close can be rebuilt from the price points.
SELECT 1;
