-- +goose Up
-- «ورق گالوانیزه» by factory, as the client's file galvanized_zinc_history.xlsx has it (owner, 2026-12-05): four groups (Shahr-e Kord, Kashan, Haft Almas, Shahriyar Tabriz)
-- and the 69 products of the file in them, names as in the file, sold in «بازار» (Rial per kg). Their history follows in 00193 onward.
-- The 22 brandless galvanized sheets of 00048 never had a price: they are hidden (rows stay) and their group «ورق گالوانیزه» is deleted (products stay ungrouped).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, g.name_fa, g.name_en, g.sort
FROM market.metals m JOIN market.product_categories c ON c.slug = 'intermediate',
     (VALUES
       ('ورق گالوانیزه شهرکرد', 'Galvanised sheet Shahr-e Kord', 11),
       ('ورق گالوانیزه کاشان', 'Galvanised sheet Kashan', 12),
       ('ورق گالوانیزه هفت الماس', 'Galvanised sheet Haft Almas', 13),
       ('ورق گالوانیزه شهریار تبریز', 'Galvanised sheet Shahriyar Tabriz', 14)) AS g (name_fa, name_en, sort)
WHERE m.slug = 'zinc'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('zinc-galv-shahriyar-2-1250', 'ورق گالوانیزه شهریار تبریز ضخامت 2mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 800),
  ('zinc-galv-shahriyar-2-1000', 'ورق گالوانیزه شهریار تبریز ضخامت 2mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 801),
  ('zinc-galv-shahriyar-2p5-1250', 'ورق گالوانیزه شهریار تبریز ضخامت 2.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 802),
  ('zinc-galv-shahriyar-2p5-1000', 'ورق گالوانیزه شهریار تبریز ضخامت 2.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 803),
  ('zinc-galv-shahriyar-3-1250', 'ورق گالوانیزه شهریار تبریز ضخامت 3mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 804),
  ('zinc-galv-shahriyar-3-1000', 'ورق گالوانیزه شهریار تبریز ضخامت 3mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهریار تبریز', 'free', false, 805),
  ('zinc-galv-shahrekord-0p4-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.4mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 806),
  ('zinc-galv-shahrekord-0p5-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 807),
  ('zinc-galv-shahrekord-0p5-1250', 'ورق گالوانیزه شهرکرد ضخامت 0.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 808),
  ('zinc-galv-shahrekord-0p6-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.6mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 809),
  ('zinc-galv-shahrekord-0p6-1250', 'ورق گالوانیزه شهرکرد ضخامت 0.6mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 810),
  ('zinc-galv-shahrekord-0p7-1250', 'ورق گالوانیزه شهرکرد ضخامت 0.7mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 811),
  ('zinc-galv-shahrekord-0p7-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.7mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 812),
  ('zinc-galv-shahrekord-0p8-1250', 'ورق گالوانیزه شهرکرد ضخامت 0.8mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 813),
  ('zinc-galv-shahrekord-0p8-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.8mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 814),
  ('zinc-galv-shahrekord-0p9-1000', 'ورق گالوانیزه شهرکرد ضخامت 0.9mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 815),
  ('zinc-galv-shahrekord-0p9-1250', 'ورق گالوانیزه شهرکرد ضخامت 0.9mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 816),
  ('zinc-galv-shahrekord-1-1250', 'ورق گالوانیزه شهرکرد ضخامت 1mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 817),
  ('zinc-galv-shahrekord-1-1000', 'ورق گالوانیزه شهرکرد ضخامت 1mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 818),
  ('zinc-galv-shahrekord-1p25-1250', 'ورق گالوانیزه شهرکرد ضخامت 1.25mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 819),
  ('zinc-galv-shahrekord-1p25-1000', 'ورق گالوانیزه شهرکرد ضخامت 1.25mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 820),
  ('zinc-galv-shahrekord-1p5-1250', 'ورق گالوانیزه شهرکرد ضخامت 1.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 821),
  ('zinc-galv-shahrekord-1p5-1000', 'ورق گالوانیزه شهرکرد ضخامت 1.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 822),
  ('zinc-galv-shahrekord-2-1250', 'ورق گالوانیزه شهرکرد ضخامت 2mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 823),
  ('zinc-galv-shahrekord-2-1000', 'ورق گالوانیزه شهرکرد ضخامت 2mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه شهرکرد', 'free', false, 824),
  ('zinc-galv-kashan-0p3-1000', 'ورق گالوانیزه کاشان ضخامت 0.3mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 825),
  ('zinc-galv-kashan-0p4-1000', 'ورق گالوانیزه کاشان ضخامت 0.4mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 826),
  ('zinc-galv-kashan-0p4-1250', 'ورق گالوانیزه کاشان ضخامت 0.4mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 827),
  ('zinc-galv-kashan-0p45-1000', 'ورق گالوانیزه کاشان ضخامت 0.45mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 828),
  ('zinc-galv-kashan-0p45-1250', 'ورق گالوانیزه کاشان ضخامت 0.45mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 829),
  ('zinc-galv-kashan-0p5-1250', 'ورق گالوانیزه کاشان ضخامت 0.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 830),
  ('zinc-galv-kashan-0p5-1000', 'ورق گالوانیزه کاشان ضخامت 0.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 831),
  ('zinc-galv-kashan-0p55-1000', 'ورق گالوانیزه کاشان ضخامت 0.55mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 832),
  ('zinc-galv-kashan-0p55-1250', 'ورق گالوانیزه کاشان ضخامت 0.55mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 833),
  ('zinc-galv-kashan-0p6-1250', 'ورق گالوانیزه کاشان ضخامت 0.6mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 834),
  ('zinc-galv-kashan-0p6-1000', 'ورق گالوانیزه کاشان ضخامت 0.6mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 835),
  ('zinc-galv-kashan-0p7-1000', 'ورق گالوانیزه کاشان ضخامت 0.7mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 836),
  ('zinc-galv-kashan-0p7-1250', 'ورق گالوانیزه کاشان ضخامت 0.7mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 837),
  ('zinc-galv-kashan-0p8-1250', 'ورق گالوانیزه کاشان ضخامت 0.8mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 838),
  ('zinc-galv-kashan-0p8-1000', 'ورق گالوانیزه کاشان ضخامت 0.8mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 839),
  ('zinc-galv-kashan-0p9-1250', 'ورق گالوانیزه کاشان ضخامت 0.9mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 840),
  ('zinc-galv-kashan-0p9-1000', 'ورق گالوانیزه کاشان ضخامت 0.9mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 841),
  ('zinc-galv-kashan-1-1250', 'ورق گالوانیزه کاشان ضخامت 1mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 842),
  ('zinc-galv-kashan-1-1000', 'ورق گالوانیزه کاشان ضخامت 1mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 843),
  ('zinc-galv-kashan-1p25-1250', 'ورق گالوانیزه کاشان ضخامت 1.25mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 844),
  ('zinc-galv-kashan-1p25-1000', 'ورق گالوانیزه کاشان ضخامت 1.25mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 845),
  ('zinc-galv-kashan-1p5-1000', 'ورق گالوانیزه کاشان ضخامت 1.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه کاشان', 'free', false, 846),
  ('zinc-galv-haftalmas-0p4-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.4mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 847),
  ('zinc-galv-haftalmas-0p4-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.4mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 848),
  ('zinc-galv-haftalmas-0p5-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 849),
  ('zinc-galv-haftalmas-0p5-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 850),
  ('zinc-galv-haftalmas-0p6-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.6mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 851),
  ('zinc-galv-haftalmas-0p6-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.6mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 852),
  ('zinc-galv-haftalmas-0p7-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.7mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 853),
  ('zinc-galv-haftalmas-0p7-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.7mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 854),
  ('zinc-galv-haftalmas-0p8-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.8mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 855),
  ('zinc-galv-haftalmas-0p8-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.8mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 856),
  ('zinc-galv-haftalmas-0p9-1250', 'ورق گالوانیزه هفت الماس ضخامت 0.9mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 857),
  ('zinc-galv-haftalmas-0p9-1000', 'ورق گالوانیزه هفت الماس ضخامت 0.9mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 858),
  ('zinc-galv-haftalmas-1-1000', 'ورق گالوانیزه هفت الماس ضخامت 1mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 859),
  ('zinc-galv-haftalmas-1-1250', 'ورق گالوانیزه هفت الماس ضخامت 1mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 860),
  ('zinc-galv-haftalmas-1p25-1250', 'ورق گالوانیزه هفت الماس ضخامت 1.25mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 861),
  ('zinc-galv-haftalmas-1p25-1000', 'ورق گالوانیزه هفت الماس ضخامت 1.25mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 862),
  ('zinc-galv-haftalmas-1p5-1000', 'ورق گالوانیزه هفت الماس ضخامت 1.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 863),
  ('zinc-galv-haftalmas-1p5-1250', 'ورق گالوانیزه هفت الماس ضخامت 1.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 864),
  ('zinc-galv-haftalmas-2-1250', 'ورق گالوانیزه هفت الماس ضخامت 2mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 865),
  ('zinc-galv-haftalmas-2-1000', 'ورق گالوانیزه هفت الماس ضخامت 2mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 866),
  ('zinc-galv-haftalmas-2p5-1250', 'ورق گالوانیزه هفت الماس ضخامت 2.5mm عرض 1250mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 867),
  ('zinc-galv-haftalmas-2p5-1000', 'ورق گالوانیزه هفت الماس ضخامت 2.5mm عرض 1000mm بنگاه تهران', 'intermediate', 'ورق گالوانیزه هفت الماس', 'free', false, 868)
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
SELECT n.slug || '-' || n.market, p.id, mk.id, 'IRR', 'kg', n.is_base, n.sort
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = n.market
ON CONFLICT DO NOTHING;

UPDATE market.products SET active = false, updated_at = now() WHERE slug LIKE 'zinc-galv-sheet-%';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug LIKE 'zinc-galv-sheet-%';
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'zinc' AND g.name_fa = 'ورق گالوانیزه';

-- +goose Down
-- Only rows that never got a price (the old hidden products stay hidden).
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug LIKE 'zinc-galv-%' AND p.slug NOT LIKE 'zinc-galv-sheet-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug LIKE 'zinc-galv-%' AND p.slug NOT LIKE 'zinc-galv-sheet-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
