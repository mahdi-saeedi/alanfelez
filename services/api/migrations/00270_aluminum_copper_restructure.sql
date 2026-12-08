-- +goose Up
-- Product restructure of aluminium and copper (owner, 2026-12-08). Nothing is deleted: a product that goes away is only hidden
-- (products.active and its series), with its price history, so it can be shown again in the admin.
--  * Aluminium tubes: 261 tubes (3 alloys x 87 sizes) all cost the same, so each alloy becomes ONE product «لوله آلومینیوم آلیاژ 6000 / 6061 / 6063».
--    The kept product keeps its own history (all tubes of an alloy have the same history and the same latest price, so any one is the same).
--  * Aluminium angles: 41 sizes, one price (it depends on weight, not size) -> one «نبشی آلومینیوم ساده».
--  * «پروفیل اختصاصی استاندارد» goes into the group «پروفیل آلومینیوم»; «توری پلیسه تبدیلی» is removed.
--  * Aluminium sheets: the list is the owner's list of 17 Azar 1405 (64 sheets of Nord Arak, Pars Aluman Kar and Pars; they are the products
--    aluminum-sheet-f006..f069 of 00167/00261); every other sheet is hidden.
--  * Copper pipes: priced per bar (unit «شاخه», 00269; the history already holds the price of one bar), the bar length is in the name.
--  * Copper cables: 53 sizes -> one «کابل افشان». The history kept is the one of the size whose price is closest to 5 % below the highest
--    price of the group (3*70+120 is the highest at 198 000 000 Rial; the closest to 188 100 000 is itself).
-- The owner's prices of 17 Azar are not here: staging gets them in 00271 (staging only); production gets them from the owner's bulk Excel.

-- 1. Aluminium tubes: keep one per alloy, name it after the alloy.
UPDATE market.products p SET name_fa = v.name_fa, name_en = v.name_en, updated_at = now()
FROM (VALUES
  ('aluminum-pipe-10-1-6000', 'لوله آلومینیوم آلیاژ 6000', 'Aluminium tube, alloy 6000'),
  ('aluminum-pipe-10-1-6061', 'لوله آلومینیوم آلیاژ 6061', 'Aluminium tube, alloy 6061'),
  ('aluminum-pipe-10-1-6063', 'لوله آلومینیوم آلیاژ 6063', 'Aluminium tube, alloy 6063')
) AS v (slug, name_fa, name_en) WHERE p.slug = v.slug;
UPDATE market.products SET active = false, updated_at = now()
WHERE slug ~ '^aluminum-pipe-.*-(6000|6061|6063)$'
  AND slug NOT IN ('aluminum-pipe-10-1-6000', 'aluminum-pipe-10-1-6061', 'aluminum-pipe-10-1-6063');

-- 2. Aluminium angles: one plain angle.
UPDATE market.products SET name_fa = 'نبشی آلومینیوم ساده', name_en = 'Plain aluminium angle', updated_at = now()
WHERE slug = 'aluminum-angle-10-10-1p2';
UPDATE market.products SET active = false, updated_at = now()
WHERE slug LIKE 'aluminum-angle-%' AND slug <> 'aluminum-angle-10-10-1p2';

-- 3. Profile and mesh.
UPDATE market.products p SET group_id = (SELECT g.id FROM market.product_groups g JOIN market.metals m ON m.id = g.metal_id
                                         WHERE m.slug = 'aluminum' AND g.name_fa = 'پروفیل آلومینیوم'), updated_at = now()
WHERE p.slug = 'aluminum-profile-custom-std';
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'aluminum-mesh-burr-conv';

