-- +goose Up
-- Cleanup after the client's files of 2026-12-05 (owner): aluminium box sections («قوطی») are the same thing as profiles, so they are removed from the site; the 3 aluminium
-- sheets (1200 / 3105 / 1050 thin) and the 15 brandless copper pipes have no price and are hidden (rows stay); the 88 brandless aluminium tubes are replaced by the
-- tubes of the file (alloy x length, 00221) and hidden. A removed box section row is deleted only if no price, alert or calculation points at it, else it stays hidden.
UPDATE market.products SET active = false, updated_at = now()
WHERE slug LIKE 'aluminum-box-%' OR slug IN ('aluminum-sheet-1200', 'aluminum-sheet-3105', 'aluminum-sheet-1050-thin')
   OR slug ~ '^copper-pipe-[0-9]+-[0-9]+-0p[0-9]+$'
   OR slug ~ '^aluminum-pipe-[0-9]+-[0-9p]+$';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.active = false
  AND (p.slug LIKE 'aluminum-box-%' OR p.slug IN ('aluminum-sheet-1200', 'aluminum-sheet-3105', 'aluminum-sheet-1050-thin')
   OR p.slug ~ '^copper-pipe-[0-9]+-[0-9]+-0p[0-9]+$' OR p.slug ~ '^aluminum-pipe-[0-9]+-[0-9p]+$');

DELETE FROM market.price_latest l USING market.price_series s, market.products p
WHERE l.series_id = s.id AND s.product_id = p.id AND p.slug LIKE 'aluminum-box-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id AND pp.status = 'published');
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug LIKE 'aluminum-box-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.price_alerts a WHERE a.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.calculations c WHERE c.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug LIKE 'aluminum-box-%' AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.name_fa IN ('قوطی آلومینیومی', 'لوله آلومینیوم')
  AND NOT EXISTS (SELECT 1 FROM market.products p WHERE p.group_id = g.id AND p.active);

-- +goose Down
-- Nothing: hidden products can be shown again in the admin; deleted box sections never had a price.
SELECT 1;
