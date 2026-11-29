-- +goose Up
-- Zinc scrap is hidden on the website (client request): the five zinc scrap products and their price series become
-- inactive, so the «ضایعات» tab disappears from the zinc prices page. Owner approval needed before the main site (it
-- changes rows that exist there). Hidden means inactive: rows and their price history stay, and staff can show them
-- again in the admin.
UPDATE market.products SET active = false, updated_at = now()
WHERE slug IN ('zinc-melted', 'zinc-sheet-scrap', 'zinc-pipe-scrap', 'zinc-frame', 'zinc-auto-parts');
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id
  AND p.slug IN ('zinc-melted', 'zinc-sheet-scrap', 'zinc-pipe-scrap', 'zinc-frame', 'zinc-auto-parts');

-- +goose Down
UPDATE market.price_series s SET active = true, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id
  AND p.slug IN ('zinc-melted', 'zinc-sheet-scrap', 'zinc-pipe-scrap', 'zinc-frame', 'zinc-auto-parts');
UPDATE market.products SET active = true, updated_at = now()
WHERE slug IN ('zinc-melted', 'zinc-sheet-scrap', 'zinc-pipe-scrap', 'zinc-frame', 'zinc-auto-parts');
