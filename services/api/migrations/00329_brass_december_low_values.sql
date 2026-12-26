-- +goose Up
-- The world brass values entered between 3 and 23 December 2026 (about 8,000 to 10,500 USD per ton) were far below the
-- market level of the owner's corrected history (11,830 on 2 December, see 00328) and drew a false drop on the chart.
-- The owner asked to take them off (2026-12-26). They stop being published (status «rejected»: the rows stay). Only the
-- series `brass-yellow-global` and only those days.
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
WHERE s.id = p.series_id AND s.slug = 'brass-yellow-global' AND p.status = 'published'
  AND (p.observed_at AT TIME ZONE 'Asia/Tehran')::date BETWEEN DATE '2026-12-03' AND DATE '2026-12-23';

-- The latest price and the one its change is measured from may have been among them.
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug = 'brass-yellow-global' AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

-- +goose Down
-- Nothing: the rows are still there as rejected.
SELECT 1;
