-- +goose Up
-- The red cable copper's last prices as the client gave them (client, 2026-12-01; 1405-09-07 to 09-10 = 2026-11-28 to
-- 2026-12-01): 2,800,000, 2,900,000, 2,980,000 and 3,030,000 Toman per kg. The client's prices replace what the series had on
-- those days (it came from a channel file, e.g. 3,050,000 on the last day). «مس کابلی سیاه» follows the client's rule for the same
-- days (red - 0.67 %, rounded to 1,000 Toman; its last real post is of 2026-11-19). The latest prices are rebuilt and kept out of
-- the price SMS like the other history imports (00088): updated_at three days ago, cursors moved up.
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
  ('copper-red-free', '2026-11-28', 28000000),
  ('copper-red-free', '2026-11-29', 29000000),
  ('copper-red-free', '2026-11-30', 29800000),
  ('copper-red-free', '2026-12-01', 30300000),
  ('copper-cable-black-free', '2026-11-28', 27810000),
  ('copper-cable-black-free', '2026-11-29', 28810000),
  ('copper-cable-black-free', '2026-11-30', 29600000),
  ('copper-cable-black-free', '2026-12-01', 30100000)
) AS w (series, d, price)
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', reviewed_at = NULL, is_manual = true;

DELETE FROM market.price_latest l USING market.price_series s
WHERE s.id = l.series_id AND s.slug IN ('copper-red-free', 'copper-cable-black-free');
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ('copper-red-free', 'copper-cable-black-free') AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN ('copper-red-free', 'copper-cable-black-free') AND l.updated_at > now() - interval '1 hour';
UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