-- 4. Aluminium sheets: only the owner's 64.
UPDATE market.products p SET active = false, updated_at = now()
FROM market.product_groups g, market.metals m
WHERE g.id = p.group_id AND m.id = g.metal_id AND m.slug = 'aluminum' AND g.name_fa = 'ورق آلومینیوم'
  AND p.slug NOT IN ('aluminum-sheet-f006', 'aluminum-sheet-f007', 'aluminum-sheet-f008', 'aluminum-sheet-f009', 'aluminum-sheet-f010', 'aluminum-sheet-f011', 'aluminum-sheet-f012', 'aluminum-sheet-f013', 'aluminum-sheet-f014', 'aluminum-sheet-f015', 'aluminum-sheet-f016', 'aluminum-sheet-f017', 'aluminum-sheet-f018', 'aluminum-sheet-f019', 'aluminum-sheet-f020', 'aluminum-sheet-f021', 'aluminum-sheet-f022', 'aluminum-sheet-f023', 'aluminum-sheet-f024', 'aluminum-sheet-f025', 'aluminum-sheet-f026', 'aluminum-sheet-f027', 'aluminum-sheet-f028', 'aluminum-sheet-f029', 'aluminum-sheet-f030', 'aluminum-sheet-f031', 'aluminum-sheet-f032', 'aluminum-sheet-f033', 'aluminum-sheet-f034', 'aluminum-sheet-f035', 'aluminum-sheet-f036', 'aluminum-sheet-f037', 'aluminum-sheet-f038', 'aluminum-sheet-f039', 'aluminum-sheet-f040', 'aluminum-sheet-f041', 'aluminum-sheet-f042', 'aluminum-sheet-f043', 'aluminum-sheet-f044', 'aluminum-sheet-f045', 'aluminum-sheet-f046', 'aluminum-sheet-f047', 'aluminum-sheet-f048', 'aluminum-sheet-f049', 'aluminum-sheet-f050', 'aluminum-sheet-f051', 'aluminum-sheet-f052', 'aluminum-sheet-f053', 'aluminum-sheet-f054', 'aluminum-sheet-f055', 'aluminum-sheet-f056', 'aluminum-sheet-f057', 'aluminum-sheet-f058', 'aluminum-sheet-f059', 'aluminum-sheet-f060', 'aluminum-sheet-f061', 'aluminum-sheet-f062', 'aluminum-sheet-f063', 'aluminum-sheet-f064', 'aluminum-sheet-f065', 'aluminum-sheet-f066', 'aluminum-sheet-f067', 'aluminum-sheet-f068', 'aluminum-sheet-f069');

-- 5. Copper pipes: per bar, with the bar length in the name («size 3/4 15m» -> «سایز 3/4 اینچ شاخه 15 متری»).
UPDATE market.price_series s SET unit = 'bar', updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug ~ '^copper-pipe-f[0-9]{3}$';
UPDATE market.products SET name_fa = regexp_replace(name_fa, ' size ([0-9/]+) ([0-9]+)m$', ' سایز \1 اینچ شاخه \2 متری'), updated_at = now()
WHERE slug ~ '^copper-pipe-f[0-9]{3}$';

-- 6. Copper cables: one «کابل افشان».
UPDATE market.products SET name_fa = 'کابل افشان', name_en = 'Stranded cable', updated_at = now() WHERE slug = 'copper-cable-3x70-120';
UPDATE market.products SET active = false, updated_at = now() WHERE slug LIKE 'copper-cable-%' AND slug <> 'copper-cable-3x70-120';

-- A hidden product's series are hidden with it.
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND NOT p.active AND s.active
  AND (p.slug LIKE 'aluminum-pipe-%' OR p.slug LIKE 'aluminum-angle-%' OR p.slug LIKE 'aluminum-sheet-%'
       OR p.slug = 'aluminum-mesh-burr-conv' OR p.slug LIKE 'copper-cable-%');


-- 7. One copper pipe of the owner's list the site did not have: Babak 0.81, 7/8", 6 m (12 663 380 Toman). Like the other pipes it is per bar.
-- Its history is the history of the existing pipe whose price is closest to it (the owner: use a history of a similar price): Babak 0.81, 3/8", 15 m
-- (124 200 000 Rial against 126 633 800), copied day by day. Additive only.
WITH p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT 'copper-pipe-f054', d.metal_id, d.category_id, 'لوله مسی بابک ضخامت 0.81 سایز 7/8 اینچ شاخه 6 متری', 753, d.group_id
  FROM market.products d WHERE d.slug = 'copper-pipe-f050'
  ON CONFLICT (slug) DO NOTHING
  RETURNING id
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort)
SELECT 'copper-pipe-f054-free', p.id, mk.id, 'IRR', 'bar', false, 753
FROM p JOIN market.markets mk ON mk.slug = 'free'
ON CONFLICT DO NOTHING;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT n.id, pp.observed_at, pp.price_minor, pp.source_id, pp.is_manual
FROM market.price_series d
JOIN market.price_points pp ON pp.series_id = d.id AND pp.status = 'published'
JOIN market.price_series n ON n.slug = 'copper-pipe-f054-free'
WHERE d.slug = 'copper-pipe-f045-free'
ON CONFLICT (series_id, observed_at) DO NOTHING;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now() - interval '3 days'
FROM market.price_points p JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug = 'copper-pipe-f054-free' AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO NOTHING;

-- +goose Down
-- Nothing: hidden products can be shown again in the admin (names and the pipes' unit can be changed there too).
SELECT 1;
