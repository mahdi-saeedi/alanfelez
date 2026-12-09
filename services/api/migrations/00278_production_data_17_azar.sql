-- +goose Up
-- Production data of 17 Azar 1405 (owner, 2026-12-09: «خودت روی سایت اصلی بگذار»), through git as every production change:
--  1. today's prices of the owner's lists (335 series: aluminium sheets, copper pipes and cables, iron sheets and beams; the same numbers as the
--     staging migrations 00271, 00273 and 00275, Rial = Toman x 10, source «بازار», 12:00 Tehran, 17 Azar = 2026-12-08), written like staff would
--     (manual, published); series that do not exist on a database are skipped;
--  2. the 11 auction notices of 17 Azar (same as config/seed/demo/33-auctions-17-azar-1405.yaml), fixed ids so a second run adds nothing;
--  3. the dollar price 293 000 Toman (what staff type in the admin: one value that replaces the old one).
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE prod_prices_00271 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO prod_prices_00271 (slug, price)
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
;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM prod_prices_00271 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, prod_prices_00271 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN prod_prices_00271 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM prod_prices_00271);

END
$mig$;
-- +goose StatementEnd


-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE prod_prices_00273 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO prod_prices_00273 (slug, price)
SELECT w.slug, w.price FROM (VALUES
  ('iron-mkt-0107-free', 1758600),
  ('iron-mkt-0110-free', 1740200),
  ('iron-mkt-0121-free', 1785900),
  ('iron-mkt-0124-free', 1767500),
  ('iron-mkt-0108-free', 1653000),
  ('iron-mkt-0111-free', 1625500),
  ('iron-mkt-0114-free', 1570100),
  ('iron-mkt-0122-free', 1680300),
  ('iron-mkt-0126-free', 1652700),
  ('iron-mkt-0129-free', 1625200),
  ('iron-mkt-0109-free', 1653000),
  ('iron-mkt-0112-free', 1625500),
  ('iron-mkt-0117-free', 1570100),
  ('iron-mkt-0123-free', 1680300),
  ('iron-mkt-0125-free', 1652700),
  ('iron-mkt-0136-free', 1616000),
  ('iron-mkt-0113-free', 1469100),
  ('iron-mkt-0128-free', 1570100),
  ('iron-mkt-0127-free', 1533400),
  ('iron-mkt-0058-free', 1551700),
  ('iron-mkt-0118-free', 1570400),
  ('iron-mkt-0137-free', 1597600),
  ('iron-mkt-0139-free', 1661900),
  ('iron-mkt-0138-free', 1616000),
  ('iron-mkt-0059-free', 1542500),
  ('iron-mkt-0076-free', 1777100),
  ('iron-mkt-0077-free', 1808900),
  ('iron-mkt-0092-free', 1772600),
  ('iron-mkt-0101-free', 1527300),
  ('iron-mkt-0102-free', 1563600),
  ('iron-mkt-0119-free', 1579300),
  ('iron-mkt-0140-free', 1606800),
  ('iron-mkt-0142-free', 1661900),
  ('iron-mkt-0141-free', 1634400),
  ('iron-mkt-0093-free', 1681600),
  ('iron-mkt-0094-free', 1718000),
  ('iron-mkt-0103-free', 1472700),
  ('iron-mkt-0105-free', 1545500),
  ('iron-mkt-0120-free', 1579300),
  ('iron-mkt-0143-free', 1606800),
  ('iron-mkt-0145-free', 1661900),
  ('iron-mkt-0144-free', 1625200),
  ('iron-mkt-0148-free', 1441500),
  ('iron-mkt-0160-free', 1509100),
  ('iron-mkt-0174-free', 1581800),
  ('iron-mkt-0068-free', 1667800),
  ('iron-mkt-0078-free', 1663200),
  ('iron-mkt-0079-free', 1699800),
  ('iron-mkt-0098-free', 1472700),
  ('iron-mkt-0104-free', 1490900),
  ('iron-mkt-0115-free', 1533400),
  ('iron-mkt-0130-free', 1560900),
  ('iron-mkt-0132-free', 1597600),
  ('iron-mkt-0131-free', 1570100),
  ('iron-mkt-0146-free', 1441500),
  ('iron-mkt-0149-free', 1509100),
  ('iron-mkt-0161-free', 1528000),
  ('iron-mkt-0057-free', 1372700),
  ('iron-mkt-0065-free', 1445500),
  ('iron-mkt-0069-free', 1686200),
  ('iron-mkt-0080-free', 1681600),
  ('iron-mkt-0116-free', 1515000),
  ('iron-mkt-0133-free', 1542500),
  ('iron-mkt-0135-free', 1579300),
  ('iron-mkt-0134-free', 1560900),
  ('iron-mkt-0147-free', 1441500),
  ('iron-mkt-0150-free', 1463600),
  ('iron-mkt-0151-free', 1500000),
  ('iron-mkt-0162-free', 1481800),
  ('iron-mkt-0163-free', 1518200),
  ('iron-mkt-0064-free', 1409100),
  ('iron-mkt-0066-free', 1441500),
  ('iron-mkt-0070-free', 1568000),
  ('iron-mkt-0081-free', 1563500),
  ('iron-mkt-0082-free', 1590800),
  ('iron-mkt-0152-free', 1436400),
  ('iron-mkt-0153-free', 1472700),
  ('iron-mkt-0164-free', 1436400),
  ('iron-mkt-0165-free', 1472700),
  ('iron-mkt-0063-free', 1409100),
  ('iron-mkt-0071-free', 1568000),
  ('iron-mkt-0083-free', 1563500),
  ('iron-mkt-0084-free', 1590800),
  ('iron-mkt-0096-free', 1441500),
  ('iron-mkt-0154-free', 1436400),
  ('iron-mkt-0155-free', 1472700),
  ('iron-mkt-0166-free', 1436400),
  ('iron-mkt-0167-free', 1472700),
  ('iron-mkt-0060-free', 1568000),
  ('iron-mkt-0062-free', 1427300),
  ('iron-mkt-0085-free', 1563500),
  ('iron-mkt-0086-free', 1590800),
  ('iron-mkt-0097-free', 1450700),
  ('iron-mkt-0156-free', 1436400),
  ('iron-mkt-0157-free', 1472700),
  ('iron-mkt-0168-free', 1436400),
  ('iron-mkt-0169-free', 1472700),
  ('iron-mkt-0061-free', 1409100),
  ('iron-mkt-0067-free', 1450700),
  ('iron-mkt-0072-free', 1563500),
  ('iron-mkt-0087-free', 1563500),
  ('iron-mkt-0088-free', 1590800),
  ('iron-mkt-0099-free', 1472700),
  ('iron-mkt-0158-free', 1436400),
  ('iron-mkt-0170-free', 1436400),
  ('iron-mkt-0171-free', 1472800),
  ('iron-mkt-0073-free', 1568000),
  ('iron-mkt-0089-free', 1563500),
  ('iron-mkt-0090-free', 1590800),
  ('iron-mkt-0100-free', 1436400),
  ('iron-mkt-0159-free', 1472800),
  ('iron-mkt-0172-free', 1436400),
  ('iron-mkt-0173-free', 1472800),
  ('iron-mkt-0091-free', 1481700),
  ('iron-mkt-0095-free', 1522600),
  ('iron-mkt-0106-free', 1518000),
  ('iron-mkt-0074-free', 2004300),
  ('iron-mkt-0075-free', 2049800),
  ('iron-beam-zob-12-teh-bar-free', 229090900),
  ('iron-beam-zob-14-esf-bar-free', 195454500),
  ('iron-mkt-0570-free', 1254500),
  ('iron-beam-zob-14-teh-bar-free', 195454500),
  ('iron-beam-zob-16-esf-bar-free', 240909100),
  ('iron-mkt-0576-free', 1254500),
  ('iron-beam-zob-16-teh-bar-free', 240909100),
  ('iron-beam-zob-18-esf-bar-free', 295454500),
  ('iron-mkt-0581-free', 1254500),
  ('iron-beam-zob-18-teh-bar-free', 295454500),
  ('iron-beam-zob-20-esf-bar-free', 490909100),
  ('iron-mkt-0588-free', 1800000),
  ('iron-beam-zob-20-teh-bar-free', 490909100),
  ('iron-beam-zob-22-esf-bar-free', 500000000),
  ('iron-mkt-0592-free', 1563600),
  ('iron-beam-zob-22-teh-bar-free', 500000000),
  ('iron-beam-zob-24-esf-bar-free', 545454500),
  ('iron-mkt-0596-free', 1472700),
  ('iron-beam-zob-24-teh-bar-free', 545454500),
  ('iron-beam-zob-27-esf-bar-free', 650000000),
  ('iron-mkt-0600-free', 1472700),
  ('iron-beam-zob-27-teh-bar-free', 650000000),
  ('iron-beam-zob-30-esf-bar-free', 895454500),
  ('iron-mkt-0603-free', 1772700),
  ('iron-beam-zob-30-teh-bar-free', 895454500),
  ('iron-beam-fayco-14-teh-bar-free', 159090900),
  ('iron-beam-fayco-16-teh-bar-free', 204545500),
  ('iron-mkt-0563-free', 309090900),
  ('iron-mkt-0561-free', 390909100),
  ('iron-beam-fayco-24-teh-bar-free', 463636400),
  ('iron-beam-aryan-24-teh-bar-free', 454545500),
  ('iron-beam-aryan-22-teh-bar-free', 372727300),
  ('iron-beam-aryan-20-fac-bar-free', 309090900),
  ('iron-beam-ahvaz-14-teh-bar-free', 154545500),
  ('iron-beam-yazd-14-teh-bar-free', 159090900),
  ('iron-beam-yazd-16-teh-bar-free', 204545500),
  ('iron-beam-yazd-18-teh-bar-free', 250000000),
  ('iron-beam-yazd-20-teh-bar-free', 309090900),
  ('iron-beam-yazd-22-teh-bar-free', 390909100),
  ('iron-beam-yazd-24-teh-bar-free', 463636400),
  ('iron-beam-mahan-18-teh-bar-free', 236363600),
  ('iron-beam-kermanshah-14-teh-bar-free', 154545500),
  ('iron-beam-atlas-14-teh-bar-free', 145454500),
  ('iron-beam-khayyam-20-teh-bar-free', 310909100),
  ('iron-beam-khayyam-16-teh-bar-free', 201818200),
  ('iron-beam-khayyam-14-teh-bar-free', 156363600)
) AS w(slug, price)
;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM prod_prices_00273 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, prod_prices_00273 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN prod_prices_00273 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM prod_prices_00273);

