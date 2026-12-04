-- +goose Up
-- Nine more aluminium profile products in the group «پروفیل آلومینیوم» (owner, 2026-12-04, names from the client): «تبدیلی» (conversion)
-- and «استاندارد» profiles, white, plated, with label and so on. Sold in «بازار» like the other profiles of 00040 (Rial per kg in the
-- database, shown in Toman). Additive only (ON CONFLICT DO NOTHING); a row appears on the site once it has a price. The name «پروفیل
-- سفیداستاندارد» of the list is written with a space, like the last one («سفید استاندارد»).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('aluminum-profile-white-conv', 'پروفیل سفید تبدیلی', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 450),
  ('aluminum-profile-conv-screen', 'پروفیل تبدیلی توری خور', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 451),
  ('aluminum-profile-white-conv-in-paint', 'پروفیل سفید تبدیلی داخل رنگ', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 452),
  ('aluminum-profile-white-conv-label', 'پروفیل سفید تبدیلی لیبلدار', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 453),
  ('aluminum-profile-custom-conv', 'پروفیل اختصاصی تبدیلی', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 454),
  ('aluminum-profile-plated-conv', 'پروفیل آبکاری تبدیلی', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 455),
  ('aluminum-profile-white-std', 'پروفیل سفید استاندارد', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 456),
  ('aluminum-profile-plated-std', 'پروفیل آبکاری استاندارد', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 457),
  ('aluminum-profile-white-std-label', 'پروفیل سفید استاندارد لیبلدار', 'intermediate', 'پروفیل آلومینیوم', 'free', false, 458)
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
-- Only rows that never got a price (price points keep a series, and a series its product).
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN ('aluminum-profile-white-conv', 'aluminum-profile-conv-screen', 'aluminum-profile-white-conv-in-paint', 'aluminum-profile-white-conv-label', 'aluminum-profile-custom-conv', 'aluminum-profile-plated-conv', 'aluminum-profile-white-std', 'aluminum-profile-plated-std', 'aluminum-profile-white-std-label')
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ('aluminum-profile-white-conv', 'aluminum-profile-conv-screen', 'aluminum-profile-white-conv-in-paint', 'aluminum-profile-white-conv-label', 'aluminum-profile-custom-conv', 'aluminum-profile-plated-conv', 'aluminum-profile-white-std', 'aluminum-profile-plated-std', 'aluminum-profile-white-std-label')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
