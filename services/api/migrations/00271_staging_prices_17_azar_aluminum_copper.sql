-- +goose Up
-- Today's prices (17 Azar 1405) of the owner's lists: 64 aluminium sheets (Nord Arak, Pars Aluman Kar, Pars; Toman per kg) and the 54 copper pipes (Toman per bar).
-- STAGING ONLY: the prices are written only when the demo seed profile has run on this database (it is refused in production, so
-- app.seed_runs has no 'demo' row there). Production gets these prices from the owner's bulk Excel («ورود گروهی»). Local databases are
-- migrated before they are seeded, so they get nothing either. Prices are Rial (Toman x 10), source «بازار», 12:00 Tehran, 17 Azar 1405 = 2026-12-08.
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE staging_prices_00271 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO staging_prices_00271 (slug, price)
SELECT w.slug, w.price FROM (VALUES
  ('aluminum-sheet-f006-free', 9774300),
  ('aluminum-sheet-f007-free', 9826800),
  ('aluminum-sheet-f008-free', 9774300),
  ('aluminum-sheet-f009-free', 9774300),
  ('aluminum-sheet-f010-free', 9826800),
  ('aluminum-sheet-f011-free', 9774300),
  ('aluminum-sheet-f012-free', 9774300),
  ('aluminum-sheet-f013-free', 9774300),
  ('aluminum-sheet-f014-free', 9826800),
  ('aluminum-sheet-f015-free', 9774300),
  ('aluminum-sheet-f016-free', 9774300),
  ('aluminum-sheet-f017-free', 9774300),
  ('aluminum-sheet-f018-free', 9826800),
  ('aluminum-sheet-f019-free', 9774300),
  ('aluminum-sheet-f020-free', 9774300),
  ('aluminum-sheet-f021-free', 9774300),
  ('aluminum-sheet-f022-free', 9735900),
  ('aluminum-sheet-f023-free', 9774300),
  ('aluminum-sheet-f024-free', 9774300),
  ('aluminum-sheet-f025-free', 9774300),
  ('aluminum-sheet-f026-free', 9735900),
  ('aluminum-sheet-f027-free', 9774300),
  ('aluminum-sheet-f028-free', 9774300),
  ('aluminum-sheet-f029-free', 9774300),
  ('aluminum-sheet-f030-free', 9735900),
  ('aluminum-sheet-f031-free', 9774300),
  ('aluminum-sheet-f032-free', 9774300),
  ('aluminum-sheet-f033-free', 9774300),
  ('aluminum-sheet-f034-free', 9735900),
  ('aluminum-sheet-f035-free', 9774300),
  ('aluminum-sheet-f036-free', 9774300),
  ('aluminum-sheet-f037-free', 9735900),
  ('aluminum-sheet-f038-free', 9683400),
  ('aluminum-sheet-f039-free', 9735900),
  ('aluminum-sheet-f040-free', 9735900),
  ('aluminum-sheet-f041-free', 9735900),
  ('aluminum-sheet-f042-free', 9735900),
  ('aluminum-sheet-f043-free', 9735900),
  ('aluminum-sheet-f044-free', 9735900),
  ('aluminum-sheet-f045-free', 9756900),
  ('aluminum-sheet-f046-free', 9730700),
  ('aluminum-sheet-f047-free', 9771800),
  ('aluminum-sheet-f048-free', 9719300),
  ('aluminum-sheet-f049-free', 9841100),
  ('aluminum-sheet-f050-free', 9841100),
  ('aluminum-sheet-f051-free', 9841100),
  ('aluminum-sheet-f052-free', 9841100),
  ('aluminum-sheet-f053-free', 9841100),
  ('aluminum-sheet-f054-free', 9841100),
  ('aluminum-sheet-f055-free', 9841100),
  ('aluminum-sheet-f056-free', 9745700),
  ('aluminum-sheet-f057-free', 9745700),
  ('aluminum-sheet-f058-free', 9745700),
  ('aluminum-sheet-f059-free', 9745700),
  ('aluminum-sheet-f060-free', 9745700),
  ('aluminum-sheet-f061-free', 9745700),
  ('aluminum-sheet-f062-free', 10008200),
  ('aluminum-sheet-f063-free', 10008200),
  ('aluminum-sheet-f064-free', 10008200),
  ('aluminum-sheet-f065-free', 10008200),
  ('aluminum-sheet-f066-free', 10419000),
  ('aluminum-sheet-f067-free', 9799500),
  ('aluminum-sheet-f068-free', 9799500),
  ('aluminum-sheet-f069-free', 9799500),
  ('copper-pipe-f001-free', 196173800),
  ('copper-pipe-f002-free', 129586400),
  ('copper-pipe-f003-free', 60606600),
  ('copper-pipe-f004-free', 96093300),
  ('copper-pipe-f005-free', 163478200),
  ('copper-pipe-f006-free', 153510000),
  ('copper-pipe-f007-free', 74163300),
  ('copper-pipe-f008-free', 232856800),
  ('copper-pipe-f009-free', 114036000),
  ('copper-pipe-f010-free', 192984000),
  ('copper-pipe-f011-free', 165471900),
  ('copper-pipe-f012-free', 79745500),
  ('copper-pipe-f013-free', 250799500),
  ('copper-pipe-f014-free', 122409300),
  ('copper-pipe-f015-free', 205344600),
  ('copper-pipe-f016-free', 129409100),
  ('copper-pipe-f017-free', 60523600),
  ('copper-pipe-f018-free', 195905500),
  ('copper-pipe-f019-free', 95961800),
  ('copper-pipe-f020-free', 163254600),
  ('copper-pipe-f021-free', 153300000),
  ('copper-pipe-f022-free', 74061800),
  ('copper-pipe-f023-free', 232538200),
  ('copper-pipe-f024-free', 113880000),
  ('copper-pipe-f025-free', 192720000),
  ('copper-pipe-f026-free', 165245500),
  ('copper-pipe-f027-free', 79636400),
  ('copper-pipe-f028-free', 250456400),
  ('copper-pipe-f029-free', 122241800),
  ('copper-pipe-f030-free', 205063700),
  ('copper-pipe-f031-free', 131477300),
  ('copper-pipe-f032-free', 61490900),
  ('copper-pipe-f033-free', 199036400),
  ('copper-pipe-f034-free', 97495500),
  ('copper-pipe-f035-free', 165863700),
  ('copper-pipe-f036-free', 155750000),
  ('copper-pipe-f037-free', 75245500),
  ('copper-pipe-f038-free', 236254600),
  ('copper-pipe-f039-free', 115700000),
  ('copper-pipe-f040-free', 195800000),
  ('copper-pipe-f041-free', 167886400),
  ('copper-pipe-f042-free', 80909100),
  ('copper-pipe-f043-free', 254459200),
  ('copper-pipe-f044-free', 108112500),
  ('copper-pipe-f045-free', 124195500),
  ('copper-pipe-f046-free', 208340900),
  ('copper-pipe-f047-free', 120172900),
  ('copper-pipe-f048-free', 201580400),
  ('copper-pipe-f049-free', 173902500),
  ('copper-pipe-f050-free', 155923300),
  ('copper-pipe-f051-free', 447956400),
  ('copper-pipe-f052-free', 314430900),
  ('copper-pipe-f053-free', 947600000),
  ('copper-pipe-f054-free', 126633800)
) AS w(slug, price)
WHERE EXISTS (SELECT 1 FROM app.seed_runs WHERE profile = 'demo');

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM staging_prices_00271 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, staging_prices_00271 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN staging_prices_00271 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

-- Today's prices are not sent as price SMS (the cursor moves to now).
UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM staging_prices_00271);

END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void any price in the admin.
SELECT 1;
