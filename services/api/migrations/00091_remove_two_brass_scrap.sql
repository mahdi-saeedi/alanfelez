-- +goose Up
-- Two brass scrap products leave the site for good (client, 2026-12-01: «I have no price source for them»): «ته میل برنجی»
-- (brass-rod-end-scrap) and «شیرآلات برنجی» (brass-fittings). A product with no price points is deleted with its series and its
-- latest-price rows; one that has prices is hidden instead (inactive: rows and history stay, staff can show it again), so
-- nothing with history is lost. The removal is safe to run twice.
DELETE FROM market.price_latest l USING market.price_series s, market.products p
WHERE s.id = l.series_id AND p.id = s.product_id AND p.slug IN ('brass-rod-end-scrap', 'brass-fittings')
  AND NOT EXISTS (SELECT 1 FROM market.price_points q WHERE q.series_id = s.id);

DELETE FROM market.price_series s USING market.products p
WHERE p.id = s.product_id AND p.slug IN ('brass-rod-end-scrap', 'brass-fittings')
  AND NOT EXISTS (SELECT 1 FROM market.price_points q WHERE q.series_id = s.id);

DELETE FROM market.products p
WHERE p.slug IN ('brass-rod-end-scrap', 'brass-fittings')
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);

UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p
WHERE p.id = s.product_id AND p.slug IN ('brass-rod-end-scrap', 'brass-fittings');
UPDATE market.products SET active = false, updated_at = now() WHERE slug IN ('brass-rod-end-scrap', 'brass-fittings');

-- +goose Down
-- Nothing: a deleted product with no prices can be added again in the admin («فلزات و محصولات»).
SELECT 1;
