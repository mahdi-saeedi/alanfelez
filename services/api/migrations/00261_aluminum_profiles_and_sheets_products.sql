-- +goose Up
-- 4 aluminium products that the client's file aluminum_profiles_sheets_history.xlsx has and the site did not (owner, 2026-12-05): «پروفیل اختصاصی استاندارد», «توری پلیسه تبدیلی»,
-- and the sheets «ورق سفید» / «ورق آبکاری» (group «ورق آلومینیوم»). Names as in the file, sold in «بازار» (Rial per kg). History follows in 00262-00263.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('aluminum-profile-custom-std', 'پروفیل اختصاصی استاندارد', 'intermediate', NULL, 'free', false, 1300),
  ('aluminum-mesh-burr-conv', 'توری پلیسه تبدیلی', 'intermediate', NULL, 'free', false, 1301),
  ('aluminum-sheet-white', 'ورق سفید', 'intermediate', 'ورق آلومینیوم', 'free', false, 1302),
  ('aluminum-sheet-plated', 'ورق آبکاری', 'intermediate', 'ورق آلومینیوم', 'free', false, 1303)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'aluminum'
  JOIN market.product_categories c ON c.slug = n.category
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort)
SELECT n.slug || '-' || n.market, p.id, mk.id, 'IRR', 'kg', n.is_base, n.sort
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = n.market
ON CONFLICT DO NOTHING;

-- +goose Down
-- Only rows that never got a price.
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN ('aluminum-profile-custom-std', 'aluminum-mesh-burr-conv', 'aluminum-sheet-white', 'aluminum-sheet-plated')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('aluminum-profile-custom-std', 'aluminum-mesh-burr-conv', 'aluminum-sheet-white', 'aluminum-sheet-plated')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
