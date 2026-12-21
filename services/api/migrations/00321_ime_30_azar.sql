-- +goose Up
-- IME trades of 1405/09/30 (2026-12-21) from the owner's three exchange files (iron and steel, aluminium, copper). Same rule as 00317/00318: the price of a
-- symbol and day is the weighted average of its priced contracts (sum of the trade values / sum of the volumes, Rial per kg); every trade of the day
-- was at the base price, so the «only above base» rule changes nothing. 15 prices for 15 symbols, all already known. The latest prices are marked as
-- changed now, so the «prices updated» SMS for the IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time (only symbols whose price
-- differs from the previous close count).
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('iron-ime-pzb-sw6532-00-ime', '2026-12-21', 1156212),
  ('iron-ime-alco-arc15ca-00-ime', '2026-12-21', 1387980),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-21', 1343560),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-21', 1253640),
  ('iron-ime-pzb-sw5532-00-ime', '2026-12-21', 1156212),
  ('iron-ime-arp-hs30109-00-ime', '2026-12-21', 1234306),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-21', 7518916),
  ('aluminum-ime-ialc-alox-ime', '2026-12-21', 1375686),
  ('aluminum-ime-alm-ap10151-ime', '2026-12-21', 7500119),
  ('aluminum-ime-alm-ap06101-ime', '2026-12-21', 7518916),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-21', 7406132),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-21', 29506587),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-21', 29506587),
  ('copper-ime-krci-cr08ab-ime', '2026-12-21', 29506587),
  ('copper-ime-nci-cr08ab-ime', '2026-12-21', 29506587),
  ('copper-ime-jsnw-cr08ab-ime', '2026-12-21', 29506587);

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

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
