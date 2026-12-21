-- +goose Up
-- Same problem as 00305: the owner's «save again at the current price» upload of 30 Azar stamped the OLD prices at its time (12:59), later than the
-- trade days' noon, so the exchange prices loaded by 00317, 00318 and 00321 were hidden behind them (e.g. the South Aluminium 1000p-99.8 ingot
-- showed 784,147 Toman, the price of 22 Azar, while its last trade, on 30 Azar, was 751,892). For every IME symbol whose last trade point (noon, from
-- 19 Azar on) is older than its latest published point at another price, the last trade price is saved again as a price of now, and the latest prices
-- are rebuilt with the 10-day rule. Marked as changed now, so the IME «prices updated» SMS goes out 15 minutes later (08:00-22:00 Tehran time).
-- Safe to run twice.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_last ON COMMIT DROP AS
SELECT DISTINCT ON (pp.series_id) pp.series_id, pp.price_minor, pp.observed_at
FROM market.price_points pp
JOIN market.price_series s ON s.id = pp.series_id
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE pp.status = 'published' AND pp.observed_at >= '2026-12-19'::date AT TIME ZONE 'Asia/Tehran'
  AND (pp.observed_at AT TIME ZONE 'Asia/Tehran')::time = time '12:00'
ORDER BY pp.series_id, pp.observed_at DESC;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT w.series_id, now(), w.price_minor,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM wk_last w
WHERE (SELECT q.observed_at FROM market.price_points q WHERE q.series_id = w.series_id AND q.status = 'published'
       ORDER BY q.observed_at DESC LIMIT 1) > w.observed_at
  AND (SELECT q.price_minor FROM market.price_points q WHERE q.series_id = w.series_id AND q.status = 'published'
       ORDER BY q.observed_at DESC LIMIT 1) <> w.price_minor
ON CONFLICT (series_id, observed_at) DO NOTHING;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          AND q.observed_at >= p.observed_at - interval '10 days'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
WHERE p.status = 'published' AND p.series_id IN (SELECT series_id FROM wk_last)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
