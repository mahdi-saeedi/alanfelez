-- +goose Up
-- 25 brass strips that the site did not have, from the client's price file brass_products_history_long_en.csv (owner, 2026-12-05): width*thickness like the
-- site's other strips of 00053 (the file writes thickness x width). Group «تسمه برنجی»; sold in «بازار» (Rial per kg). History follows in 00204 onward.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('brass-strip-40x5', 'تسمه برنجی 40*5', 'intermediate', 'تسمه برنجی', 'free', false, 560),
  ('brass-strip-40x30', 'تسمه برنجی 40*30', 'intermediate', 'تسمه برنجی', 'free', false, 561),
  ('brass-strip-60x5', 'تسمه برنجی 60*5', 'intermediate', 'تسمه برنجی', 'free', false, 562),
  ('brass-strip-60x10', 'تسمه برنجی 60*10', 'intermediate', 'تسمه برنجی', 'free', false, 563),
  ('brass-strip-60x30', 'تسمه برنجی 60*30', 'intermediate', 'تسمه برنجی', 'free', false, 564),
  ('brass-strip-60x40', 'تسمه برنجی 60*40', 'intermediate', 'تسمه برنجی', 'free', false, 565),
  ('brass-strip-70x10', 'تسمه برنجی 70*10', 'intermediate', 'تسمه برنجی', 'free', false, 566),
  ('brass-strip-70x20', 'تسمه برنجی 70*20', 'intermediate', 'تسمه برنجی', 'free', false, 567),
  ('brass-strip-70x30', 'تسمه برنجی 70*30', 'intermediate', 'تسمه برنجی', 'free', false, 568),
  ('brass-strip-70x40', 'تسمه برنجی 70*40', 'intermediate', 'تسمه برنجی', 'free', false, 569),
  ('brass-strip-80x10', 'تسمه برنجی 80*10', 'intermediate', 'تسمه برنجی', 'free', false, 570),
  ('brass-strip-80x20', 'تسمه برنجی 80*20', 'intermediate', 'تسمه برنجی', 'free', false, 571),
  ('brass-strip-80x30', 'تسمه برنجی 80*30', 'intermediate', 'تسمه برنجی', 'free', false, 572),
  ('brass-strip-80x40', 'تسمه برنجی 80*40', 'intermediate', 'تسمه برنجی', 'free', false, 573),
  ('brass-strip-80x50', 'تسمه برنجی 80*50', 'intermediate', 'تسمه برنجی', 'free', false, 574),
  ('brass-strip-100x30', 'تسمه برنجی 100*30', 'intermediate', 'تسمه برنجی', 'free', false, 575),
  ('brass-strip-100x40', 'تسمه برنجی 100*40', 'intermediate', 'تسمه برنجی', 'free', false, 576),
  ('brass-strip-100x50', 'تسمه برنجی 100*50', 'intermediate', 'تسمه برنجی', 'free', false, 577),
  ('brass-strip-10x5', 'تسمه برنجی 10*5', 'intermediate', 'تسمه برنجی', 'free', false, 578),
  ('brass-strip-20x5', 'تسمه برنجی 20*5', 'intermediate', 'تسمه برنجی', 'free', false, 579),
  ('brass-strip-30x5', 'تسمه برنجی 30*5', 'intermediate', 'تسمه برنجی', 'free', false, 580),
  ('brass-strip-120x10', 'تسمه برنجی 120*10', 'intermediate', 'تسمه برنجی', 'free', false, 581),
  ('brass-strip-120x20', 'تسمه برنجی 120*20', 'intermediate', 'تسمه برنجی', 'free', false, 582),
  ('brass-strip-120x30', 'تسمه برنجی 120*30', 'intermediate', 'تسمه برنجی', 'free', false, 583),
  ('brass-strip-120x40', 'تسمه برنجی 120*40', 'intermediate', 'تسمه برنجی', 'free', false, 584)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'brass'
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
WHERE s.product_id = p.id AND p.slug IN ('brass-strip-40x5', 'brass-strip-40x30', 'brass-strip-60x5', 'brass-strip-60x10', 'brass-strip-60x30', 'brass-strip-60x40', 'brass-strip-70x10', 'brass-strip-70x20', 'brass-strip-70x30', 'brass-strip-70x40', 'brass-strip-80x10', 'brass-strip-80x20', 'brass-strip-80x30', 'brass-strip-80x40', 'brass-strip-80x50', 'brass-strip-100x30', 'brass-strip-100x40', 'brass-strip-100x50', 'brass-strip-10x5', 'brass-strip-20x5', 'brass-strip-30x5', 'brass-strip-120x10', 'brass-strip-120x20', 'brass-strip-120x30', 'brass-strip-120x40')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('brass-strip-40x5', 'brass-strip-40x30', 'brass-strip-60x5', 'brass-strip-60x10', 'brass-strip-60x30', 'brass-strip-60x40', 'brass-strip-70x10', 'brass-strip-70x20', 'brass-strip-70x30', 'brass-strip-70x40', 'brass-strip-80x10', 'brass-strip-80x20', 'brass-strip-80x30', 'brass-strip-80x40', 'brass-strip-80x50', 'brass-strip-100x30', 'brass-strip-100x40', 'brass-strip-100x50', 'brass-strip-10x5', 'brass-strip-20x5', 'brass-strip-30x5', 'brass-strip-120x10', 'brass-strip-120x20', 'brass-strip-120x30', 'brass-strip-120x40')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
