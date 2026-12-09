-- +goose Up
-- Owner feedback on the restructure (2026-12-09).
--  * New unit «متر» (slug 'meter') for the stranded cables (price per metre; like 'bar' it is never converted to kg or ton).
--  * Aluminium tubes: ONE group «لوله آلومینیوم» with the 3 alloys as products inside (was: one group per alloy).
--  * Cables: the 53 sizes are back («کابل افشان N*A»), unit metre (the single «کابل افشان» is undone). Nothing was deleted, only hidden.
--  * Beams per bar without a history get the per-kg history of the same size (Zob Ahan, factory) times the bar weight of the owner's list.
ALTER TABLE market.price_series DROP CONSTRAINT price_series_unit_check;
ALTER TABLE market.price_series ADD CONSTRAINT price_series_unit_check CHECK (unit IN ('kg', 'ton', 'bar', 'meter'));

-- +goose StatementBegin
DO $mig$
BEGIN
-- Tubes: one group.
IF EXISTS (SELECT 1 FROM market.products WHERE slug = 'aluminum-pipe-10-1-6000') THEN
  IF NOT EXISTS (SELECT 1 FROM market.product_groups g JOIN market.metals m ON m.id = g.metal_id WHERE m.slug = 'aluminum' AND g.name_fa = 'لوله آلومینیوم') THEN
    INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
    SELECT g.metal_id, g.category_id, 'لوله آلومینیوم', 'Aluminium tube', 30
    FROM market.products p JOIN market.product_groups g ON g.id = p.group_id WHERE p.slug = 'aluminum-pipe-10-1-6000';
  END IF;
  UPDATE market.products p SET group_id = (SELECT g.id FROM market.product_groups g JOIN market.metals m ON m.id = g.metal_id WHERE m.slug = 'aluminum' AND g.name_fa = 'لوله آلومینیوم'),
         sort = CASE p.slug WHEN 'aluminum-pipe-10-1-6000' THEN 1 WHEN 'aluminum-pipe-10-1-6061' THEN 2 ELSE 3 END, updated_at = now()
  WHERE p.slug IN ('aluminum-pipe-10-1-6000', 'aluminum-pipe-10-1-6061', 'aluminum-pipe-10-1-6063');
  DELETE FROM market.product_groups g WHERE g.name_fa IN ('لوله آلومینیوم آلیاژ 6000', 'لوله آلومینیوم آلیاژ 6061', 'لوله آلومینیوم آلیاژ 6063')
    AND NOT EXISTS (SELECT 1 FROM market.products p WHERE p.group_id = g.id);
END IF;

-- Cables: back to the 53 sizes, per metre.
UPDATE market.products SET name_fa = 'کابل افشان 3*70+120', name_en = NULL, updated_at = now() WHERE slug = 'copper-cable-3x70-120';
UPDATE market.products SET active = true, updated_at = now() WHERE slug LIKE 'copper-cable-%' AND slug <> 'copper-cable-black';
UPDATE market.price_series s SET unit = 'meter', active = true, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug LIKE 'copper-cable-%' AND p.slug <> 'copper-cable-black';

