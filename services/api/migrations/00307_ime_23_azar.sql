-- +goose Up
-- IME trades of 1405/09/23 (2026-12-14) from the owner's four exchange files (iron and steel, aluminium, copper, iron ore).
-- Same rule as 00304: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg); rows with no trade are not used. 39 prices for 39 symbols, all of them products the site
-- already has. A symbol that traded is shown again if it was hidden. Latest prices are rebuilt with the 10-day rule and kept out
-- of the price SMS, like the earlier IME loads.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-14', 7841467),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-14', 7723845),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-14', 30113424),
  ('copper-ime-jsnw-cr08ab-ime', '2026-12-14', 30113424),
  ('copper-ime-nci-cr08ab-ime', '2026-12-14', 30113424),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-14', 30113424),
  ('iron-ime-aisc-bsg194x-00-ime', '2026-12-14', 937063),
  ('iron-ime-akas-bsg194x-00-ime', '2026-12-14', 881246),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-14', 1253640),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-14', 1343560),
  ('iron-ime-anf-bsg194x-00-ime', '2026-12-14', 954840),
  ('iron-ime-atsc-bsg017oo-00-ime', '2026-12-14', 903325),
  ('iron-ime-chmi-bsg194x-00-ime', '2026-12-14', 925076),
  ('iron-ime-chmi-pell-00-ime', '2026-12-14', 216608),
  ('iron-ime-ftsh-bsg00oo-00-ime', '2026-12-14', 802208),
  ('iron-ime-ftsh-bsg017oo-00-ime', '2026-12-14', 887814),
  ('iron-ime-ftsh-bsg194x-00-ime', '2026-12-14', 893343),
  ('iron-ime-ftsh-bsg324x-00-ime', '2026-12-14', 892497),
  ('iron-ime-fzi-bsg194x-00-ime', '2026-12-14', 940912),
  ('iron-ime-fzi-bsg324x-00-ime', '2026-12-14', 958958),
  ('iron-ime-gmb-bsg017oo-00-ime', '2026-12-14', 901599),
  ('iron-ime-golg-pell-00-ime', '2026-12-14', 233041),
  ('iron-ime-jast-bsg017oo-00-ime', '2026-12-14', 899736),
  ('iron-ime-ksc-bsg194x-00-ime', '2026-12-14', 1017297),
  ('iron-ime-kskc-bsg194x-00-ime', '2026-12-14', 803224),
  ('iron-ime-mbsi-bsg194x-00-ime', '2026-12-14', 909836),
  ('iron-ime-mfni-bsg194x-00-ime', '2026-12-14', 910749),
  ('iron-ime-msc-ps10000-00-ime', '2026-12-14', 2626431),
  ('iron-ime-msc-ts11112-00-ime', '2026-12-14', 2995752),
  ('iron-ime-ngfa-bsg194x-00-ime', '2026-12-14', 918500),
  ('iron-ime-nghs-bsg194x-00-ime', '2026-12-14', 1009828),
  ('iron-ime-pbig-bsg194x-00-ime', '2026-12-14', 915351),
  ('iron-ime-psa-bsg00oo-00-ime', '2026-12-14', 796446),
  ('iron-ime-sis-bsg194x-00-ime', '2026-12-14', 936967),
  ('iron-ime-sskc-bsg00oo-00-ime', '2026-12-14', 796643),
  ('iron-ime-tfet-bsg017oo-00-ime', '2026-12-14', 892608),
  ('iron-ime-ybsc-bsg194x-00-ime', '2026-12-14', 948299),
  ('iron-ime-zajt-bsg194x-00-ime', '2026-12-14', 966757),
  ('iron-ime-znz-bso323x-00-ime', '2026-12-14', 811807);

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
