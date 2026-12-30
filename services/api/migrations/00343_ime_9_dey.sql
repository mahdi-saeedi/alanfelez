-- +goose Up
-- IME trades of 1405/10/09 (2026-12-30) from the owner's three exchange files (steel, copper, aluminium). Same rule
-- as 00317/00318: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg), but when a symbol traded both at and above its base price only the trades above it
-- count (3 rebars). 58 prices. The latest prices are marked as changed now, so the «prices updated» SMS for the
-- IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-30', 1120331),
  ('aluminum-ime-spal-aps9u32-ime', '2026-12-30', 6800000),
  ('copper-ime-asf-cr08ab-000-ime', '2026-12-30', 30353975),
  ('copper-ime-cwd-cr018oo-ime', '2026-12-30', 30613975),
  ('copper-ime-jsnw-cr08ab-ime', '2026-12-30', 30353975),
  ('copper-ime-kzc-cr08ab-ime', '2026-12-30', 30353975),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-30', 30353975),
  ('iron-ime-aaim-lrnena2b-00-ime', '2026-12-30', 1094173),
  ('iron-ime-ags-mreeeea3b-00-ime', '2026-12-30', 1049259),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-30', 2286748),
  ('iron-ime-akst-mrnenna3b-00-ime', '2026-12-30', 1141801),
  ('iron-ime-asc-mreeeea3b-00-ime', '2026-12-30', 1226201),
  ('iron-ime-asc-mrnneea3b-00-ime', '2026-12-30', 1099869),
  ('iron-ime-aws-cs21101-00-ime', '2026-12-30', 2019922),
  ('iron-ime-azf-mreeeea3b-00-ime', '2026-12-30', 1062389),
  ('iron-ime-bimc-hreeeea3b-00-ime', '2026-12-30', 1053934),
  ('iron-ime-bimc-mreeeea3b-00-ime', '2026-12-30', 1055977),
  ('iron-ime-bmis-mreneea3b-00-ime', '2026-12-30', 1088028),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-30', 2286748),
  ('iron-ime-dts-mreeeea3b-00-ime', '2026-12-30', 1084803),
  ('iron-ime-esc-hrennna3b-00-ime', '2026-12-30', 1138474),
  ('iron-ime-esc-mrnenna3b-00-ime', '2026-12-30', 1144724),
  ('iron-ime-esc-mrnnena3b-00-ime', '2026-12-30', 1141724),
  ('iron-ime-esc-mrnnnea3b-00-ime', '2026-12-30', 1141224),
  ('iron-ime-faas-mreeeea3b-00-ime', '2026-12-30', 1049259),
  ('iron-ime-fakh-hs00000-00-ime', '2026-12-30', 1446001),
  ('iron-ime-fatc-hreenna3b-00-ime', '2026-12-30', 1081401),
  ('iron-ime-froj-mreeeea3b-00-ime', '2026-12-30', 1230000),
  ('iron-ime-fsic-lrenna2b-00-ime', '2026-12-30', 1163587),
  ('iron-ime-hgst-mreeeea3b-00-ime', '2026-12-30', 1049259),
  ('iron-ime-hssc-lrenna2b-00-ime', '2026-12-30', 1087714),
  ('iron-ime-hssc-lrnena3b-00-ime', '2026-12-30', 1060000),
  ('iron-ime-hssc-lrnnea3b-00-ime', '2026-12-30', 1060000),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-30', 1086507),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-30', 1443871),
  ('iron-ime-khs-hs00000-00-ime', '2026-12-30', 1432817),
  ('iron-ime-ksc-ssg09xroa-00-ime', '2026-12-30', 1086507),
  ('iron-ime-ksco-hreeeea3b-00-ime', '2026-12-30', 1144957),
  ('iron-ime-ksco-hreeeea3bn-00-ime', '2026-12-30', 1024225),
  ('iron-ime-ksco-mreeeea3b-00-ime', '2026-12-30', 1144508),
  ('iron-ime-ksco-mreeeea3bn-00-ime', '2026-12-30', 1024225),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-30', 1084724),
  ('iron-ime-ksrc-lrnnea3b-00-ime', '2026-12-30', 1090693),
  ('iron-ime-nsic-lrnnea3b-00-ime', '2026-12-30', 1097806),
  ('iron-ime-osc-hs00000-00-ime', '2026-12-30', 1578318),
  ('iron-ime-rak-gs00101-00-ime', '2026-12-30', 2199089),
  ('iron-ime-shs-hreenna3b-00-ime', '2026-12-30', 1069092),
  ('iron-ime-shs-mreeeea3b-00-ime', '2026-12-30', 1087409),
  ('iron-ime-sjs-hreeeea3b-00-ime', '2026-12-30', 1313754),
  ('iron-ime-sjs-lrnnea3b-00-ime', '2026-12-30', 1278092),
  ('iron-ime-sjs-mreeeea3b-00-ime', '2026-12-30', 1319814),
  ('iron-ime-sprm-lrnena2b-00-ime', '2026-12-30', 1114969),
  ('iron-ime-ssc-mreeeea3b-00-ime', '2026-12-30', 1225499),
  ('iron-ime-sscb-ssg09xroa-00-ime', '2026-12-30', 1086507),
  ('iron-ime-stpa-hreeeea3b-00-ime', '2026-12-30', 1121335),
  ('iron-ime-stpa-mreeeea3b-00-ime', '2026-12-30', 1121335),
  ('iron-ime-ysc-mreeeea3b-00-ime', '2026-12-30', 1094760),
  ('iron-ime-zbs-mreenna3b-00-ime', '2026-12-30', 1054938);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
-- after any price of the same day saved later than noon (a «save again at the current price» upload, see 00322), so the
-- trade price is the latest one
SELECT s.id, GREATEST((w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran',
         (SELECT max(q.observed_at) + interval '1 second' FROM market.price_points q
          WHERE q.series_id = s.id AND q.status = 'published'
            AND (q.observed_at AT TIME ZONE 'Asia/Tehran')::date = w.d::date)), w.price,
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

-- These had not traded for more than two weeks, so the price on the site before today is an old one. No change is shown
-- and no «sharp move» SMS is sent for it.
UPDATE market.price_latest l SET prev_close_minor = NULL
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN (
  'iron-ime-akst-mrnenna3b-00-ime',
  'iron-ime-faas-mreeeea3b-00-ime',
  'iron-ime-ksco-hreeeea3b-00-ime',
  'iron-ime-ksco-mreeeea3bn-00-ime');

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
