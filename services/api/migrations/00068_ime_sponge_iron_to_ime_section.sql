-- +goose Up
-- IME sponge iron belongs with the other IME rows on the prices page (client, 2026-11-30: its prices come from the IME), not
-- under «مواد اولیه معدنی». The page shows the IME groups of the «intermediate» category in the top section «قیمت جهانی و
-- بورس کالا» (like the IME copper cathode in 00046), so the group and its 12 products of 00066 move there. Prices, series and
-- names stay as they are.
UPDATE market.product_groups g SET category_id = c.id
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'iron' AND c.slug = 'intermediate' AND g.name_fa = 'آهن اسفنجی بورس کالا';

UPDATE market.products p SET category_id = c.id, updated_at = now()
FROM market.product_categories c
WHERE c.slug = 'intermediate' AND p.slug IN ('iron-ime-khss-dribri-00', 'iron-ime-sjs-dri-00', 'iron-ime-arf-dri-00', 'iron-ime-ghir-dri-00', 'iron-ime-imid-dri-616', 'iron-ime-bsc-dri-00', 'iron-ime-ssi-dri-00', 'iron-ime-imid-dri-271', 'iron-ime-efgz-dri-00', 'iron-ime-gisd-dri-00', 'iron-ime-spsc-dri-00', 'iron-ime-bmis-dri-00');

-- +goose Down
UPDATE market.products p SET category_id = c.id, updated_at = now()
FROM market.product_categories c
WHERE c.slug = 'raw' AND p.slug IN ('iron-ime-khss-dribri-00', 'iron-ime-sjs-dri-00', 'iron-ime-arf-dri-00', 'iron-ime-ghir-dri-00', 'iron-ime-imid-dri-616', 'iron-ime-bsc-dri-00', 'iron-ime-ssi-dri-00', 'iron-ime-imid-dri-271', 'iron-ime-efgz-dri-00', 'iron-ime-gisd-dri-00', 'iron-ime-spsc-dri-00', 'iron-ime-bmis-dri-00');

UPDATE market.product_groups g SET category_id = c.id
FROM market.metals m, market.product_categories c
WHERE g.metal_id = m.id AND m.slug = 'iron' AND c.slug = 'raw' AND g.name_fa = 'آهن اسفنجی بورس کالا';
