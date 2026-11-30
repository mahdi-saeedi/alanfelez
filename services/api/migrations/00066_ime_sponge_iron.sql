-- +goose Up
-- IME sponge iron (client, 2026-11-30: the IME export «tableExport (1).csv», trades of 1405-09-01 and 09-08). The client
-- had forgotten it in the IME list of 00057. One product per traded symbol (grade and producer), named «name (producer)»
-- like the other IME rows, in a new group «آهن اسفنجی بورس کالا» under raw materials, with its IME price series (Rial per
-- kg, in the free tier's base set like the other IME rows). Additive and safe to run twice (ON CONFLICT DO NOTHING by slug
-- and name), so nothing already there is duplicated; a row appears on the site once it has a price.
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, 'آهن اسفنجی بورس کالا', 'IME sponge iron (DRI)', 22
FROM market.metals m JOIN market.product_categories c ON c.slug = 'raw'
WHERE m.slug = 'iron'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, sort) AS (VALUES
  ('iron-ime-khss-dribri-00', 'آهن اسفنجی بریکت (صبا فولاد خلیج فارس)', 669),
  ('iron-ime-sjs-dri-00', 'آهن اسفنجی (جهان فولاد سیرجان)', 670),
  ('iron-ime-arf-dri-00', 'آهن اسفنجی (مجتمع فولاد اردکان)', 671),
  ('iron-ime-ghir-dri-00', 'آهن اسفنجی (آهن و فولاد غدیر ایرانیان)', 672),
  ('iron-ime-imid-dri-616', 'آهن اسفنجی 616 (سازمان توسعه و نوسازی معادن و صنایع معدنی ایران)', 673),
  ('iron-ime-bsc-dri-00', 'آهن اسفنجی (احیاء استیل فولاد بافت)', 674),
  ('iron-ime-ssi-dri-00', 'آهن اسفنجی (صنعت فولاد شادگان)', 675),
  ('iron-ime-imid-dri-271', 'آهن اسفنجی 271 (سازمان توسعه و نوسازی معادن و صنایع معدنی ایران)', 676),
  ('iron-ime-efgz-dri-00', 'آهن اسفنجی (احیا فولاد گهر زمین)', 677),
  ('iron-ime-gisd-dri-00', 'آهن اسفنجی (توسعه آهن و فولاد گل گهر)', 678),
  ('iron-ime-spsc-dri-00', 'آهن اسفنجی (پارس فولاد سبزوار)', 679),
  ('iron-ime-bmis-dri-00', 'آهن اسفنجی (مجتمع معدنی و صنعت آهن و فولاد بافق)', 680)),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'iron'
  JOIN market.product_categories c ON c.slug = 'raw'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = 'آهن اسفنجی بورس کالا'
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort)
SELECT n.slug || '-ime', p.id, mk.id, 'IRR', 'kg', true, n.sort
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

-- +goose Down
-- Only rows that never got a price (price points keep a series, and a series its product).
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN (SELECT 'iron-ime-' || x FROM (VALUES ('khss-dribri-00'), ('sjs-dri-00'), ('arf-dri-00'), ('ghir-dri-00'), ('imid-dri-616'), ('bsc-dri-00'), ('ssi-dri-00'), ('imid-dri-271'), ('efgz-dri-00'), ('gisd-dri-00'), ('spsc-dri-00'), ('bmis-dri-00')) AS t (x))
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN (SELECT 'iron-ime-' || x FROM (VALUES ('khss-dribri-00'), ('sjs-dri-00'), ('arf-dri-00'), ('ghir-dri-00'), ('imid-dri-616'), ('bsc-dri-00'), ('ssi-dri-00'), ('imid-dri-271'), ('efgz-dri-00'), ('gisd-dri-00'), ('spsc-dri-00'), ('bmis-dri-00')) AS t (x))
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'iron' AND g.name_fa = 'آهن اسفنجی بورس کالا'
  AND NOT EXISTS (SELECT 1 FROM market.products p WHERE p.group_id = g.id);
