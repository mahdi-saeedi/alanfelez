-- +goose Up
-- Today's prices (17 Azar 1405) of the owner's list of the stranded cables (53 sizes, Toman per METRE). STAGING ONLY, like 00271.
-- STAGING ONLY: the prices are written only when the demo seed profile has run on this database (it is refused in production, so
-- app.seed_runs has no 'demo' row there). Production gets these prices from the owner's bulk Excel («ورود گروهی»). Local databases are
-- migrated before they are seeded, so they get nothing either. Prices are Rial (Toman x 10), source «بازار», 12:00 Tehran, 17 Azar 1405 = 2026-12-08.
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE staging_prices_00275 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO staging_prices_00275 (slug, price)
SELECT w.slug, w.price FROM (VALUES
  ('copper-cable-1x16-free', 7409100),
  ('copper-cable-1x25-free', 11136400),
  ('copper-cable-1x35-free', 15454500),
  ('copper-cable-1x50-free', 21954500),
  ('copper-cable-1x70-free', 30863600),
  ('copper-cable-1x95-free', 41818200),
  ('copper-cable-1x120-free', 52545500),
  ('copper-cable-1x150-free', 65772700),
  ('copper-cable-1x185-free', 80636400),
  ('copper-cable-1x240-free', 106363600),
  ('copper-cable-1x300-free', 133636400),
  ('copper-cable-2x1-free', 1236400),
  ('copper-cable-2x1p5-free', 1709100),
  ('copper-cable-2x2p5-free', 2754500),
  ('copper-cable-2x4-free', 4272700),
  ('copper-cable-2x6-free', 6090900),
  ('copper-cable-2x10-free', 10909100),
  ('copper-cable-2x16-free', 16363600),
  ('copper-cable-3x1-free', 1681800),
  ('copper-cable-3x1p5-free', 2418200),
  ('copper-cable-3x2p5-free', 3909100),
  ('copper-cable-3x4-free', 6000000),
  ('copper-cable-3x6-free', 8700000),
  ('copper-cable-3x10-free', 15318200),
  ('copper-cable-3x16-free', 23136400),
  ('copper-cable-3x25-free', 35863600),
  ('copper-cable-3x16-25-free', 42272700),
  ('copper-cable-3x35-free', 49590900),
  ('copper-cable-3x16-35-free', 55545500),
  ('copper-cable-3x50-free', 70818200),
  ('copper-cable-3x25-50-free', 81818200),
  ('copper-cable-3x70-free', 99272700),
  ('copper-cable-3x35-70-free', 115454500),
  ('copper-cable-3x50-95-free', 156181800),
  ('copper-cable-3x70-120-free', 198000000),
  ('copper-cable-4x1-free', 2200000),
  ('copper-cable-4x1p5-free', 3136400),
  ('copper-cable-4x2p5-free', 5036400),
  ('copper-cable-4x4-free', 7800000),
  ('copper-cable-4x6-free', 11272700),
  ('copper-cable-4x10-free', 20000000),
  ('copper-cable-4x16-free', 30545500),
  ('copper-cable-4x25-free', 46636400),
  ('copper-cable-4x35-free', 65181800),
  ('copper-cable-5x1-free', 2727300),
  ('copper-cable-5x1p5-free', 3936400),
  ('copper-cable-5x2p5-free', 6318200),
  ('copper-cable-5x4-free', 9709100),
  ('copper-cable-5x6-free', 14136400),
  ('copper-cable-5x10-free', 24818200),
  ('copper-cable-5x16-free', 38181800),
  ('copper-cable-5x25-free', 59272700),
  ('copper-cable-5x35-free', 82090900)
) AS w(slug, price)
WHERE EXISTS (SELECT 1 FROM app.seed_runs WHERE profile = 'demo');

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM staging_prices_00275 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, staging_prices_00275 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN staging_prices_00275 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

-- Today's prices are not sent as price SMS (the cursor moves to now).
UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM staging_prices_00275);

END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void any price in the admin.
SELECT 1;
