-- +goose Up
-- The 13 prices of 21 Azar 1405 that 00298 held back because they moved more than 20 %: the owner confirmed them as in his files
-- (2026-12-12): 4 beams per bar (the numbers look like per-kg prices), 7 sponge-iron rows, Ni-hard cast iron and one pipe.
-- Written like 00298 (manual, published, source «بازار», latest price of the day, no price SMS). Rial = Toman x 10.
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE prices_00299 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO prices_00299 (slug, price) VALUES
  ('cast-iron-ni-hard-free', 1500000),
  ('iron-raw-0039-free', 442350000),
  ('iron-raw-0043-free', 441038000),
  ('iron-raw-0044-free', 439634000),
  ('iron-raw-0045-free', 436621000),
  ('iron-raw-0046-free', 429597000),
  ('iron-raw-0047-free', 444810000),
  ('iron-raw-0052-free', 440930000),
  ('iron-mkt-0581-free', 1272700),
  ('iron-mkt-0588-free', 1772700),
  ('iron-mkt-0596-free', 1454500),
  ('iron-mkt-0603-free', 1727300),
  ('iron-mkt-0683-free', 1788200);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, date_trunc('second', now()), w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM prices_00299 w JOIN market.price_series s ON s.slug = w.slug AND s.active
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < date_trunc('day', now() AT TIME ZONE 'Asia/Tehran') AT TIME ZONE 'Asia/Tehran'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN prices_00299 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM prices_00299);
END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void any price in the admin.
SELECT 1;
