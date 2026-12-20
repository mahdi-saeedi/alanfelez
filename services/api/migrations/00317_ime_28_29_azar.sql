-- +goose Up
-- IME trades of 1405/09/28 and 1405/09/29 (2026-12-19 and 2026-12-20) from the owner's seven exchange files (iron and steel, aluminium, copper,
-- zinc, iron ore, sponge iron, cast iron ingot; no lead traded). Same rule as 00304/00307/00311/00313: the price of a symbol and day is the
-- weighted average of its priced contracts (sum of the trade values / sum of the volumes, Rial per kg); rows with no trade are not used.
-- 72 prices for 70 symbols (each metal's symbols are filed under that metal: aluminium, copper, zinc, cast iron, and iron for rebar, billets,
-- slabs, sponge iron and iron ore). Two symbols are new: ingot 1000P-99 of Iran Aluminum (IAC-APAB991, ingot box) and coil rebar 7-RST34_2 of
-- Sahand Azar Asia Steel (FSAA-SW7049, rebar box). A symbol that traded is shown again if it was hidden. As in 00311/00313 the latest prices are
-- marked as changed now, so the «prices updated» SMS for the IME goes out 15 minutes later, between 08:00 and 22:00 Tehran time (only symbols
-- whose price differs from the previous close count, the rule of 00099).
WITH n (slug, metal, name_fa, name_en, group_fa, sort) AS (VALUES
  ('aluminum-ime-iac-apab991', 'aluminum', 'شمش 1000P-99 (آلومینیوم ایران(ایرالکو))', 'Ingot 1000P-99 (Iran Aluminum (IRALCO))', 'شمش آلومینیوم بورس کالا', 489),
  ('iron-ime-fsaa-sw7049-00', 'iron', 'میلگرد کلاف 7-RST34_2 (فولاد سهند آذر آسیا)', 'Coil Rebar 7-RST34_2 (Sahand Azar Asia Steel)', 'میلگرد بورس کالا', 1695)),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.name_en, n.sort, g.id, true
  FROM n
  JOIN market.metals m ON m.slug = n.metal
  JOIN market.product_categories c ON c.slug = 'intermediate'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT n.slug || '-ime', p.id, mk.id, 'IRR', 'kg', true, n.sort, true
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-alm-ap06101-ime', '2026-12-20', 8214132),
  ('aluminum-ime-alm-ap10151-ime', '2026-12-20', 8112975),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-20', 7983032),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-20', 7518916),
  ('aluminum-ime-iac-ap13001-ime', '2026-12-20', 7349838),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-20', 7406132),
  ('aluminum-ime-iac-apab991-ime', '2026-12-20', 7121934),
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-20', 1169333),
  ('aluminum-ime-ialc-alox-ime', '2026-12-20', 1375686),
  ('aluminum-ime-ialc-ap10151-ime', '2026-12-20', 7745352),
  ('cast-iron-ime-esc-cib-ime', '2026-12-20', 846000),
  ('copper-ime-nafa-oaccaal-ime', '2026-12-20', 26580455),
  ('copper-ime-nci-oaccaa-ime', '2026-12-20', 27836403),
  ('copper-ime-nci-oaccaal-ime', '2026-12-20', 27629273),
  ('copper-ime-nci-slg-ime', '2026-12-20', 41666),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-19', 30113424),
  ('iron-ime-aisc-bso824x-00-ime', '2026-12-19', 1030000),
  ('iron-ime-alco-ar10b38a-00-ime', '2026-12-19', 1656854),
  ('iron-ime-alco-arc15ca-00-ime', '2026-12-19', 1387980),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-19', 1253640),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-20', 1253640),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-19', 1343560),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-20', 1343560),
  ('iron-ime-bisc-pell-00-ime', '2026-12-20', 229917),
  ('iron-ime-bmis-dri-00-ime', '2026-12-20', 478733),
  ('iron-ime-bsc-dri-00-ime', '2026-12-20', 537100),
  ('iron-ime-chmi-oaioc-00-ime', '2026-12-20', 154942),
  ('iron-ime-chmi-pell-00-ime', '2026-12-20', 220228),
  ('iron-ime-ehs-oaioc-00-ime', '2026-12-20', 158219),
  ('iron-ime-eitc-oaioc-00-ime', '2026-12-20', 168852),
  ('iron-ime-froj-arck15b-00-ime', '2026-12-19', 1265000),
  ('iron-ime-froj-arck45b-00-ime', '2026-12-19', 1364000),
  ('iron-ime-fsaa-sw7049-00-ime', '2026-12-19', 1184413),
  ('iron-ime-fsio-oaiomfv-00-ime', '2026-12-20', 89099),
  ('iron-ime-fzi-pell-00-ime', '2026-12-20', 222241),
  ('iron-ime-ghir-dri-00-ime', '2026-12-20', 562907),
  ('iron-ime-ghz-pell-00-ime', '2026-12-20', 235929),
  ('iron-ime-gisd-dri-00-ime', '2026-12-20', 487585),
  ('iron-ime-golg-pell-00-ime', '2026-12-20', 235929),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-19', 1069895),
  ('iron-ime-khss-dribri-00-ime', '2026-12-20', 593822),
  ('iron-ime-ksc-bso494x-00-ime', '2026-12-19', 977611),
  ('iron-ime-ksco-sw6591-00-ime', '2026-12-19', 1404566),
  ('iron-ime-ksrc-lrenna1a-00-ime', '2026-12-19', 1128013),
  ('iron-ime-ksrc-lrnnea3b-00-ime', '2026-12-19', 1117329),
  ('iron-ime-ksrc-sw5532-00-ime', '2026-12-19', 1129023),
  ('iron-ime-ppig-oaioc-00-ime', '2026-12-20', 154419),
  ('iron-ime-pzb-sw5532-00-ime', '2026-12-19', 1156212),
  ('iron-ime-pzb-sw6532-00-ime', '2026-12-19', 1156212),
  ('iron-ime-shs-mreeeea3b-00-ime', '2026-12-19', 1122315),
  ('iron-ime-sjs-dri-00-ime', '2026-12-20', 539503),
  ('iron-ime-sks-dri-00-ime', '2026-12-20', 548093),
  ('iron-ime-snd-oaioc-00-ime', '2026-12-20', 144462),
  ('iron-ime-sscb-ssg09xroa-00-ime', '2026-12-19', 1069895),
  ('iron-ime-ssi-dri-00-ime', '2026-12-20', 557093),
  ('iron-ime-ysc-oaioc-00-ime', '2026-12-20', 150954),
  ('zinc-ime-brco-zif1-ime', '2026-12-20', 6583820),
  ('zinc-ime-caco-zif1-ime', '2026-12-20', 7007971),
  ('zinc-ime-imco-zie1-ime', '2026-12-20', 6987194),
  ('zinc-ime-imco-zif1-ime', '2026-12-20', 6830492),
  ('zinc-ime-ptz-zif1-ime', '2026-12-20', 7258888),
  ('zinc-ime-ptz-zii1-ime', '2026-12-20', 7258888),
  ('zinc-ime-rpz-zii1-ime', '2026-12-20', 7216999),
  ('zinc-ime-shz-zii1-ime', '2026-12-20', 6914332),
  ('zinc-ime-snrz-zie1-000-ime', '2026-12-20', 7206399),
  ('zinc-ime-sri-zie1-ime', '2026-12-20', 6872629),
  ('zinc-ime-srja-zie1-ime', '2026-12-20', 7258888),
  ('zinc-ime-tsk-zii1-ime', '2026-12-20', 7217558),
  ('zinc-ime-zrb-zic1-ime', '2026-12-20', 6684866),
  ('zinc-ime-zrb-zif1-ime', '2026-12-20', 6835827),
  ('zinc-ime-zrec-zii1-ime', '2026-12-20', 7158999),
  ('zinc-ime-zrgh-zic1-ime', '2026-12-20', 6650332);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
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
