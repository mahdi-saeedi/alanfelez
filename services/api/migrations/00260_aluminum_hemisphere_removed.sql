-- +goose Up
-- The aluminium hemisphere («نیمکره خلوص 96%») is removed from the site (owner, 2026-12-05: no price source). Hidden first; the rows are deleted only if no price, alert or
-- calculation points at them.
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'aluminum-hemisphere-96';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'aluminum-hemisphere-96';
DELETE FROM market.price_latest l USING market.price_series s, market.products p
WHERE l.series_id = s.id AND s.product_id = p.id AND p.slug = 'aluminum-hemisphere-96'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id AND pp.status = 'published');
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug = 'aluminum-hemisphere-96'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.price_alerts a WHERE a.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.calculations c WHERE c.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug = 'aluminum-hemisphere-96' AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);

-- +goose Down
-- Nothing: a hidden product can be shown again in the admin; a deleted one never had a price.
SELECT 1;
