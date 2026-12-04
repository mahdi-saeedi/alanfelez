-- +goose Up
-- Nine ribbed rebar products of the producer «روهینا» (A3, factory price, sizes 10 to 28), found in the client's rebar history file
-- (owner, 2026-12-04). The owner wants them HIDDEN for now (maybe added to the site later): the products and their series are inactive,
-- the rows and the price history (00125-00145) stay, staff can show them again in the admin. Names follow the other ribbed rebars of 00057.
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('iron-mkt-0910', 'میلگرد 10 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1530),
  ('iron-mkt-0911', 'میلگرد 12 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1531),
  ('iron-mkt-0912', 'میلگرد 14 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1532),
  ('iron-mkt-0913', 'میلگرد 16 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1533),
  ('iron-mkt-0914', 'میلگرد 18 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1534),
  ('iron-mkt-0915', 'میلگرد 20 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1535),
  ('iron-mkt-0916', 'میلگرد 22 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1536),
  ('iron-mkt-0917', 'میلگرد 25 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1537),
  ('iron-mkt-0918', 'میلگرد 28 روهینا آجدار A3 کارخانه', 'intermediate', 'میلگرد آجدار', 'free', false, 1538)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id, false
  FROM n
  JOIN market.metals m ON m.slug = 'iron'
  JOIN market.product_categories c ON c.slug = n.category
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT n.slug || '-' || n.market, p.id, mk.id, 'IRR', 'kg', n.is_base, n.sort, false
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = n.market
ON CONFLICT DO NOTHING;

-- +goose Down
-- Only rows that never got a price.
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN ('iron-mkt-0910', 'iron-mkt-0911', 'iron-mkt-0912', 'iron-mkt-0913', 'iron-mkt-0914', 'iron-mkt-0915', 'iron-mkt-0916', 'iron-mkt-0917', 'iron-mkt-0918')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('iron-mkt-0910', 'iron-mkt-0911', 'iron-mkt-0912', 'iron-mkt-0913', 'iron-mkt-0914', 'iron-mkt-0915', 'iron-mkt-0916', 'iron-mkt-0917', 'iron-mkt-0918')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
