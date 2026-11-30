-- +goose Up
-- Copper scrap from the sixth file's posts («بورس فلزات پایتخت», client, 2026-11-30): its «مس ذوبی» for the melted copper and its «مس کابلی»
-- (2025-12-04 to 2026-06-14) and «مس ضخیم» (2026-06-28 to 2026-11-30) for the red cable copper (their level matches the red copper
-- of the other files: «مس ضخیم» 1.00, «مس کابلی» about 1.15 of the melted copper, as the red cable is priced). The posts quote
-- thousand Toman per kg; the prices are in Rial per kg. Source «بازار», 12:00 Tehran; a day that already has a published price in the
-- series is skipped. Also five Parseh prices of the melted copper (2026-03-10, 12, 14, 15 and 28: 800,000 and 810,000 between 1,260,000
-- and 1,235,000, a dip of 37 % and back that no other source shows) stop being published (rejected: the rows stay, like any voided
-- price). Owner approval needed before the main site. 61 prices for 2 series.
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
WHERE s.id = p.series_id AND s.slug = 'copper-melted-free' AND p.status = 'published' AND p.entered_by IS NULL
  AND p.price_minor IN (8000000, 8100000)
  AND (p.observed_at AT TIME ZONE 'Asia/Tehran')::date IN (DATE '2026-03-10', DATE '2026-03-12', DATE '2026-03-14', DATE '2026-03-15', DATE '2026-03-28');

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
  ('copper-melted-free', '2025-12-24', 12900000),
  ('copper-melted-free', '2026-02-01', 14300000),
  ('copper-melted-free', '2026-02-03', 14000000),
  ('copper-melted-free', '2026-02-16', 14200000),
  ('copper-melted-free', '2026-06-07', 17000000),
  ('copper-melted-free', '2026-06-30', 16000000),
  ('copper-melted-free', '2026-07-09', 16300000),
  ('copper-melted-free', '2026-08-13', 19000000),
  ('copper-melted-free', '2026-08-19', 19300000),
  ('copper-melted-free', '2026-08-20', 19300000),
  ('copper-melted-free', '2026-09-28', 25500000),
  ('copper-melted-free', '2026-09-30', 26500000),
  ('copper-melted-free', '2026-10-19', 29500000),
  ('copper-melted-free', '2026-11-12', 26500000),
  ('copper-melted-free', '2026-11-28', 26000000),
  ('copper-melted-free', '2026-11-29', 26700000),
  ('copper-melted-free', '2026-11-30', 28000000),
  ('copper-red-free', '2025-12-04', 12100000),
  ('copper-red-free', '2025-12-06', 12100000),
  ('copper-red-free', '2025-12-07', 12400000),
  ('copper-red-free', '2025-12-08', 12500000),
  ('copper-red-free', '2025-12-09', 12750000),
  ('copper-red-free', '2025-12-10', 12700000),
  ('copper-red-free', '2025-12-11', 12800000),
  ('copper-red-free', '2025-12-13', 12900000),
  ('copper-red-free', '2025-12-15', 13100000),
  ('copper-red-free', '2025-12-17', 13100000),
  ('copper-red-free', '2025-12-18', 13200000),
  ('copper-red-free', '2025-12-20', 13500000),
  ('copper-red-free', '2025-12-21', 13500000),
  ('copper-red-free', '2025-12-22', 13500000),
  ('copper-red-free', '2025-12-23', 13700000),
  ('copper-red-free', '2025-12-24', 13900000),
  ('copper-red-free', '2025-12-25', 14000000),
  ('copper-red-free', '2025-12-27', 14500000),
  ('copper-red-free', '2025-12-28', 14800000),
  ('copper-red-free', '2025-12-29', 15100000),
  ('copper-red-free', '2025-12-30', 14800000),
  ('copper-red-free', '2025-12-31', 14800000),
  ('copper-red-free', '2026-01-01', 14600000),
  ('copper-red-free', '2026-01-04', 14600000),
  ('copper-red-free', '2026-01-06', 14800000),
  ('copper-red-free', '2026-01-07', 15100000),
  ('copper-red-free', '2026-01-08', 15300000),
  ('copper-red-free', '2026-01-31', 15300000),
  ('copper-red-free', '2026-02-01', 15400000),
  ('copper-red-free', '2026-02-03', 15300000),
  ('copper-red-free', '2026-02-10', 15400000),
  ('copper-red-free', '2026-02-14', 15500000),
  ('copper-red-free', '2026-02-16', 15400000),
  ('copper-red-free', '2026-02-18', 15400000),
  ('copper-red-free', '2026-02-21', 15500000),
  ('copper-red-free', '2026-06-03', 19100000),
  ('copper-red-free', '2026-07-09', 18200000),
  ('copper-red-free', '2026-08-13', 21000000),
  ('copper-red-free', '2026-09-28', 27500000),
  ('copper-red-free', '2026-09-30', 28500000),
  ('copper-red-free', '2026-10-19', 31500000),
  ('copper-red-free', '2026-11-28', 28000000),
  ('copper-red-free', '2026-11-29', 29000000),
  ('copper-red-free', '2026-11-30', 30000000)
) AS w (series, d, price)
JOIN market.price_series s ON s.slug = w.series
WHERE NOT EXISTS (
  SELECT 1 FROM market.price_points q
  WHERE q.series_id = s.id AND q.status = 'published'
    AND (q.observed_at AT TIME ZONE 'Asia/Tehran')::date = w.d::date)
ON CONFLICT (series_id, observed_at) DO NOTHING;

DELETE FROM market.price_latest l USING market.price_series s
WHERE s.id = l.series_id AND s.slug IN ('copper-melted-free', 'copper-red-free');
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ('copper-melted-free', 'copper-red-free') AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

-- +goose Down
-- Nothing: the rejected prices were rejected on purpose, and staff can void any price in the admin.
SELECT 1;
