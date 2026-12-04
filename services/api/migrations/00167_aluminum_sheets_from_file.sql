-- +goose Up
-- 69 aluminium sheets that the site did not have, from the client's price file (owner, 2026-12-04: in the sheets the file is the reference):
-- Nord Arak, Pars Aluminum and Pars Aluman Kar sheets by thickness and size, and a few special sheets (wood pattern, anodized, embossed, ribbed).
-- Names as in the file; group «ورق آلومینیوم» like the other sheets of 00040; sold in «بازار» (Rial per kg). Their history follows in 00168 onward.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
  ('aluminum-sheet-f001', 'ورق آلومینیوم طرح چوب با آلیاژ 1200', 'intermediate', 'ورق آلومینیوم', 'free', false, 470),
  ('aluminum-sheet-f002', 'ورق آلومینیوم آنادایز با آلیاژ 1200 در ابعاد استاندارد', 'intermediate', 'ورق آلومینیوم', 'free', false, 471),
  ('aluminum-sheet-f003', 'ورق آلومینیوم امباس با آلیاژ 1050 ابعاد 1 در 2 متر', 'intermediate', 'ورق آلومینیوم', 'free', false, 472),
  ('aluminum-sheet-f004', 'ورق آلومینیوم امباس با آلیاژ 3105 و ابعاد استاندارد', 'intermediate', 'ورق آلومینیوم', 'free', false, 473),
  ('aluminum-sheet-f005', 'ورق آلومینیوم آجدار آلیاژ 3105 با ابعاد استاندارد', 'intermediate', 'ورق آلومینیوم', 'free', false, 474),
  ('aluminum-sheet-f006', 'ورق آلومینیوم نورد اراک 3105 0.3mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 475),
  ('aluminum-sheet-f007', 'ورق آلومینیوم نورد اراک 3105 0.3mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 476),
  ('aluminum-sheet-f008', 'ورق آلومینیوم نورد اراک 3105 0.3mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 477),
  ('aluminum-sheet-f009', 'ورق آلومینیوم نورد اراک 3105 0.4mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 478),
  ('aluminum-sheet-f010', 'ورق آلومینیوم نورد اراک 3105 0.4mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 479),
  ('aluminum-sheet-f011', 'ورق آلومینیوم نورد اراک 3105 0.4mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 480),
  ('aluminum-sheet-f012', 'ورق آلومینیوم نورد اراک 3105 0.5mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 481),
  ('aluminum-sheet-f013', 'ورق آلومینیوم نورد اراک 3105 0.5mm رول عرض 1250', 'intermediate', 'ورق آلومینیوم', 'free', false, 482),
  ('aluminum-sheet-f014', 'ورق آلومینیوم نورد اراک 3105 0.5mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 483),
  ('aluminum-sheet-f015', 'ورق آلومینیوم نورد اراک 3105 0.5mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 484),
  ('aluminum-sheet-f016', 'ورق آلومینیوم نورد اراک 3105 0.6mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 485),
  ('aluminum-sheet-f017', 'ورق آلومینیوم نورد اراک 3105 0.6mm رول عرض 1200', 'intermediate', 'ورق آلومینیوم', 'free', false, 486),
  ('aluminum-sheet-f018', 'ورق آلومینیوم نورد اراک 3105 0.6mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 487),
  ('aluminum-sheet-f019', 'ورق آلومینیوم نورد اراک 3105 0.6mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 488),
  ('aluminum-sheet-f020', 'ورق آلومینیوم نورد اراک 3105 0.7mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 489),
  ('aluminum-sheet-f021', 'ورق آلومینیوم نورد اراک 3105 0.7mm رول عرض 1250', 'intermediate', 'ورق آلومینیوم', 'free', false, 490),
  ('aluminum-sheet-f022', 'ورق آلومینیوم نورد اراک 3105 0.7mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 491),
  ('aluminum-sheet-f023', 'ورق آلومینیوم نورد اراک 3105 0.7mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 492),
  ('aluminum-sheet-f024', 'ورق آلومینیوم نورد اراک 3105 0.8mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 493),
  ('aluminum-sheet-f025', 'ورق آلومینیوم نورد اراک 3105 0.8mm رول عرض 1250', 'intermediate', 'ورق آلومینیوم', 'free', false, 494),
  ('aluminum-sheet-f026', 'ورق آلومینیوم نورد اراک 3105 0.8mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 495),
  ('aluminum-sheet-f027', 'ورق آلومینیوم نورد اراک 3105 0.8mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 496),
  ('aluminum-sheet-f028', 'ورق آلومینیوم نورد اراک 3105 1mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 497),
  ('aluminum-sheet-f029', 'ورق آلومینیوم نورد اراک 3105 1mm رول عرض 1250', 'intermediate', 'ورق آلومینیوم', 'free', false, 498),
  ('aluminum-sheet-f030', 'ورق آلومینیوم نورد اراک 3105 1mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 499),
  ('aluminum-sheet-f031', 'ورق آلومینیوم نورد اراک 3105 1mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 500),
  ('aluminum-sheet-f032', 'ورق آلومینیوم نورد اراک 3105 1.25mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 501),
  ('aluminum-sheet-f033', 'ورق آلومینیوم نورد اراک 3105 1.25mm رول عرض 1250', 'intermediate', 'ورق آلومینیوم', 'free', false, 502),
  ('aluminum-sheet-f034', 'ورق آلومینیوم نورد اراک 3105 1.25mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 503),
  ('aluminum-sheet-f035', 'ورق آلومینیوم نورد اراک 3105 1.25mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 504),
  ('aluminum-sheet-f036', 'ورق آلومینیوم نورد اراک 3105 1.5mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 505),
  ('aluminum-sheet-f037', 'ورق آلومینیوم نورد اراک 3105 1.5mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 506),
  ('aluminum-sheet-f038', 'ورق آلومینیوم نورد اراک 3105 1.5mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 507),
  ('aluminum-sheet-f039', 'ورق آلومینیوم نورد اراک 3105 1.6mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 508),
  ('aluminum-sheet-f040', 'ورق آلومینیوم نورد اراک 3105 2mm رول عرض 1000', 'intermediate', 'ورق آلومینیوم', 'free', false, 509),
  ('aluminum-sheet-f041', 'ورق آلومینیوم نورد اراک 3105 2mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 510),
  ('aluminum-sheet-f042', 'ورق آلومینیوم نورد اراک 3105 2mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 511),
  ('aluminum-sheet-f043', 'ورق آلومینیوم نورد اراک 3105 2.5mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 512),
  ('aluminum-sheet-f044', 'ورق آلومینیوم نورد اراک 3105 2.5mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 513),
  ('aluminum-sheet-f045', 'ورق آلومینیوم نورد اراک 3105 3mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 514),
  ('aluminum-sheet-f046', 'ورق آلومینیوم نورد اراک 3105 3mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 515),
  ('aluminum-sheet-f047', 'ورق آلومینیوم نورد اراک 3105 4mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 516),
  ('aluminum-sheet-f048', 'ورق آلومینیوم نورد اراک 3105 4mm شیت 1250*2500', 'intermediate', 'ورق آلومینیوم', 'free', false, 517),
  ('aluminum-sheet-f049', 'ورق آلومینیوم پارس آلومان کار 1050 0.4mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 518),
  ('aluminum-sheet-f050', 'ورق آلومینیوم پارس آلومان کار 1050 0.5mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 519),
  ('aluminum-sheet-f051', 'ورق آلومینیوم پارس آلومان کار 1050 0.6mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 520),
  ('aluminum-sheet-f052', 'ورق آلومینیوم پارس آلومان کار 1050 0.7mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 521),
  ('aluminum-sheet-f053', 'ورق آلومینیوم پارس آلومان کار 1050 1mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 522),
  ('aluminum-sheet-f054', 'ورق آلومینیوم پارس آلومان کار 1050 2mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 523),
  ('aluminum-sheet-f055', 'ورق آلومینیوم پارس آلومان کار 1050 3mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 524),
  ('aluminum-sheet-f056', 'ورق آلومینیوم پارس 1050 0.5mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 525),
  ('aluminum-sheet-f057', 'ورق آلومینیوم پارس 1050 0.6mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 526),
  ('aluminum-sheet-f058', 'ورق آلومینیوم پارس 1050 0.8mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 527),
  ('aluminum-sheet-f059', 'ورق آلومینیوم پارس 1050 1mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 528),
  ('aluminum-sheet-f060', 'ورق آلومینیوم پارس 1050 2mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 529),
  ('aluminum-sheet-f061', 'ورق آلومینیوم پارس 1050 3mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 530),
  ('aluminum-sheet-f062', 'ورق آلومینیوم پارس 1050 5mm رول 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 531),
  ('aluminum-sheet-f063', 'ورق آلومینیوم پارس 1050 6mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 532),
  ('aluminum-sheet-f064', 'ورق آلومینیوم پارس 3105 7mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 533),
  ('aluminum-sheet-f065', 'ورق آلومینیوم پارس 3105 8mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 534),
  ('aluminum-sheet-f066', 'ورق آلومینیوم پارس 1050 10mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 535),
  ('aluminum-sheet-f067', 'ورق آلومینیوم پارس 1050 12mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 536),
  ('aluminum-sheet-f068', 'ورق آلومینیوم پارس 1050 14mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 537),
  ('aluminum-sheet-f069', 'ورق آلومینیوم پارس 1050 15mm شیت 1000*2000', 'intermediate', 'ورق آلومینیوم', 'free', false, 538)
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
WHERE s.product_id = p.id AND p.slug LIKE 'aluminum-sheet-f%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug LIKE 'aluminum-sheet-f%'
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
