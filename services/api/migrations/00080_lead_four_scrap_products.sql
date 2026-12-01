-- +goose Up
-- Lead scrap is four products (client, 2026-12-01): «ضایعات سرب نرم», «ضایعات سرب خشک», «باتری خشک» and «باتری موتوری».
-- «باتری خشک» and «باتری موتور» (hidden since 00052) are shown again, the second renamed «باتری موتوری», and the two
-- rows of the client's lead list that 00051 added, «ضایعات باتری سربی» and «ضایعات لوله و ورق سربی», are hidden. Owner
-- approval needed before the main site (it renames and hides rows that exist there). Hidden means inactive: rows and
-- their price history stay, and staff can show them again in the admin.
UPDATE market.products SET name_fa = 'باتری خشک', sort = 502, active = true, updated_at = now() WHERE slug = 'lead-battery-dry';
UPDATE market.products SET name_fa = 'باتری موتوری', sort = 503, active = true, updated_at = now() WHERE slug = 'lead-battery-motor';
UPDATE market.products SET active = false, updated_at = now() WHERE slug IN ('lead-battery-scrap', 'lead-pipe-sheet-scrap');
UPDATE market.price_series s SET active = true, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id AND p.slug IN ('lead-battery-dry', 'lead-battery-motor');
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id AND p.slug IN ('lead-battery-scrap', 'lead-pipe-sheet-scrap');

-- +goose Down
UPDATE market.price_series s SET active = true, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id AND p.slug IN ('lead-battery-scrap', 'lead-pipe-sheet-scrap');
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id AND p.slug IN ('lead-battery-dry', 'lead-battery-motor');
UPDATE market.products SET active = true, updated_at = now() WHERE slug IN ('lead-battery-scrap', 'lead-pipe-sheet-scrap');
UPDATE market.products SET name_fa = 'باتری موتور', active = false, updated_at = now() WHERE slug = 'lead-battery-motor';
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'lead-battery-dry';
