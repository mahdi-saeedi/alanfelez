-- +goose Up
-- IME trades of 1405/09/21 and 1405/09/22 (2026-12-12 and 2026-12-13) from the owner's four exchange files (aluminium, iron and steel,
-- copper, iron ore). Same rule as 00282: the price of a symbol and day is the weighted average of its priced contracts (sum of the
-- trade values / sum of the volumes, Rial per kg); rows with no trade are not used. 46 prices for 43 symbols, all of them
-- products the site already has (no new product). A symbol that traded is shown again if it was hidden. Latest prices are rebuilt
-- with the 10-day rule of 00099/00286 (no daily change when the previous trade is older) and kept out of the price SMS, like the
-- earlier IME loads.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alm-ap06101-ime', '2026-12-13', 7841467),
  ('aluminum-ime-alm-ap10201-ime', '2026-12-13', 7802260),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-13', 7841467),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-13', 7841467),
  ('aluminum-ime-iac-ap13001-ime', '2026-12-13', 7645430),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-12', 7719471),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-13', 7723845),
  ('aluminum-ime-ialc-alox-ime', '2026-12-13', 1357239),
  ('copper-ime-asf-cr08ab-000-ime', '2026-12-12', 31586923),
  ('iron-ime-aisc-bso824x-00-ime', '2026-12-12', 950000),
  ('iron-ime-alco-ar10b38a-00-ime', '2026-12-12', 1644983),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-12', 1253640),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-13', 1253640),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-12', 1343560),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-13', 1343560),
  ('iron-ime-bisc-pell-00-ime', '2026-12-13', 227641),
  ('iron-ime-chmi-pell-00-ime', '2026-12-13', 216608),
  ('iron-ime-dkpc-oaioc-00-ime', '2026-12-13', 146429),
  ('iron-ime-ehs-oaioc-00-ime', '2026-12-13', 153561),
  ('iron-ime-esc-hbenn03e-00-ime', '2026-12-12', 1389241),
  ('iron-ime-esc-hbnen03e-00-ime', '2026-12-12', 1389241),
  ('iron-ime-esc-hbnne03e-00-ime', '2026-12-12', 1389241),
  ('iron-ime-esc-sbee03e-00-ime', '2026-12-12', 1375349),
  ('iron-ime-esc-sben03e-00-ime', '2026-12-12', 1389241),
  ('iron-ime-esc-sbne03e-00-ime', '2026-12-12', 1389241),
  ('iron-ime-froj-arck15b-00-ime', '2026-12-12', 1265000),
  ('iron-ime-froj-arck45b-00-ime', '2026-12-12', 1364000),
  ('iron-ime-fzi-pell-00-ime', '2026-12-13', 222241),
  ('iron-ime-ghz-pell-00-ime', '2026-12-13', 233041),
  ('iron-ime-golg-oaioc-00-ime', '2026-12-13', 149995),
  ('iron-ime-golg-pell-00-ime', '2026-12-13', 233041),
  ('iron-ime-imid-oaiol-620-ime', '2026-12-13', 18595),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-12', 1421795),
  ('iron-ime-kave-oaioc-00-ime', '2026-12-13', 149438),
  ('iron-ime-ksfn-sben03e-00-ime', '2026-12-12', 1270000),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-12', 1082000),
  ('iron-ime-msc-cs00000-00-ime', '2026-12-12', 1905623),
  ('iron-ime-msc-cs00001-00-ime', '2026-12-12', 1908240),
  ('iron-ime-msc-hsr00000-00-ime', '2026-12-12', 1371451),
  ('iron-ime-msc-hsv00000-00-ime', '2026-12-12', 1371451),
  ('iron-ime-pzb-sw5532-00-ime', '2026-12-12', 1138982),
  ('iron-ime-rscc-oaioc-00-ime', '2026-12-13', 149995),
  ('iron-ime-smo-pell-00-ime', '2026-12-13', 222241),
  ('iron-ime-snd-oaioc-00-ime', '2026-12-13', 141629),
  ('iron-ime-snd-pell-00-ime', '2026-12-13', 222241),
  ('iron-ime-wsc-sben03e-00-ime', '2026-12-12', 1180000);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM wk_ime w
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, source_id = EXCLUDED.source_id, status = 'published', reviewed_at = NULL, is_manual = true;

-- A symbol that traded is shown (its product and series).
UPDATE market.price_series s SET active = true, updated_at = now()
FROM wk_ime w WHERE s.slug = w.series AND NOT s.active;
UPDATE market.products p SET active = true, updated_at = now()
FROM market.price_series s, wk_ime w WHERE s.product_id = p.id AND s.slug = w.series AND NOT p.active;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          AND q.observed_at >= p.observed_at - interval '10 days'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE p.status = 'published' AND s.slug IN (SELECT series FROM wk_ime)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
