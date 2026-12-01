-- +goose Up
-- Two small changes of the prices page (client, 2026-12-01):
--   * the IME aluminium oxide and hydroxide («اکسید آلومینیوم» and «هیدروکسید آلومینیوم», Alumina Iran) are products
--     traded on the Iran Mercantile Exchange, so they go with the other IME rows on top («قیمت جهانی و بورس کالا») instead
--     of under «مواد اولیه معدنی» (like the IME copper cathode in 00046 and the IME sponge iron in 00068). Their series,
--     prices and names stay; only the category moves;
--   * in «بازار آزاد» the two boxes of the aluminium scrap, «آلومینیوم نرم» and «آلومینیوم خشک», start with the word
--     «ضایعات» like the products inside them. Only a box that still has the old name is renamed (staff may have renamed it).
UPDATE market.products p SET category_id = c.id, updated_at = now()
FROM market.product_categories c
WHERE c.slug = 'intermediate' AND p.slug IN ('aluminum-ime-ialc-alhyd', 'aluminum-ime-ialc-alox');

UPDATE market.product_groups g SET name_fa = 'ضایعات آلومینیوم نرم', name_en = 'Soft aluminum scrap'
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.category_id = c.id AND c.slug = 'scrap' AND g.name_fa = 'آلومینیوم نرم';

UPDATE market.product_groups g SET name_fa = 'ضایعات آلومینیوم خشک', name_en = 'Hard aluminum scrap'
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.category_id = c.id AND c.slug = 'scrap' AND g.name_fa = 'آلومینیوم خشک';

-- +goose Down
UPDATE market.product_groups g SET name_fa = 'آلومینیوم خشک', name_en = 'Hard aluminum'
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.category_id = c.id AND c.slug = 'scrap' AND g.name_fa = 'ضایعات آلومینیوم خشک';

UPDATE market.product_groups g SET name_fa = 'آلومینیوم نرم', name_en = 'Soft aluminum'
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.category_id = c.id AND c.slug = 'scrap' AND g.name_fa = 'ضایعات آلومینیوم نرم';

UPDATE market.products p SET category_id = c.id, updated_at = now()
FROM market.product_categories c
WHERE c.slug = 'raw' AND p.slug IN ('aluminum-ime-ialc-alhyd', 'aluminum-ime-ialc-alox');
