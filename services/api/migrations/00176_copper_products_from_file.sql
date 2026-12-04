-- +goose Up
-- 65 copper intermediate products that the site did not have, from the client's price file copper_products_history_long_en.csv (owner, 2026-12-05):
-- 6 stranded cables and 6 sheets (thicknesses) of the lists of 00042/00044, and 53 pipes by brand (Mehr Asl, Bahner, Babak) with size, thickness and length
-- as the file names them. Groups «کابل مسی», «ورق مسی», «لوله مسی» of 00042/00044; sold in «بازار» (Rial per kg). History follows in 00177 onward.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('copper-pipe-f001', 'لوله مسی مهر اصل ضخامت 0.63 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 700),
  ('copper-pipe-f002', 'لوله مسی مهر اصل ضخامت 0.63 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 701),
  ('copper-pipe-f003', 'لوله مسی مهر اصل ضخامت 0.63 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 702),
  ('copper-pipe-f004', 'لوله مسی مهر اصل ضخامت 0.63 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 703),
  ('copper-pipe-f005', 'لوله مسی مهر اصل ضخامت 0.63 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 704),
  ('copper-pipe-f006', 'لوله مسی مهر اصل ضخامت 0.75 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 705),
  ('copper-pipe-f007', 'لوله مسی مهر اصل ضخامت 0.75 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 706),
  ('copper-pipe-f008', 'لوله مسی مهر اصل ضخامت 0.75 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 707),
  ('copper-pipe-f009', 'لوله مسی مهر اصل ضخامت 0.75 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 708),
  ('copper-pipe-f010', 'لوله مسی مهر اصل ضخامت 0.75 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 709),
  ('copper-pipe-f011', 'لوله مسی مهر اصل ضخامت 0.81 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 710),
  ('copper-pipe-f012', 'لوله مسی مهر اصل ضخامت 0.81 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 711),
  ('copper-pipe-f013', 'لوله مسی مهر اصل ضخامت 0.81 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 712),
  ('copper-pipe-f014', 'لوله مسی مهر اصل ضخامت 0.81 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 713),
  ('copper-pipe-f015', 'لوله مسی مهر اصل ضخامت 0.81 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 714),
  ('copper-pipe-f016', 'لوله مسی باهنر ضخامت 0.63 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 715),
  ('copper-pipe-f017', 'لوله مسی باهنر ضخامت 0.63 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 716),
  ('copper-pipe-f018', 'لوله مسی باهنر ضخامت 0.63 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 717),
  ('copper-pipe-f019', 'لوله مسی باهنر ضخامت 0.63 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 718),
  ('copper-pipe-f020', 'لوله مسی باهنر ضخامت 0.63 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 719),
  ('copper-pipe-f021', 'لوله مسی باهنر ضخامت 0.75 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 720),
  ('copper-pipe-f022', 'لوله مسی باهنر ضخامت 0.75 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 721),
  ('copper-pipe-f023', 'لوله مسی باهنر ضخامت 0.75 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 722),
  ('copper-pipe-f024', 'لوله مسی باهنر ضخامت 0.75 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 723),
  ('copper-pipe-f025', 'لوله مسی باهنر ضخامت 0.75 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 724),
  ('copper-pipe-f026', 'لوله مسی باهنر ضخامت 0.81 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 725),
  ('copper-pipe-f027', 'لوله مسی باهنر ضخامت 0.81 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 726),
  ('copper-pipe-f028', 'لوله مسی باهنر ضخامت 0.81 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 727),
  ('copper-pipe-f029', 'لوله مسی باهنر ضخامت 0.81 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 728),
  ('copper-pipe-f030', 'لوله مسی باهنر ضخامت 0.81 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 729),
  ('copper-pipe-f031', 'لوله مسی بابک ضخامت 0.63 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 730),
  ('copper-pipe-f032', 'لوله مسی بابک ضخامت 0.63 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 731),
  ('copper-pipe-f033', 'لوله مسی بابک ضخامت 0.63 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 732),
  ('copper-pipe-f034', 'لوله مسی بابک ضخامت 0.63 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 733),
  ('copper-pipe-f035', 'لوله مسی بابک ضخامت 0.63 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 734),
  ('copper-pipe-f036', 'لوله مسی بابک ضخامت 0.75 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 735),
  ('copper-pipe-f037', 'لوله مسی بابک ضخامت 0.75 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 736),
  ('copper-pipe-f038', 'لوله مسی بابک ضخامت 0.75 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 737),
  ('copper-pipe-f039', 'لوله مسی بابک ضخامت 0.75 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 738),
  ('copper-pipe-f040', 'لوله مسی بابک ضخامت 0.75 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 739),
  ('copper-pipe-f041', 'لوله مسی بابک ضخامت 0.81 size 1/2 15m', 'intermediate', 'لوله مسی', 'free', false, 740),
  ('copper-pipe-f042', 'لوله مسی بابک ضخامت 0.81 size 1/4 15m', 'intermediate', 'لوله مسی', 'free', false, 741),
  ('copper-pipe-f043', 'لوله مسی بابک ضخامت 0.81 size 3/4 15m', 'intermediate', 'لوله مسی', 'free', false, 742),
  ('copper-pipe-f044', 'لوله مسی بابک ضخامت 0.81 size 3/4 6m', 'intermediate', 'لوله مسی', 'free', false, 743),
  ('copper-pipe-f045', 'لوله مسی بابک ضخامت 0.81 size 3/8 15m', 'intermediate', 'لوله مسی', 'free', false, 744),
  ('copper-pipe-f046', 'لوله مسی بابک ضخامت 0.81 size 5/8 15m', 'intermediate', 'لوله مسی', 'free', false, 745),
  ('copper-pipe-f047', 'لوله مسی بابک ضخامت 0.9 size 3/8 6m', 'intermediate', 'لوله مسی', 'free', false, 746),
  ('copper-pipe-f048', 'لوله مسی بابک ضخامت 1 size 1/8 6m', 'intermediate', 'لوله مسی', 'free', false, 747),
  ('copper-pipe-f049', 'لوله مسی بابک ضخامت 1 size 5/8 6m', 'intermediate', 'لوله مسی', 'free', false, 748),
  ('copper-pipe-f050', 'لوله مسی بابک ضخامت 1 size 7/8 6m', 'intermediate', 'لوله مسی', 'free', false, 749),
  ('copper-pipe-f051', 'لوله مسی بابک ضخامت 1.5 size 5/8 6m', 'intermediate', 'لوله مسی', 'free', false, 750),
  ('copper-pipe-f052', 'لوله مسی بابک ضخامت 1.24 size 3/8 6m', 'intermediate', 'لوله مسی', 'free', false, 751),
  ('copper-pipe-f053', 'لوله مسی بابک ضخامت 2.02 size 5/8 6m', 'intermediate', 'لوله مسی', 'free', false, 752),
  ('copper-cable-3x25', 'کابل افشان 3*25', 'intermediate', 'کابل مسی', 'free', false, 753),
  ('copper-cable-3x35', 'کابل افشان 3*35', 'intermediate', 'کابل مسی', 'free', false, 754),
  ('copper-cable-4x10', 'کابل افشان 4*10', 'intermediate', 'کابل مسی', 'free', false, 755),
  ('copper-cable-4x16', 'کابل افشان 4*16', 'intermediate', 'کابل مسی', 'free', false, 756),
  ('copper-cable-4x25', 'کابل افشان 4*25', 'intermediate', 'کابل مسی', 'free', false, 757),
  ('copper-cable-4x35', 'کابل افشان 4*35', 'intermediate', 'کابل مسی', 'free', false, 758),
  ('copper-sheet-0p3-2000-660', 'ورق مسی با ضخامت 0.3 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 759),
  ('copper-sheet-0p4-2000-660', 'ورق مسی با ضخامت 0.4 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 760),
  ('copper-sheet-0p5-2000-660', 'ورق مسی با ضخامت 0.5 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 761),
  ('copper-sheet-0p8-2000-660', 'ورق مسی با ضخامت 0.8 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 762),
  ('copper-sheet-1p5-2000-660', 'ورق مسی با ضخامت 1.5 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 763),
  ('copper-sheet-8-2000-660', 'ورق مسی با ضخامت 8 و سایز 2000*660', 'intermediate', 'ورق مسی', 'free', false, 764)
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'copper'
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
WHERE s.product_id = p.id AND (p.slug LIKE 'copper-pipe-f%' OR p.slug IN ('copper-cable-3x25', 'copper-cable-3x35', 'copper-cable-4x10', 'copper-cable-4x16', 'copper-cable-4x25', 'copper-cable-4x35', 'copper-sheet-0p3-2000-660', 'copper-sheet-0p4-2000-660', 'copper-sheet-0p5-2000-660', 'copper-sheet-0p8-2000-660', 'copper-sheet-1p5-2000-660', 'copper-sheet-8-2000-660'))
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE (p.slug LIKE 'copper-pipe-f%' OR p.slug IN ('copper-cable-3x25', 'copper-cable-3x35', 'copper-cable-4x10', 'copper-cable-4x16', 'copper-cable-4x25', 'copper-cable-4x35', 'copper-sheet-0p3-2000-660', 'copper-sheet-0p4-2000-660', 'copper-sheet-0p5-2000-660', 'copper-sheet-0p8-2000-660', 'copper-sheet-1p5-2000-660', 'copper-sheet-8-2000-660'))
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
