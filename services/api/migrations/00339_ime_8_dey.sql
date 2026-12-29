-- +goose Up
-- IME trades of 1405/10/08 (2026-12-29) from the owner's four exchange files (steel, aluminium, copper, pellet). Same rule
-- as 00317/00318: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg), but when a symbol traded both at and above its base price only the trades above it
-- count (four Zob Ahan beams). 49 prices. The latest prices are marked as changed now, so the «prices updated» SMS for the
-- IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-29', 7214529),
  ('aluminum-ime-iac-ab6063bc-ime', '2026-12-29', 7885112),
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-29', 1120331),
  ('aluminum-ime-ialc-alox-ime', '2026-12-29', 1318037),
  ('aluminum-ime-spal-aps9u32-ime', '2026-12-29', 6800000),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-29', 30353975),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-29', 30353975),
  ('copper-ime-znkm-cr018oo-ime', '2026-12-29', 31264594),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-29', 2286748),
  ('iron-ime-ant-ea005000-00-ime', '2026-12-29', 1094912),
  ('iron-ime-ant-ea007000-00-ime', '2026-12-29', 1107679),
  ('iron-ime-ant-ea009000-00-ime', '2026-12-29', 1090598),
  ('iron-ime-atsc-mbeen03e-00-ime', '2026-12-29', 1107099),
  ('iron-ime-atsc-mbnne03e-00-ime', '2026-12-29', 1097099),
  ('iron-ime-bsrc-ea003000-00-ime', '2026-12-29', 1142479),
  ('iron-ime-bsrc-ea005000-00-ime', '2026-12-29', 1142479),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-29', 2286748),
  ('iron-ime-chmi-pell-00-ime', '2026-12-29', 217066),
  ('iron-ime-drg-gs00101-00-ime', '2026-12-29', 2202809),
  ('iron-ime-dsc-gs00101-00-ime', '2026-12-29', 2207347),
  ('iron-ime-esc-mbeee03e-00-ime', '2026-12-29', 1154885),
  ('iron-ime-esc-mbeee03en-00-ime', '2026-12-29', 1271911),
  ('iron-ime-esc-mbeen03e-00-ime', '2026-12-29', 1154870),
  ('iron-ime-esc-mbene03e-00-ime', '2026-12-29', 1154851),
  ('iron-ime-esc-mbnee03e-00-ime', '2026-12-29', 1155053),
  ('iron-ime-fpkc-ea005000-00-ime', '2026-12-29', 1067713),
  ('iron-ime-golg-pell-00-ime', '2026-12-29', 232210),
  ('iron-ime-haal-gs00101-00-ime', '2026-12-29', 2193411),
  ('iron-ime-jbc-ea009000-00-ime', '2026-12-29', 1064517),
  ('iron-ime-kabs-ea003000-00-ime', '2026-12-29', 1143267),
  ('iron-ime-kave-oaioc-00-ime', '2026-12-29', 153814),
  ('iron-ime-ksc-ssg09xroa-00-ime', '2026-12-29', 1066271),
  ('iron-ime-lae-ea015000-00-ime', '2026-12-29', 1123465),
  ('iron-ime-nfk-ptgooo000-00-ime', '2026-12-29', 1137004),
  ('iron-ime-nfst-ea007000-00-ime', '2026-12-29', 1100005),
  ('iron-ime-nmfc-ea005000-00-ime', '2026-12-29', 1109002),
  ('iron-ime-nsg-mbenn03e-00-ime', '2026-12-29', 1070023),
  ('iron-ime-psm-ptfooo000-00-ime', '2026-12-29', 1093099),
  ('iron-ime-psm-ptgooo000-00-ime', '2026-12-29', 1085727),
  ('iron-ime-rak-gs00101-00-ime', '2026-12-29', 2199089),
  ('iron-ime-rss-ea009000-00-ime', '2026-12-29', 1148181),
  ('iron-ime-snh-ptgooo000-00-ime', '2026-12-29', 1085727),
  ('iron-ime-sscb-ssg09xroa-00-ime', '2026-12-29', 1066271),
  ('iron-ime-ssse-ptiooo000-00-ime', '2026-12-29', 1100000),
  ('iron-ime-ssse-ptjooo000-00-ime', '2026-12-29', 1100000),
  ('iron-ime-yas-ea015000-00-ime', '2026-12-29', 1156714),
  ('iron-ime-yas-ptgooo000-00-ime', '2026-12-29', 1137004),
  ('iron-ime-ysc-mbnne03e-00-ime', '2026-12-29', 1088438),
  ('iron-ime-zbs-mbenn03e-00-ime', '2026-12-29', 1070023);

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

-- These had not traded for more than two weeks, so the price on the site before today is an old one (some saved again by
-- an upload). Comparing with it would show a change of up to 97 % and send the «sharp move» SMS: no change is shown.
UPDATE market.price_latest l SET prev_close_minor = NULL
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN (
  'iron-ime-ant-ea005000-00-ime',
  'iron-ime-ant-ea007000-00-ime',
  'iron-ime-atsc-mbeen03e-00-ime',
  'iron-ime-fpkc-ea005000-00-ime',
  'iron-ime-jbc-ea009000-00-ime',
  'iron-ime-kave-oaioc-00-ime',
  'iron-ime-lae-ea015000-00-ime',
  'iron-ime-nfk-ptgooo000-00-ime',
  'iron-ime-nfst-ea007000-00-ime',
  'iron-ime-nsg-mbenn03e-00-ime',
  'iron-ime-psm-ptfooo000-00-ime',
  'iron-ime-psm-ptgooo000-00-ime',
  'iron-ime-rss-ea009000-00-ime',
  'iron-ime-snh-ptgooo000-00-ime',
  'iron-ime-yas-ptgooo000-00-ime',
  'iron-ime-zbs-mbenn03e-00-ime');

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
