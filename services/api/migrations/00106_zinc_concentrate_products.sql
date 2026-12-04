-- +goose Up
-- Zinc sulphide concentrate, 26 grades from 45 to 70 % (the client's Excel file «تاریخچه روی», 2026-12-04): new products in a new group of
-- the raw materials, sold in «بازار» in Rial per ton like every raw material (00059). Shaped like the zinc products of 00048.
-- Additive only (ON CONFLICT DO NOTHING); a row appears on the site once it has a price (the history comes next, 00107-00110).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, 'کنسانتره روی سولفیدی', 'Sulphide zinc concentrate', 3
FROM market.metals m
JOIN market.product_categories c ON c.slug = 'raw'
WHERE m.slug = 'zinc'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('zinc-sulfide-conc-45', 'کنسانتره روی سولفیدی ۴۵ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 352),
  ('zinc-sulfide-conc-46', 'کنسانتره روی سولفیدی ۴۶ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 353),
  ('zinc-sulfide-conc-47', 'کنسانتره روی سولفیدی ۴۷ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 354),
  ('zinc-sulfide-conc-48', 'کنسانتره روی سولفیدی ۴۸ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 355),
  ('zinc-sulfide-conc-49', 'کنسانتره روی سولفیدی ۴۹ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 356),
  ('zinc-sulfide-conc-50', 'کنسانتره روی سولفیدی ۵۰ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 357),
  ('zinc-sulfide-conc-51', 'کنسانتره روی سولفیدی ۵۱ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 358),
  ('zinc-sulfide-conc-52', 'کنسانتره روی سولفیدی ۵۲ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 359),
  ('zinc-sulfide-conc-53', 'کنسانتره روی سولفیدی ۵۳ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 360),
  ('zinc-sulfide-conc-54', 'کنسانتره روی سولفیدی ۵۴ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 361),
  ('zinc-sulfide-conc-55', 'کنسانتره روی سولفیدی ۵۵ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 362),
  ('zinc-sulfide-conc-56', 'کنسانتره روی سولفیدی ۵۶ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 363),
  ('zinc-sulfide-conc-57', 'کنسانتره روی سولفیدی ۵۷ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 364),
  ('zinc-sulfide-conc-58', 'کنسانتره روی سولفیدی ۵۸ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 365),
  ('zinc-sulfide-conc-59', 'کنسانتره روی سولفیدی ۵۹ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 366),
  ('zinc-sulfide-conc-60', 'کنسانتره روی سولفیدی ۶۰ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 367),
  ('zinc-sulfide-conc-61', 'کنسانتره روی سولفیدی ۶۱ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 368),
  ('zinc-sulfide-conc-62', 'کنسانتره روی سولفیدی ۶۲ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 369),
  ('zinc-sulfide-conc-63', 'کنسانتره روی سولفیدی ۶۳ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 370),
  ('zinc-sulfide-conc-64', 'کنسانتره روی سولفیدی ۶۴ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 371),
  ('zinc-sulfide-conc-65', 'کنسانتره روی سولفیدی ۶۵ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 372),
  ('zinc-sulfide-conc-66', 'کنسانتره روی سولفیدی ۶۶ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 373),
  ('zinc-sulfide-conc-67', 'کنسانتره روی سولفیدی ۶۷ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 374),
  ('zinc-sulfide-conc-68', 'کنسانتره روی سولفیدی ۶۸ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 375),
  ('zinc-sulfide-conc-69', 'کنسانتره روی سولفیدی ۶۹ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 376),
  ('zinc-sulfide-conc-70', 'کنسانتره روی سولفیدی ۷۰ درصد', 'raw', 'کنسانتره روی سولفیدی', 'free', false, 377)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'zinc'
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
WHERE s.product_id = p.id AND p.slug IN ('zinc-sulfide-conc-45', 'zinc-sulfide-conc-46', 'zinc-sulfide-conc-47', 'zinc-sulfide-conc-48', 'zinc-sulfide-conc-49', 'zinc-sulfide-conc-50', 'zinc-sulfide-conc-51', 'zinc-sulfide-conc-52', 'zinc-sulfide-conc-53', 'zinc-sulfide-conc-54', 'zinc-sulfide-conc-55', 'zinc-sulfide-conc-56', 'zinc-sulfide-conc-57', 'zinc-sulfide-conc-58', 'zinc-sulfide-conc-59', 'zinc-sulfide-conc-60', 'zinc-sulfide-conc-61', 'zinc-sulfide-conc-62', 'zinc-sulfide-conc-63', 'zinc-sulfide-conc-64', 'zinc-sulfide-conc-65', 'zinc-sulfide-conc-66', 'zinc-sulfide-conc-67', 'zinc-sulfide-conc-68', 'zinc-sulfide-conc-69', 'zinc-sulfide-conc-70')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('zinc-sulfide-conc-45', 'zinc-sulfide-conc-46', 'zinc-sulfide-conc-47', 'zinc-sulfide-conc-48', 'zinc-sulfide-conc-49', 'zinc-sulfide-conc-50', 'zinc-sulfide-conc-51', 'zinc-sulfide-conc-52', 'zinc-sulfide-conc-53', 'zinc-sulfide-conc-54', 'zinc-sulfide-conc-55', 'zinc-sulfide-conc-56', 'zinc-sulfide-conc-57', 'zinc-sulfide-conc-58', 'zinc-sulfide-conc-59', 'zinc-sulfide-conc-60', 'zinc-sulfide-conc-61', 'zinc-sulfide-conc-62', 'zinc-sulfide-conc-63', 'zinc-sulfide-conc-64', 'zinc-sulfide-conc-65', 'zinc-sulfide-conc-66', 'zinc-sulfide-conc-67', 'zinc-sulfide-conc-68', 'zinc-sulfide-conc-69', 'zinc-sulfide-conc-70')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'zinc' AND g.name_fa = 'کنسانتره روی سولفیدی'
  AND NOT EXISTS (SELECT 1 FROM market.products p WHERE p.group_id = g.id);
