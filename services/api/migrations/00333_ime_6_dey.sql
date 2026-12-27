-- +goose Up
-- IME trades of 1405/10/06 (2026-12-27) from the owner's four exchange files (steel, aluminium, iron ore, sponge iron). Same
-- rule as 00317/00318: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg). Every trade was at its base price. 41 prices; one symbol is new. The latest prices are
-- marked as changed now, so the «prices updated» SMS for the IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alm-ap06101-ime', '2026-12-27', 7214529),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-27', 7214529),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-27', 7214529),
  ('aluminum-ime-iac-ap13001-ime', '2026-12-27', 7034166),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-27', 7106311),
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-27', 1120331),
  ('aluminum-ime-ialc-alox-ime', '2026-12-27', 1318037),
  ('aluminum-ime-ialc-ap10151-ime', '2026-12-27', 7196493),
  ('iron-ime-aghp-oaioc-00-ime', '2026-12-27', 153814),
  ('iron-ime-ajsc-ssg09xroa-00-ime', '2026-12-27', 1066271),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-27', 2286748),
  ('iron-ime-bisc-pell-00-ime', '2026-12-27', 227128),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-27', 2281303),
  ('iron-ime-chmi-oaioc-00-ime', '2026-12-27', 157554),
  ('iron-ime-chmi-pell-00-ime', '2026-12-27', 217066),
  ('iron-ime-dkpc-oaioc-00-ime', '2026-12-27', 153814),
  ('iron-ime-ehs-oaioc-00-ime', '2026-12-27', 161041),
  ('iron-ime-eitc-oaioc-00-ime', '2026-12-27', 172229),
  ('iron-ime-esme-hs00000-00-ime', '2026-12-27', 1345789),
  ('iron-ime-froj-arck15b-00-ime', '2026-12-27', 1265000),
  ('iron-ime-froj-arck45b-00-ime', '2026-12-27', 1364000),
  ('iron-ime-ghir-pell-00-ime', '2026-12-27', 213440),
  ('iron-ime-ghz-oaioc-00-ime', '2026-12-27', 168050),
  ('iron-ime-ghz-pell-00-ime', '2026-12-27', 232210),
  ('iron-ime-golg-pell-00-ime', '2026-12-27', 232210),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-27', 1066271),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-27', 1416979),
  ('iron-ime-khs-hs00000-00-ime', '2026-12-27', 1406131),
  ('iron-ime-khss-dribri-00-ime', '2026-12-27', 565591),
  ('iron-ime-ksc-bso494x-00-ime', '2026-12-27', 989958),
  ('iron-ime-ksc-ssg09xroa-00-ime', '2026-12-27', 1066271),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-27', 1070000),
  ('iron-ime-mso-oaiol-00-ime', '2026-12-27', 88000),
  ('iron-ime-mso-oaiomfv-00-ime', '2026-12-27', 88000),
  ('iron-ime-nimi-pell-00-ime', '2026-12-27', 212580),
  ('iron-ime-smo-pell-00-ime', '2026-12-27', 219974),
  ('iron-ime-snd-oaioc-00-ime', '2026-12-27', 147351),
  ('iron-ime-snd-pell-00-ime', '2026-12-27', 219974),
  ('iron-ime-sscb-ssg09xroa-00-ime', '2026-12-27', 1066271),
  ('iron-ime-ssmi-pell-00-ime', '2026-12-27', 213440),
  ('iron-ime-ysc-oaioc-00-ime', '2026-12-27', 153973);

-- A concentrate producer seen for the first time (same shape as the others, see 00282).
WITH p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort, group_id, active)
  SELECT 'iron-ime-aghp-oaioc-00', m.id, c.id, 'کنسانتره سنگ آهن (آذر گهر حدید پویش)',
         'Iron ore concentrate (Azar Gohar Hadid Pouyesh)', 925, g.id, true
  FROM market.metals m
  JOIN market.product_categories c ON c.slug = 'intermediate'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = 'سنگ آهن بورس کالا'
  WHERE m.slug = 'iron'
  ON CONFLICT (slug) DO NOTHING
  RETURNING id
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT 'iron-ime-aghp-oaioc-00-ime', p.id, mk.id, 'IRR', 'kg', true, 925, true
FROM p JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
-- after any price of the same day saved later than noon (a «save again at the current price» upload, see 00322), so the
-- trade price is the latest one
SELECT s.id, GREATEST((w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran',
         (SELECT max(q.observed_at) + interval '1 second' FROM market.price_points q
          WHERE q.series_id = s.id AND q.status = 'published'
            AND (q.observed_at AT TIME ZONE 'Asia/Tehran')::date = w.d::date)), w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM wk_ime w
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, source_id = EXCLUDED.source_id, status = 'published', reviewed_at = NULL, is_manual = true;

-- A symbol that traded is shown (its product and series).
UPDATE market.price_series s SET active = true, updated_at = now()
FROM wk_ime w WHERE s.slug = w.series AND NOT s.active;
UPDATE market.products p SET active = true, updated_at = now()
FROM market.price_series s, wk_ime w WHERE s.product_id = p.id AND s.slug = w.series AND NOT p.active;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          AND q.observed_at >= p.observed_at - interval '10 days'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE p.status = 'published' AND s.slug IN (SELECT series FROM wk_ime)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