-- Beams: history from the per-kg series times the bar weight.
CREATE TEMP TABLE beam_conv_00274 (target text, weight_kg int, source text) ON COMMIT DROP;
INSERT INTO beam_conv_00274 (target, weight_kg, source) SELECT w.target, w.weight_kg, w.source FROM (VALUES
  ('iron-beam-zob-12-teh-bar-free', 125, 'iron-mkt-0570-free'),
  ('iron-beam-zob-14-esf-bar-free', 155, 'iron-mkt-0570-free'),
  ('iron-beam-zob-14-teh-bar-free', 155, 'iron-mkt-0570-free'),
  ('iron-beam-zob-16-esf-bar-free', 190, 'iron-mkt-0576-free'),
  ('iron-beam-zob-16-teh-bar-free', 190, 'iron-mkt-0576-free'),
  ('iron-beam-zob-20-esf-bar-free', 270, 'iron-mkt-0588-free'),
  ('iron-beam-zob-20-teh-bar-free', 270, 'iron-mkt-0588-free'),
  ('iron-beam-zob-22-esf-bar-free', 320, 'iron-mkt-0592-free'),
  ('iron-beam-zob-22-teh-bar-free', 320, 'iron-mkt-0592-free'),
  ('iron-beam-zob-24-esf-bar-free', 370, 'iron-mkt-0596-free'),
  ('iron-beam-zob-24-teh-bar-free', 370, 'iron-mkt-0596-free'),
  ('iron-beam-zob-27-esf-bar-free', 440, 'iron-mkt-0600-free'),
  ('iron-beam-zob-27-teh-bar-free', 440, 'iron-mkt-0600-free'),
  ('iron-beam-zob-30-esf-bar-free', 510, 'iron-mkt-0603-free'),
  ('iron-beam-zob-30-teh-bar-free', 510, 'iron-mkt-0603-free'),
  ('iron-beam-fayco-14-teh-bar-free', 135, 'iron-mkt-0570-free'),
  ('iron-beam-fayco-16-teh-bar-free', 170, 'iron-mkt-0576-free'),
  ('iron-beam-fayco-24-teh-bar-free', 360, 'iron-mkt-0596-free'),
  ('iron-beam-aryan-24-teh-bar-free', 360, 'iron-mkt-0596-free'),
  ('iron-beam-ahvaz-14-teh-bar-free', 135, 'iron-mkt-0570-free'),
  ('iron-beam-yazd-14-teh-bar-free', 135, 'iron-mkt-0570-free'),
  ('iron-beam-yazd-16-teh-bar-free', 170, 'iron-mkt-0576-free'),
  ('iron-beam-yazd-18-teh-bar-free', 205, 'iron-mkt-0581-free'),
  ('iron-beam-yazd-24-teh-bar-free', 360, 'iron-mkt-0596-free'),
  ('iron-beam-mahan-18-teh-bar-free', 190, 'iron-mkt-0581-free'),
  ('iron-beam-kermanshah-14-teh-bar-free', 130, 'iron-mkt-0570-free'),
  ('iron-beam-atlas-14-teh-bar-free', 120, 'iron-mkt-0570-free'),
  ('iron-beam-khayyam-16-teh-bar-free', 172, 'iron-mkt-0576-free'),
  ('iron-beam-khayyam-14-teh-bar-free', 135, 'iron-mkt-0570-free')
) AS w (target, weight_kg, source);
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT t.id, pp.observed_at, pp.price_minor * c.weight_kg, pp.source_id, pp.is_manual
FROM beam_conv_00274 c
JOIN market.price_series t ON t.slug = c.target
JOIN market.price_series d ON d.slug = c.source
JOIN market.price_points pp ON pp.series_id = d.id AND pp.status = 'published'
WHERE NOT EXISTS (SELECT 1 FROM market.price_points x WHERE x.series_id = t.id AND x.observed_at < timestamptz '2026-12-01')
  AND pp.observed_at < timestamptz '2026-12-08'
ON CONFLICT (series_id, observed_at) DO NOTHING;
DELETE FROM market.price_latest l USING market.price_series s, beam_conv_00274 c WHERE s.id = l.series_id AND s.slug = c.target
  AND NOT EXISTS (SELECT 1 FROM market.price_points x WHERE x.series_id = s.id AND x.observed_at >= timestamptz '2026-12-08');
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours' ORDER BY q.observed_at DESC LIMIT 1),
       now()
FROM market.price_points p JOIN market.price_series s ON s.id = p.series_id JOIN beam_conv_00274 c ON c.target = s.slug
WHERE p.status = 'published'
  AND NOT EXISTS (SELECT 1 FROM market.price_latest l WHERE l.series_id = p.series_id)
ORDER BY p.series_id, p.observed_at DESC;
END
$mig$;
-- +goose StatementEnd

-- +goose Down
SELECT 1;
