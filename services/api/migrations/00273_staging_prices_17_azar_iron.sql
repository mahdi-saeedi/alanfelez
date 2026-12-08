-- +goose Up
-- Today's prices (17 Azar 1405) of the owner's iron lists: 118 black sheets (Toman per kg) and 46 beams (Toman per bar «شاخه» or per kg, as the list says).
-- STAGING ONLY: the prices are written only when the demo seed profile has run on this database (it is refused in production, so
-- app.seed_runs has no 'demo' row there). Production gets these prices from the owner's bulk Excel («ورود گروهی»). Local databases are
-- migrated before they are seeded, so they get nothing either. Prices are Rial (Toman x 10), source «بازار», 12:00 Tehran, 17 Azar 1405 = 2026-12-08.
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE staging_prices_00273 (slug text, price bigint) ON COMMIT DROP;
INSERT INTO staging_prices_00273 (slug, price)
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
WHERE EXISTS (SELECT 1 FROM app.seed_runs WHERE profile = 'demo');

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (date '2026-12-08' + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM staging_prices_00273 w JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s, staging_prices_00273 w WHERE s.id = l.series_id AND s.slug = w.slug;
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN staging_prices_00273 w ON w.slug = s.slug
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

-- Today's prices are not sent as price SMS (the cursor moves to now).
UPDATE app.price_update_cursor SET notified_through = now() WHERE EXISTS (SELECT 1 FROM staging_prices_00273);

END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void any price in the admin.
SELECT 1;
