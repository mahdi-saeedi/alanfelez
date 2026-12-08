-- +goose Up
-- «آهن سنگین» is removed from the iron scrap list (owner, 2026-12-08). It is only hidden: the product, its series and its price history stay in
-- the database (nothing is deleted), so it can be shown again by setting active back to true.
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'iron-heavy';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'iron-heavy';

-- +goose Down
UPDATE market.products SET active = true, updated_at = now() WHERE slug = 'iron-heavy';
UPDATE market.price_series s SET active = true, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'iron-heavy';
