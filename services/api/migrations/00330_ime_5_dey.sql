-- +goose Up
-- IME trades of 1405/10/05 (2026-12-26) from the owner's two exchange files (iron and steel, copper). Same rule as 00317/00318: the price of a symbol
-- and day is the weighted average of its priced contracts (sum of the trade values / sum of the volumes, Rial per kg), and when a symbol traded both at
-- its base price and above it, only the trades above the base count (7 symbols). 52 prices, all symbols already known. The latest
-- prices are marked as changed now, so the «prices updated» SMS for the IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('copper-ime-znkm-cr018oo-ime', '2026-12-26', 30394515),
  ('iron-ime-ags-mreeeea3b-00-ime', '2026-12-26', 1059773),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-26', 2286748),
  ('iron-ime-asc-mreeeea3b-00-ime', '2026-12-26', 1175492),
  ('iron-ime-atsc-mbnne03e-00-ime', '2026-12-26', 1068221),
  ('iron-ime-azf-mreeeea3b-00-ime', '2026-12-26', 1064336),
  ('iron-ime-bimc-hreeeea3b-00-ime', '2026-12-26', 1053301),
  ('iron-ime-bimc-mreeeea3b-00-ime', '2026-12-26', 1053301),
  ('iron-ime-bsrc-ea003000-00-ime', '2026-12-26', 1109203),
  ('iron-ime-bsrc-ea005000-00-ime', '2026-12-26', 1109203),
  ('iron-ime-bsrc-ea007000-00-ime', '2026-12-26', 1109203),
  ('iron-ime-bsrc-ea013000-00-ime', '2026-12-26', 1109203),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-26', 2281303),
  ('iron-ime-drg-gs00101-00-ime', '2026-12-26', 2219698),
  ('iron-ime-dsc-gs00101-00-ime', '2026-12-26', 2199407),
  ('iron-ime-esc-hrennna3b-00-ime', '2026-12-26', 1103052),
  ('iron-ime-esc-mbeee03e-00-ime', '2026-12-26', 1139118),
  ('iron-ime-esc-mbeee03en-00-ime', '2026-12-26', 1219967),
  ('iron-ime-esc-mbeen03e-00-ime', '2026-12-26', 1143108),
  ('iron-ime-esc-mbene03e-00-ime', '2026-12-26', 1143143),
  ('iron-ime-esc-mbnee03e-00-ime', '2026-12-26', 1139118),
  ('iron-ime-esc-mrnenna3b-00-ime', '2026-12-26', 1103130),
  ('iron-ime-esc-mrnnena3b-00-ime', '2026-12-26', 1103052),
  ('iron-ime-esc-mrnnnea3b-00-ime', '2026-12-26', 1103052),
  ('iron-ime-froj-mreeeea3b-00-ime', '2026-12-26', 1110233),
  ('iron-ime-fsic-ea005000-00-ime', '2026-12-26', 1097440),
  ('iron-ime-fsic-lrenna2b-00-ime', '2026-12-26', 1130574),
  ('iron-ime-haal-gs00101-00-ime', '2026-12-26', 2191466),
  ('iron-ime-hssc-lrnena3b-00-ime', '2026-12-26', 1080000),
  ('iron-ime-hssc-lrnnea3b-00-ime', '2026-12-26', 1080000),
  ('iron-ime-ksfn-mbenn03e-00-ime', '2026-12-26', 1117106),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-26', 1093094),
  ('iron-ime-nsic-lrnnea3b-00-ime', '2026-12-26', 1108895),
  ('iron-ime-psac-mrneeea3b-00-ime', '2026-12-26', 1049412),
  ('iron-ime-sjs-hreeeea3b-00-ime', '2026-12-26', 1241049),
  ('iron-ime-sjs-lrnnea3b-00-ime', '2026-12-26', 1169851),
  ('iron-ime-sjs-mreeeea3b-00-ime', '2026-12-26', 1236843),
  ('iron-ime-ssc-mreeeea3b-00-ime', '2026-12-26', 1187799),
  ('iron-ime-ssse-ea013000-00-ime', '2026-12-26', 1070000),
  ('iron-ime-ssse-ea015000-00-ime', '2026-12-26', 1070000),
  ('iron-ime-ssse-ea017000-00-ime', '2026-12-26', 1105190),
  ('iron-ime-ssse-pthooo000-00-ime', '2026-12-26', 1073750),
  ('iron-ime-ssse-ptiooo000-00-ime', '2026-12-26', 1065000),
  ('iron-ime-ssse-ptjooo000-00-ime', '2026-12-26', 1079000),
  ('iron-ime-stpa-hreeeea3b-00-ime', '2026-12-26', 1110233),
  ('iron-ime-stpa-mreeeea3b-00-ime', '2026-12-26', 1110233),
  ('iron-ime-wsc-mbenn03e-00-ime', '2026-12-26', 1064729),
  ('iron-ime-wsc-mbnen03e-00-ime', '2026-12-26', 1064729),
  ('iron-ime-yas-ea015000-00-ime', '2026-12-26', 1212960),
  ('iron-ime-ysc-mbnne03e-00-ime', '2026-12-26', 1090999),
  ('iron-ime-ysc-mreeeea3b-00-ime', '2026-12-26', 1103583),
  ('iron-ime-zysf-ptgooo000-00-ime', '2026-12-26', 1119306);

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

-- These four had not traded for long: their old price had only been saved again day after day, so the difference (+24% to
-- +171%) is not a one-day move. No change is shown for them and no «sharp move» SMS is sent about it.
UPDATE market.price_latest l SET prev_close_minor = NULL
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN ('iron-ime-haal-gs00101-00-ime', 'iron-ime-dsc-gs00101-00-ime',
  'iron-ime-bsrc-ea013000-00-ime', 'iron-ime-yas-ea015000-00-ime');

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
