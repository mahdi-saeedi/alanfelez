-- +goose Up
-- Lead sulphide concentrate, 26 grades from 45 to 70 % (the client's Excel file «تاریخچه مواد معدنی سرب», 2026-12-04): new products in a new group of
-- the raw materials (the oxide concentrate already exists, 00051), sold in «بازار» in Rial per ton like every raw material (00059).
-- Additive only (ON CONFLICT DO NOTHING); a row appears on the site once it has a price (the history comes next, 00112-00116).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, 'کنسانتره سرب سولفیدی', 'Sulphide lead concentrate', 4
FROM market.metals m
JOIN market.product_categories c ON c.slug = 'raw'
WHERE m.slug = 'lead'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('lead-sulfide-conc-45', 'کنسانتره سرب سولفیدی ۴۵ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 362),
  ('lead-sulfide-conc-46', 'کنسانتره سرب سولفیدی ۴۶ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 363),
  ('lead-sulfide-conc-47', 'کنسانتره سرب سولفیدی ۴۷ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 364),
  ('lead-sulfide-conc-48', 'کنسانتره سرب سولفیدی ۴۸ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 365),
  ('lead-sulfide-conc-49', 'کنسانتره سرب سولفیدی ۴۹ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 366),
  ('lead-sulfide-conc-50', 'کنسانتره سرب سولفیدی ۵۰ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 367),
  ('lead-sulfide-conc-51', 'کنسانتره سرب سولفیدی ۵۱ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 368),
  ('lead-sulfide-conc-52', 'کنسانتره سرب سولفیدی ۵۲ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 369),
  ('lead-sulfide-conc-53', 'کنسانتره سرب سولفیدی ۵۳ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 370),
  ('lead-sulfide-conc-54', 'کنسانتره سرب سولفیدی ۵۴ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 371),
  ('lead-sulfide-conc-55', 'کنسانتره سرب سولفیدی ۵۵ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 372),
  ('lead-sulfide-conc-56', 'کنسانتره سرب سولفیدی ۵۶ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 373),
  ('lead-sulfide-conc-57', 'کنسانتره سرب سولفیدی ۵۷ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 374),
  ('lead-sulfide-conc-58', 'کنسانتره سرب سولفیدی ۵۸ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 375),
  ('lead-sulfide-conc-59', 'کنسانتره سرب سولفیدی ۵۹ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 376),
  ('lead-sulfide-conc-60', 'کنسانتره سرب سولفیدی ۶۰ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 377),
  ('lead-sulfide-conc-61', 'کنسانتره سرب سولفیدی ۶۱ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 378),
  ('lead-sulfide-conc-62', 'کنسانتره سرب سولفیدی ۶۲ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 379),
  ('lead-sulfide-conc-63', 'کنسانتره سرب سولفیدی ۶۳ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 380),
  ('lead-sulfide-conc-64', 'کنسانتره سرب سولفیدی ۶۴ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 381),
  ('lead-sulfide-conc-65', 'کنسانتره سرب سولفیدی ۶۵ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 382),
  ('lead-sulfide-conc-66', 'کنسانتره سرب سولفیدی ۶۶ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 383),
  ('lead-sulfide-conc-67', 'کنسانتره سرب سولفیدی ۶۷ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 384),
  ('lead-sulfide-conc-68', 'کنسانتره سرب سولفیدی ۶۸ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 385),
  ('lead-sulfide-conc-69', 'کنسانتره سرب سولفیدی ۶۹ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 386),
  ('lead-sulfide-conc-70', 'کنسانتره سرب سولفیدی ۷۰ درصد', 'raw', 'کنسانتره سرب سولفیدی', 'free', false, 387)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'lead'
  JOIN market.product_categories c ON c.slug = n.category
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort)
SELECT n.slug || '-' || n.market, p.id, mk.id, 'IRR', 'ton', n.is_base, n.sort
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = n.market
ON CONFLICT DO NOTHING;

-- +goose Down
-- Only rows that never got a price (price points keep a series, and a series its product).
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN ('lead-sulfide-conc-45', 'lead-sulfide-conc-46', 'lead-sulfide-conc-47', 'lead-sulfide-conc-48', 'lead-sulfide-conc-49', 'lead-sulfide-conc-50', 'lead-sulfide-conc-51', 'lead-sulfide-conc-52', 'lead-sulfide-conc-53', 'lead-sulfide-conc-54', 'lead-sulfide-conc-55', 'lead-sulfide-conc-56', 'lead-sulfide-conc-57', 'lead-sulfide-conc-58', 'lead-sulfide-conc-59', 'lead-sulfide-conc-60', 'lead-sulfide-conc-61', 'lead-sulfide-conc-62', 'lead-sulfide-conc-63', 'lead-sulfide-conc-64', 'lead-sulfide-conc-65', 'lead-sulfide-conc-66', 'lead-sulfide-conc-67', 'lead-sulfide-conc-68', 'lead-sulfide-conc-69', 'lead-sulfide-conc-70')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('lead-sulfide-conc-45', 'lead-sulfide-conc-46', 'lead-sulfide-conc-47', 'lead-sulfide-conc-48', 'lead-sulfide-conc-49', 'lead-sulfide-conc-50', 'lead-sulfide-conc-51', 'lead-sulfide-conc-52', 'lead-sulfide-conc-53', 'lead-sulfide-conc-54', 'lead-sulfide-conc-55', 'lead-sulfide-conc-56', 'lead-sulfide-conc-57', 'lead-sulfide-conc-58', 'lead-sulfide-conc-59', 'lead-sulfide-conc-60', 'lead-sulfide-conc-61', 'lead-sulfide-conc-62', 'lead-sulfide-conc-63', 'lead-sulfide-conc-64', 'lead-sulfide-conc-65', 'lead-sulfide-conc-66', 'lead-sulfide-conc-67', 'lead-sulfide-conc-68', 'lead-sulfide-conc-69', 'lead-sulfide-conc-70')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'lead' AND g.name_fa = 'کنسانتره سرب سولفیدی'
  AND NOT EXISTS (SELECT 1 FROM market.products p WHERE p.group_id = g.id);
