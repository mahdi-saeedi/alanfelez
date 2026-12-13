-- +goose Up
-- The IME prices of 21 and 22 Azar (00304) were loaded after the owner's «save again at the current price» upload of today, which stamped
-- the old price at the upload time (later than the trade day's noon), so the old price stayed the latest one: e.g. the AP15351 ingot showed
-- 7,719,471 while its last trade was 7,723,845. For every symbol of that load whose latest published price is not its last trade price,
-- the last trade price is saved again as a price of now (the same rule as the owner's upload: the date is the day it is entered), and the
-- latest prices are rebuilt with the 10-day rule. Kept out of the price SMS, like the earlier IME loads. Safe to run twice.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_last (series text, price bigint) ON COMMIT DROP;
INSERT INTO wk_last VALUES
  ('aluminum-ime-alm-ap06101-ime', 7841467),
  ('aluminum-ime-alm-ap10201-ime', 7802260),
  ('aluminum-ime-alsu-ap06101-ime', 7841467),
  ('aluminum-ime-alsu-ap0610a1-ime', 7841467),
  ('aluminum-ime-iac-ap13001-ime', 7645430),
  ('aluminum-ime-iac-ap15351-ime', 7723845),
  ('aluminum-ime-ialc-alox-ime', 1357239),
  ('copper-ime-asf-cr08ab-000-ime', 31586923),
  ('iron-ime-aisc-bso824x-00-ime', 950000),
  ('iron-ime-alco-ar10b38a-00-ime', 1644983),
  ('iron-ime-alco-arck15b-00-ime', 1253640),
  ('iron-ime-alco-arck45b-00-ime', 1343560),
  ('iron-ime-bisc-pell-00-ime', 227641),
  ('iron-ime-chmi-pell-00-ime', 216608),
  ('iron-ime-dkpc-oaioc-00-ime', 146429),
  ('iron-ime-ehs-oaioc-00-ime', 153561),
  ('iron-ime-esc-hbenn03e-00-ime', 1389241),
  ('iron-ime-esc-hbnen03e-00-ime', 1389241),
  ('iron-ime-esc-hbnne03e-00-ime', 1389241),
  ('iron-ime-esc-sbee03e-00-ime', 1375349),
  ('iron-ime-esc-sben03e-00-ime', 1389241),
  ('iron-ime-esc-sbne03e-00-ime', 1389241),
  ('iron-ime-froj-arck15b-00-ime', 1265000),
  ('iron-ime-froj-arck45b-00-ime', 1364000),
  ('iron-ime-fzi-pell-00-ime', 222241),
  ('iron-ime-ghz-pell-00-ime', 233041),
  ('iron-ime-golg-oaioc-00-ime', 149995),
  ('iron-ime-golg-pell-00-ime', 233041),
  ('iron-ime-imid-oaiol-620-ime', 18595),
  ('iron-ime-kas-hs00000-00-ime', 1421795),
  ('iron-ime-kave-oaioc-00-ime', 149438),
  ('iron-ime-ksfn-sben03e-00-ime', 1270000),
  ('iron-ime-kso-mreeeea3b-00-ime', 1082000),
  ('iron-ime-msc-cs00000-00-ime', 1905623),
  ('iron-ime-msc-cs00001-00-ime', 1908240),
  ('iron-ime-msc-hsr00000-00-ime', 1371451),
  ('iron-ime-msc-hsv00000-00-ime', 1371451),
  ('iron-ime-pzb-sw5532-00-ime', 1138982),
  ('iron-ime-rscc-oaioc-00-ime', 149995),
  ('iron-ime-smo-pell-00-ime', 222241),
  ('iron-ime-snd-oaioc-00-ime', 141629),
  ('iron-ime-snd-pell-00-ime', 222241),
  ('iron-ime-wsc-sben03e-00-ime', 1180000);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, now(), w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM wk_last w
JOIN market.price_series s ON s.slug = w.series
WHERE COALESCE((SELECT q.price_minor FROM market.price_points q
                WHERE q.series_id = s.id AND q.status = 'published' ORDER BY q.observed_at DESC LIMIT 1), -1) <> w.price
ON CONFLICT (series_id, observed_at) DO NOTHING;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          AND q.observed_at >= p.observed_at - interval '10 days'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE p.status = 'published' AND s.slug IN (SELECT series FROM wk_last)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_last));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
