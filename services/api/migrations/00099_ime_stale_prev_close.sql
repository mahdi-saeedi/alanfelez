-- +goose Up
-- The «daily change» of a sparse IME price compared it with the previous trade, however old (client's check of staging,
-- 2026-12-01: the top gainers showed +857 %, +607 % and +578 %, changes against a trade of months or years before). A price
-- has a daily change only when its previous published price is at most 10 days older; otherwise there is no previous close
-- and the page shows no change. Only the latest-price rows of the IME series are touched (their updated_at stays, so the price
-- SMS sees nothing). The rule is the one the history migrations use from now on; a price entered later in the admin gets its
-- previous close from the usual rule of the API.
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
