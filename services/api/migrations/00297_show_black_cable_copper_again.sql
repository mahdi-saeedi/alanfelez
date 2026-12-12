-- +goose Up
-- «مس کابلی سیاه» (scrap, slug copper-cable-black) vanished from the copper scrap list on 2026-12-08: 00270 hid every product
-- whose slug starts with 'copper-cable-' to merge the 53 cable sizes, and the scrap product matched the pattern by accident.
-- 00274 brought the sizes back but skipped it. It keeps its price history; only the two switches are turned back on.
UPDATE market.products SET active = true, updated_at = now() WHERE slug = 'copper-cable-black';
UPDATE market.price_series s SET active = true, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'copper-cable-black';

-- +goose Down
-- Nothing: showing a product again is not undone.
SELECT 1;
