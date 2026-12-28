-- +goose Up
-- IME trades of 1405/10/07 (2026-12-28) from the owner's four exchange files (steel, aluminium, copper, pellet). Same rule
-- as 00317/00318: the price of a symbol and day is the weighted average of its priced contracts (sum of the trade values /
-- sum of the volumes, Rial per kg); no symbol traded both at and above its base price. 49 prices; one symbol is new. The
-- latest prices are marked as changed now, so the «prices updated» SMS for the IME goes out 15 minutes later, between
-- 08:00 and 22:00 Tehran time.
-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-28', 7214529),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-28', 7214529),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-28', 7106311),
  ('aluminum-ime-ialc-alox-ime', '2026-12-28', 1318037),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-28', 30353975),
  ('copper-ime-jsnw-cr08ab-ime', '2026-12-28', 30353975),
  ('copper-ime-nci-cr08ab-ime', '2026-12-28', 30353975),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-28', 30353975),
  ('iron-ime-aisc-bsg194x-00-ime', '2026-12-28', 923355),
  ('iron-ime-ajsc-ssg09xroa-00-ime', '2026-12-28', 1066271),
  ('iron-ime-akas-bsg194x-00-ime', '2026-12-28', 905150),
  ('iron-ime-anf-bsg194x-00-ime', '2026-12-28', 959790),
  ('iron-ime-atsc-bsg017oo-00-ime', '2026-12-28', 940570),
  ('iron-ime-chmi-bsg194x-00-ime', '2026-12-28', 958739),
  ('iron-ime-chmi-pell-00-ime', '2026-12-28', 217066),
  ('iron-ime-css-bsg194x-00-ime', '2026-12-28', 951708),
  ('iron-ime-esc-bsg194x-00-ime', '2026-12-28', 943695),
  ('iron-ime-fana-bsg194x-00-ime', '2026-12-28', 947200),
  ('iron-ime-fpgy-bsg324x-00-ime', '2026-12-28', 906598),
  ('iron-ime-ftsh-bsg324x-00-ime', '2026-12-28', 878576),
  ('iron-ime-fzi-bsg194x-00-ime', '2026-12-28', 968673),
  ('iron-ime-fzi-bsg324x-00-ime', '2026-12-28', 976158),
  ('iron-ime-ghir-pell-00-ime', '2026-12-28', 213440),
  ('iron-ime-ghz-pell-00-ime', '2026-12-28', 232210),
  ('iron-ime-gmb-bsg017oo-00-ime', '2026-12-28', 916899),
  ('iron-ime-gss-bsg194x-00-ime', '2026-12-28', 931095),
  ('iron-ime-jast-bsg017oo-00-ime', '2026-12-28', 916070),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-28', 1416979),
  ('iron-ime-ksc-bsg194x-00-ime', '2026-12-28', 933601),
  ('iron-ime-ksc-bso494x-00-ime', '2026-12-28', 989958),
  ('iron-ime-mbsi-bsg194x-00-ime', '2026-12-28', 940235),
  ('iron-ime-mfni-bsg194x-00-ime', '2026-12-28', 930100),
  ('iron-ime-mfsy-bso323x-00-ime', '2026-12-28', 883400),
  ('iron-ime-ngfa-bsg194x-00-ime', '2026-12-28', 935900),
  ('iron-ime-nghs-bsg194x-00-ime', '2026-12-28', 944925),
  ('iron-ime-pbig-bsg194x-00-ime', '2026-12-28', 959912),
  ('iron-ime-psa-bsg00oo-00-ime', '2026-12-28', 888196),
  ('iron-ime-psc-bsg194x-00-ime', '2026-12-28', 946711),
  ('iron-ime-psc-bsg324o-00-ime', '2026-12-28', 892032),
  ('iron-ime-rmys-bsg194x-00-ime', '2026-12-28', 871846),
  ('iron-ime-sis-bsg194x-00-ime', '2026-12-28', 956817),
  ('iron-ime-srm-bsg017oo-00-ime', '2026-12-28', 911111),
  ('iron-ime-sskc-bsg00oo-00-ime', '2026-12-28', 890155),
  ('iron-ime-tfet-bsg017oo-00-ime', '2026-12-28', 921760),
  ('iron-ime-tpbi-bsg194x-00-ime', '2026-12-28', 877461),
  ('iron-ime-ybsc-bsg194x-00-ime', '2026-12-28', 934209),
  ('iron-ime-ygsc-bsg017oo-00-ime', '2026-12-28', 886453),
  ('iron-ime-zai-bso3220x-00-ime', '2026-12-28', 913030),
  ('iron-ime-znz-bso323x-00-ime', '2026-12-28', 876808);

-- A billet producer seen for the first time (same shape as its siblings).
WITH p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort, group_id, active)
  SELECT 'iron-ime-rmys-bsg194x-00', s.metal_id, s.category_id, 'شمش بلوم (150*150)5SP (فولاد رواق منظر یزد)',
         'Steel bloom (150*150) 5SP (Ravagh Manzar Yazd Steel)', s.sort, s.group_id, true
  FROM market.products s WHERE s.slug = 'iron-ime-fzi-bsg194x-00'
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, sort
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT 'iron-ime-rmys-bsg194x-00-ime', p.id, mk.id, 'IRR', 'kg', true, p.sort, true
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

-- Billets had not traded for two weeks or more (the last file with them was 23 Azar), so their «previous» price is an old
-- one saved again by an upload. Comparing with it would show a change of up to 100 % and send Gold members the «sharp
-- move» SMS: no change is shown for them instead.
UPDATE market.price_latest l SET prev_close_minor = NULL
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN (SELECT series FROM wk_ime) AND s.slug ~ '-bs[go][0-9]';

UPDATE market.price_latest l SET updated_at = now()
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
