-- +goose Up
-- IME trades of 1405/09/25 (2026-12-16) from the owner's three exchange files (iron and steel, copper, iron ore; no aluminium traded).
-- Same rule as 00304/00307/00311: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg); rows with no trade are not used. 48 prices for 48 symbols. One symbol is new:
-- short-length rebar A3-12 (NSIC-LRNNEA3BN, Negin Ardakan Steel), added to the rebar box. A symbol that traded is shown again if it was
-- hidden. As in 00311 the latest prices are marked as changed now, so the «prices updated» SMS for the IME goes out 15 minutes later,
-- between 08:00 and 22:00 Tehran time (only symbols whose price differs from the previous close count, the rule of 00099).
WITH n (slug, metal, name_fa, name_en, group_fa, sort) AS (VALUES
  ('iron-ime-nsic-lrnnea3bn-00', 'iron', 'میلگرد طول کوتاه A3-12 (صنایع فولاد نگین اردکان)', 'Rebar Short Length A3-12 (Negin Ardakan Steel Industries)', 'میلگرد بورس کالا', 402)),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.name_en, n.sort, g.id, true
  FROM n
  JOIN market.metals m ON m.slug = n.metal
  JOIN market.product_categories c ON c.slug = 'intermediate'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT n.slug || '-ime', p.id, mk.id, 'IRR', 'kg', true, n.sort, true
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('copper-ime-asf-cr08ab-000-ime', '2026-12-16', 30113424),
  ('copper-ime-cwd-cr018oo-ime', '2026-12-16', 30375254),
  ('copper-ime-kzc-cr08ab-ime', '2026-12-16', 30113424),
  ('iron-ime-aaim-lrnena2b-00-ime', '2026-12-16', 1128013),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-16', 2286748),
  ('iron-ime-asc-mreeeea3b-00-ime', '2026-12-16', 1155319),
  ('iron-ime-bmis-mreneea3b-00-ime', '2026-12-16', 1128013),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-16', 2283572),
  ('iron-ime-dts-mreeeea3b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-esc-hrennna3b-00-ime', '2026-12-16', 1112683),
  ('iron-ime-esc-mrnenna3b-00-ime', '2026-12-16', 1112683),
  ('iron-ime-esc-mrnnena3b-00-ime', '2026-12-16', 1112683),
  ('iron-ime-esc-mrnnnea3b-00-ime', '2026-12-16', 1112683),
  ('iron-ime-esme-hs00000-00-ime', '2026-12-16', 1350363),
  ('iron-ime-fakh-hs00000-00-ime', '2026-12-16', 1423892),
  ('iron-ime-fakh-mreenea3b-00-ime', '2026-12-16', 1043412),
  ('iron-ime-fatc-hreenna3b-00-ime', '2026-12-16', 1103470),
  ('iron-ime-froj-mreeeea3b-00-ime', '2026-12-16', 1120451),
  ('iron-ime-fsic-lrenna2b-00-ime', '2026-12-16', 1151461),
  ('iron-ime-golg-pell-00-ime', '2026-12-16', 233041),
  ('iron-ime-hssc-lrenna2b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-hssc-lrnena3b-00-ime', '2026-12-16', 1080000),
  ('iron-ime-hssc-lrnnea3b-00-ime', '2026-12-16', 1080000),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-16', 1069895),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-16', 1420988),
  ('iron-ime-khs-hs00000-00-ime', '2026-12-16', 1410910),
  ('iron-ime-ksco-hreeeea3bn-00-ime', '2026-12-16', 1152497),
  ('iron-ime-ksco-mreeeea3b-00-ime', '2026-12-16', 1097108),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-16', 1081334),
  ('iron-ime-ksrc-lrnnea3b-00-ime', '2026-12-16', 1117329),
  ('iron-ime-nimi-pell-00-ime', '2026-12-16', 216918),
  ('iron-ime-nsic-lrnnea3b-00-ime', '2026-12-16', 1128013),
  ('iron-ime-nsic-lrnnea3bn-00-ime', '2026-12-16', 946504),
  ('iron-ime-osc-hs00000-00-ime', '2026-12-16', 1532810),
  ('iron-ime-shs-hreenna3b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-shs-mreeeea3b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-sjs-hreeeea3b-00-ime', '2026-12-16', 1275448),
  ('iron-ime-sjs-lrnnea3b-00-ime', '2026-12-16', 1185277),
  ('iron-ime-sjs-mreeeea3b-00-ime', '2026-12-16', 1315785),
  ('iron-ime-smc-mrneeea3b-00-ime', '2026-12-16', 1081401),
  ('iron-ime-snmy-mreeeea3b-00-ime', '2026-12-16', 1073533),
  ('iron-ime-sprm-lrnena2b-00-ime', '2026-12-16', 1092210),
  ('iron-ime-ssc-mreeeea3b-00-ime', '2026-12-16', 1223991),
  ('iron-ime-sscb-ssg09xroa-00-ime', '2026-12-16', 1069895),
  ('iron-ime-stpa-hreeeea3b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-stpa-mreeeea3b-00-ime', '2026-12-16', 1122315),
  ('iron-ime-ysc-mreeeea3b-00-ime', '2026-12-16', 1091337),
  ('iron-ime-zbs-mreenna3b-00-ime', '2026-12-16', 1093190);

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
