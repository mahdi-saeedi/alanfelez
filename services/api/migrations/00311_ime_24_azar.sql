-- +goose Up
-- IME trades of 1405/09/24 (2026-12-15) from the owner's four exchange files (iron and steel, aluminium, copper, iron ore).
-- Same rule as 00304/00307: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg); rows with no trade are not used. 35 prices for 35 symbols. One symbol is new:
-- billet 6063-8 (ALSU-AB6063BD, South Aluminum Industries Complex), added to the billet box. A symbol that traded is shown again if it
-- was hidden. The owner wants the «prices updated» SMS for exchange loads (2026-12-15), so the latest prices are marked as changed now:
-- the IME SMS per metal goes out 15 minutes later, between 08:00 and 22:00 Tehran time (only symbols whose price differs from the
-- previous close count, the rule of 00099).
WITH n (slug, metal, name_fa, group_fa, sort) AS (VALUES
  ('aluminum-ime-alsu-ab6063bd', 'aluminum', 'بیلت 6063-8 (مجتمع صنایع آلومینیوم جنوب)', 'بیلت و مفتول بورس کالا', 456)),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, 'Billet 6063-8 (South Aluminum Industries Complex)', n.sort, g.id, true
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
  ('aluminum-ime-alsu-ab6063bb-ime', '2026-12-15', 8521101),
  ('aluminum-ime-alsu-ab6063bd-ime', '2026-12-15', 8521101),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-15', 7841467),
  ('aluminum-ime-iac-ab6063bc-ime', '2026-12-15', 8642831),
  ('aluminum-ime-spal-aps9u32-ime', '2026-12-15', 7100000),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-15', 30113424),
  ('copper-ime-znkm-cr018oo-ime', '2026-12-15', 31016827),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-15', 2286748),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-15', 1253640),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-15', 1343560),
  ('iron-ime-ant-ea009000-00-ime', '2026-12-15', 1182755),
  ('iron-ime-aws-cs21101-00-ime', '2026-12-15', 1948954),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-15', 2283572),
  ('iron-ime-drg-gs00101-00-ime', '2026-12-15', 2267691),
  ('iron-ime-dsc-gs00101-00-ime', '2026-12-15', 2191466),
  ('iron-ime-esc-mbeee03e-00-ime', '2026-12-15', 1131689),
  ('iron-ime-esc-mbeee03en-00-ime', '2026-12-15', 1107853),
  ('iron-ime-esc-mbeen03e-00-ime', '2026-12-15', 1131484),
  ('iron-ime-esc-mbene03e-00-ime', '2026-12-15', 1133194),
  ('iron-ime-esc-mbnee03e-00-ime', '2026-12-15', 1131898),
  ('iron-ime-fnt-ea005000-00-ime', '2026-12-15', 1121440),
  ('iron-ime-fnt-ea013000-00-ime', '2026-12-15', 1121440),
  ('iron-ime-fnt-ea015000-00-ime', '2026-12-15', 1121440),
  ('iron-ime-kabs-ea003000-00-ime', '2026-12-15', 1155516),
  ('iron-ime-ksfn-mbenn03e-00-ime', '2026-12-15', 1101999),
  ('iron-ime-lae-ea007000-00-ime', '2026-12-15', 1135501),
  ('iron-ime-lae-ea009000-00-ime', '2026-12-15', 1135501),
  ('iron-ime-nfk-ptfooo000-00-ime', '2026-12-15', 1158117),
  ('iron-ime-nimi-pell-00-ime', '2026-12-15', 216918),
  ('iron-ime-nmfc-ea005000-00-ime', '2026-12-15', 1110000),
  ('iron-ime-rak-gs00101-00-ime', '2026-12-15', 2195131),
  ('iron-ime-ssse-ea015000-00-ime', '2026-12-15', 1073000),
  ('iron-ime-wsc-mbeen03e-00-ime', '2026-12-15', 1055823),
  ('iron-ime-yas-ea013000-00-ime', '2026-12-15', 1208326),
  ('iron-ime-yas-ptfooo000-00-ime', '2026-12-15', 1198316);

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