END
$mig$;
-- +goose StatementEnd


-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE prod_prices_00275 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO prod_prices_00275 (slug, price)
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
;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM prod_prices_00275 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, prod_prices_00275 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN prod_prices_00275 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM prod_prices_00275);

END
$mig$;
-- +goose StatementEnd



-- +goose StatementBegin
DO $mig$
BEGIN
INSERT INTO market.auctions (id, title_fa, metal_id, category, quantity, unit, status, deadline_at, location_fa, details_fa)
SELECT v.id, v.title_fa, m.id, v.category, v.quantity, v.unit, 'open', v.deadline_at, v.location_fa, v.details_fa
FROM (VALUES
  ('00000000-0000-4000-a000-00000000b032'::uuid, $a$مزایده آهن آلات مستعمل سازه نگهبان باقیمانده از خطوط قطارشهری- مزایده شماره 19(نوبت دوم)$a$, 'iron', 'scrap', 350000, 'kg', timestamptz '2026-12-28T20:00:00Z', $a$انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد$a$, $a$شرح: آهن آلات مستعمل باقیمانده از پروژهای احداث خطوط قطارشهری به وزن تقریبی 350 تن
تاریخ مزایده: 17/9/1405 تا 7/10/1405
شماره مزایده: 1005001644000001
شماره پارتی: 1105001644000001
آدرس: انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 12,775,000,000
تلفن ثابت: 33030402
مقدار و تعداد: 350000
قیمت پایه: 730,000
قیمت کل: 255,500,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b033'::uuid, $a$مزایده آهن آلات مستعمل سازه نگهبان باقیمانده از خطوط قطارشهری- مزایده 21$a$, 'iron', 'scrap', 350000, 'kg', timestamptz '2026-12-28T20:00:00Z', $a$انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد$a$, $a$شرح: مزایده آهن آلات مستعمل سازه نگهبان باقیمانده از خطوط قطارشهری (350 تن)
مبلغ فوق بدون ارزش افزوده است و پرداخت ارزش افزوده و کلیه کسورات به عهده برنده مزایده است.
تاریخ مزایده: 17/9/1405 تا 7/10/1405
شماره مزایده: 1005001644000002
شماره پارتی: 1105001644000002
آدرس: انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 12,775,000,000
تلفن ثابت: 33030402
مقدار و تعداد: 350000
قیمت پایه: 730,000
قیمت کل: 255,500,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b034'::uuid, $a$فروش انواع ضایعات فلزی ناشی از درب و پنجره های فلزی مستعمل موجود در امور منابع آب شهرستان آذرشهر$a$, 'iron', 'scrap', 25000, 'kg', timestamptz '2026-12-28T20:00:00Z', $a$شهرستان آذرشهر اداره منابع آب آذرشهر$a$, $a$شرح: روش انواع ضایعات فلزی ناشی از درب و پنجره های فلزی مستعمل موجود در اداره منابع آب آذرشهرتاریخ
تاریخ مزایده: 17/9/1405 تا 7/10/1405
شماره مزایده: 1005001186000005
شماره پارتی: 1105001186000005
آدرس: شهرستان آذرشهر اداره منابع آب آذرشهر
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 1,000,000,000
تلفن ثابت: 33382111
مقدار و تعداد: 25000
قیمت پایه: 800,000
قیمت کل: 20,000,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b035'::uuid, $a$فروش ضایعات$a$, 'iron', 'scrap', 8000, 'kg', timestamptz '2026-12-26T20:00:00Z', $a$اصفهان - اتوبان ذوب آهن - شهر ابریشم - انتهای بلوار الغدیر$a$, $a$شرح: ضایعات آهن آلات
تاریخ مزایده: 17/9/1405 تا 5/10/1405
شماره مزایده: 1005003447000001
شماره پارتی: 1105003447000001
آدرس: اصفهان - اتوبان ذوب آهن - شهر ابریشم - انتهای بلوار الغدیر
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 1
تلفن ثابت: 37442702
شماره همراه: 09162868099
مقدار و تعداد: 8000
قیمت پایه: 635,000
قیمت کل: 5,080,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b036'::uuid, $a$فروش ضایعات فلزی و غیر فلزی و داغی لوازم ماشین آلات شهرداری$a$, 'iron', 'scrap', 4610, 'kg', timestamptz '2026-12-24T20:00:00Z', $a$جویبار - شهر کوهی خیل بلوار دریا خیابان  شریفزاده  ساختمان شهرداری$a$, $a$شرح: فروش اموال ضایعاتی فلزی و غیر فلزی
تاریخ مزایده: 17/9/1405 تا 3/10/1405
شماره مزایده: 1005093307000001
شماره پارتی: 1105093307000001
آدرس: جویبار - شهر کوهی خیل بلوار دریا خیابان  شریفزاده  ساختمان شهرداری
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 729,500,000
تلفن ثابت: 42563382
مقدار و تعداد: 
1 آهن سنگین – واحد: کیلوگرم – مقدار: ۳,۰۰۰ – قیمت واحد: ۵۰۰,۰۰۰ – قیمت کل: ۱,۵۰۰,۰۰۰,۰۰۰
2آهن سبک – واحد: کیلوگرم – مقدار: ۳۰۰ – قیمت واحد: ۴۰۰,۰۰۰ – قیمت کل: ۱۲۰,۰۰۰,۰۰۰
3پلاستیک (لاکی) – واحد: کیلوگرم – مقدار: ۱۰۰ – قیمت واحد: ۲۰۰,۰۰۰ – قیمت کل: ۲۰,۰۰۰,۰۰۰
4جا پیت – واحد: کیلوگرم – مقدار: ۱۰۰ – قیمت واحد: ۹۰۰,۰۰۰ – قیمت کل: ۹۰,۰۰۰,۰۰۰
5آلومینیوم – واحد: کیلوگرم – مقدار: ۴۰۰ – قیمت واحد: ۴,۰۰۰,۰۰۰ – قیمت کل: ۱,۶۰۰,۰۰۰,۰۰۰
6آلومینیوم خشکه – واحد: کیلوگرم – مقدار: ۳۰۰ – قیمت واحد: ۳,۰۰۰,۰۰۰ – قیمت کل: ۹۰۰,۰۰۰,۰۰۰
7لوپ – واحد: کیلوگرم – مقدار: ۲۰۰ – قیمت واحد: ۱۵,۰۰۰,۰۰۰ – قیمت کل: ۳,۰۰۰,۰۰۰,۰۰۰
8سیم‌پیچ – واحد: کیلوگرم – مقدار: ۱۰ – قیمت واحد: ۱,۵۰۰,۰۰۰ – قیمت کل: ۱۵,۰۰۰,۰۰۰
9 کارتن – واحد: کیلوگرم – مقدار: ۱۰۰ – قیمت واحد: ۳۰۰,۰۰۰ – قیمت کل: ۳۰,۰۰۰,۰۰۰
10 تیوپ ماشین – واحد: کیلوگرم – مقدار: ۵۰ – قیمت واحد: ۲۰۰,۰۰۰ – قیمت کل: ۱۰,۰۰۰,۰۰۰
11 لامپ کم‌مصرف – واحد: کیلوگرم – مقدار: ۵۰ – قیمت واحد: ۲۰۰,۰۰۰ – قیمت کل: ۱۰,۰۰۰,۰۰۰
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b037'::uuid, $a$فروش ضایعات انبار فرسوده شامل چوب . پلاستیک و آهن اداره کل راه آهن یزد$a$, 'iron', 'scrap', 3000, 'kg', timestamptz '2026-12-30T20:00:00Z', $a$اداره کل راه آهن استان یزد$a$, $a$شرح: ضایعات انبار فرسوده شامل چوب . پلاستیک و آهن اداره کل راه آهن یزد
تاریخ مزایده: 17/9/1405 تا 9/10/1405
شماره مزایده: 1005003157000019
شماره پارتی: 1105003157000019
آدرس: اداره کل راه آهن استان یزد
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 49,500,000
تلفن ثابت: 37248551
مقدار و تعداد: 3000
قیمت پایه: 330,000
قیمت کل: 990,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b038'::uuid, $a$فروش انواع اجناس فلزی اسقاطی (وزنی)$a$, 'iron', 'scrap', 1, 'kg', timestamptz '2026-12-29T20:00:00Z', $a$میدان ازادی خیابان هزارجریب$a$, $a$شرح: انواع اجناس فلزی اسقاطی (وزنی)
تاریخ مزایده: 17/9/1405 تا 8/10/1405
شماره مزایده: 1005004624000008
شماره پارتی: 1105004624000057
آدرس: میدان ازادی خیابان هزارجریب
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 53,750,000
تلفن ثابت: 37913791
مقدار و تعداد: 1
قیمت پایه: 250,000
قیمت کل: 250,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b039'::uuid, $a$مزایده اموال منقول مازاد بر استان البرز-ضایعات$a$, 'iron', 'scrap', 2000, 'kg', timestamptz '2026-12-27T20:00:00Z', $a$خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز$a$, $a$شرح: ضایعات آهن
تاریخ مزایده: 17/9/1405 تا 6/10/1405
شماره مزایده: 1005001458000001
شماره پارتی: 1105001458000001
آدرس: خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 40,000,000
تلفن ثابت: 34252002
مقدار و تعداد: 2000
قیمت پایه: 400,000
قیمت کل: 800,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b040'::uuid, $a$مزایده اموال منقول مازاد بر استان البرز-ضایعات$a$, 'aluminum', 'scrap', 1000, 'kg', timestamptz '2026-12-27T20:00:00Z', $a$خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز$a$, $a$شرح: ضایعات آلومینیوم
تاریخ مزایده: 17/9/1405 تا 6/10/1405
شماره مزایده: 1005001458000001
شماره پارتی: 1105001458000002
آدرس: خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 225,000,000
تلفن ثابت: 34252002
مقدار و تعداد: 1000
قیمت پایه: 4,500,000
قیمت کل: 4,500,000,000
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b041'::uuid, $a$مزایده اموال منقول مازاد بر استان البرز-ضایعات$a$, 'lead', 'scrap', 1, 'piece', timestamptz '2026-12-27T20:00:00Z', $a$خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز$a$, $a$شرح: انواع باطری
تاریخ مزایده: 17/9/1405 تا 6/10/1405
شماره مزایده: 1005001458000001
شماره پارتی: 1105001458000003
آدرس: خ -شهید بهشتی -نبش خ استانداری -روبروی تالار شهیدان نژاد فلاح -اداره امور شعب استان البرز
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 294,825,000
تلفن ثابت: 34252002
مقدار و تعداد: 1
. باطری ۲۵ آمپر – واحد: آمپر – مقدار: ۵ – قیمت واحد: ۷,۵۰۰,۰۰۰ – قیمت کل: ۳۷,۵۰۰,۰۰۰
2. باطری ۷ آمپر – واحد: آمپر – مقدار: ۳۵ – قیمت واحد: ۲,۱۰۰,۰۰۰ – قیمت کل: ۷۳,۵۰۰,۰۰۰
3. باطری ۹ آمپر – واحد: آمپر – مقدار: ۱۱۱ – قیمت واحد: ۲,۷۰۰,۰۰۰ – قیمت کل: ۲۹۹,۷۰۰,۰۰۰
4. باطری ۱۸ آمپر – واحد: آمپر – مقدار: ۱۶ – قیمت واحد: ۴,۸۰۰,۰۰۰ – قیمت کل: ۷۶,۸۰۰,۰۰۰
5. باطری ۲۰ آمپر – واحد: آمپر – مقدار: ۲۸ – قیمت واحد: ۶,۰۰۰,۰۰۰ – قیمت کل: ۱۶۸,۰۰۰,۰۰۰
6. باطری ۲۸ آمپر – واحد: آمپر – مقدار: ۵۹ – قیمت واحد: ۸,۴۰۰,۰۰۰ – قیمت کل: ۴۹۵,۶۰۰,۰۰۰
7. باطری ۴۲ آمپر – واحد: آمپر – مقدار: ۱۲۹ – قیمت واحد: ۱۲,۶۰۰,۰۰۰ – قیمت کل: ۱,۶۲۵,۴۰۰,۰۰۰
8. باطری ۱۰۰ آمپر – واحد: آمپر – مقدار: ۱۰۴ – قیمت واحد: ۳۰,۰۰۰,۰۰۰ – قیمت کل: ۳,۱۲۰,۰۰۰,۰۰۰
منبع: ستاد ایران$a$),
  ('00000000-0000-4000-a000-00000000b042'::uuid, $a$نوبت دوم فروش ضایعات و ادوات و تجهیزات کشاورزی و لوازم فلزی گالوانیزه مستعمل مرکز آموزش میاندوآب$a$, 'iron', 'scrap', 4000, 'kg', timestamptz '2026-12-24T20:00:00Z', $a$کیلومتر3 جاده سلماس - مرکز تحقیقات و آموزش کشاورزی و منابع طبیعی$a$, $a$شرح: ضایعات گالوانیزه مستعمل
تاریخ مزایده: 17/9/1405 تا 3/10/1405
شماره مزایده: 1005091460000007
شماره پارتی: 1105091460000017
آدرس: کیلومتر3 جاده سلماس - مرکز تحقیقات و آموزش کشاورزی و منابع طبیعی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 400,000,000
تلفن ثابت: 32722195
مقدار و تعداد: 4000
منبع: ستاد ایران$a$)
) AS v (id, title_fa, metal, category, quantity, unit, deadline_at, location_fa, details_fa)
JOIN market.metals m ON m.slug = v.metal
ON CONFLICT (id) DO NOTHING;
END
$mig$;
-- +goose StatementEnd

INSERT INTO app.site_settings (key, value)
VALUES ('usd_rate', jsonb_build_object('rial', 2930000, 'updated_at', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')))
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, updated_at = now();

-- +goose Down
SELECT 1;
