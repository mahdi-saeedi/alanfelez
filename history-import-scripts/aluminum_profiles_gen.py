# 00261-00263: aluminium profiles, mesh and sheets (white / plated) from the client's file aluminum_profiles_sheets_history.xlsx (owner, 2026-12-05; Toman per kg x 10 = Rial/kg).
# 13 products: the 9 placeholder profiles of 00xxx (demo prices «demo», owner will give real ones) get the real history (their demo prices are rejected), and 4 are new:
# «پروفیل اختصاصی استاندارد», «توری پلیسه تبدیلی», «ورق سفید», «ورق آبکاری». The last day equals the file's «Today Price».
# Usage: python aluminum_profiles_gen.py <xlsx> <outdir>
import sys, os, collections, openpyxl
xlsx, outdir = sys.argv[1:3]
EXIST = {
    'Aluminum Profile Convert White': 'aluminum-profile-white-conv',
    'Aluminum Profile Convert Mesh-Used': 'aluminum-profile-conv-screen',
    'Aluminum Profile Convert White Inner-Color': 'aluminum-profile-white-conv-in-paint',
    'Aluminum Profile Convert White Labeled': 'aluminum-profile-white-conv-label',
    'Aluminum Profile Convert Special': 'aluminum-profile-custom-conv',
    'Aluminum Profile Convert Plated': 'aluminum-profile-plated-conv',
    'Aluminum Profile Standard White': 'aluminum-profile-white-std',
    'Aluminum Profile Standard Plated': 'aluminum-profile-plated-std',
    'Aluminum Profile Standard White Labeled': 'aluminum-profile-white-std-label',
}
NEW = {  # EN -> (slug, group or None)
    'Aluminum Profile Standard Special': ('aluminum-profile-custom-std', None),
    'Aluminum Mesh Burr-Strip (Convert)': ('aluminum-mesh-burr-conv', None),
    'Aluminum Sheet White': ('aluminum-sheet-white', 'ورق آلومینیوم'),
    'Aluminum Sheet Plated': ('aluminum-sheet-plated', 'ورق آلومینیوم'),
}
wb = openpyxl.load_workbook(xlsx, read_only=True)
fa = {}; rows = {}
for r in wb['Daily History'].iter_rows(min_row=2, values_only=True):
    assert r[4] == 'Toman/kg'
    fa[r[2]] = r[1]
    rows.setdefault(r[2], {})[r[0].replace('/', '-')] = int(r[5]) * 10
assert len(rows) == 13 and all(len(v) == 1605 for v in rows.values())
slug = {en: EXIST[en] for en in EXIST}
slug.update({en: v[0] for en, v in NEW.items()})
assert set(slug) == set(rows)
q = lambda s: s.replace("'", "''")
vals = ',\n'.join("  ('%s', '%s', 'intermediate', %s, 'free', false, %d)" % (v[0], q(fa[en]), "'%s'" % v[1] if v[1] else 'NULL', 1300 + i) for i, (en, v) in enumerate(NEW.items()))
prod = f"""-- +goose Up
-- 4 aluminium products that the client's file aluminum_profiles_sheets_history.xlsx has and the site did not (owner, 2026-12-05): «پروفیل اختصاصی استاندارد», «توری پلیسه تبدیلی»,
-- and the sheets «ورق سفید» / «ورق آبکاری» (group «ورق آلومینیوم»). Names as in the file, sold in «بازار» (Rial per kg). History follows in 00262-00263.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
{vals}
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'aluminum'
  JOIN market.product_categories c ON c.slug = n.category
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort)
SELECT n.slug || '-' || n.market, p.id, mk.id, 'IRR', 'kg', n.is_base, n.sort
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = n.market
ON CONFLICT DO NOTHING;

-- +goose Down
-- Only rows that never got a price.
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug IN ({', '.join("'%s'" % v[0] for v in NEW.values())})
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ({', '.join("'%s'" % v[0] for v in NEW.values())})
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00261_aluminum_profiles_and_sheets_products.sql'), 'w', encoding='utf-8', newline='\n').write(prod)
series = {slug[en] + '-free': rows[en] for en in rows}
order = sorted(series)
parts = [order[:7], order[7:]]
for k, part in enumerate(parts):
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, series[s][d]) for s in part for d in sorted(series[s]))
    inl = ', '.join("'%s'" % s for s in part)
    sql = f"""-- +goose Up
-- Price history of {len(part)} aluminium profiles / mesh / sheets, of the market («بازار») from the client's file aluminum_profiles_sheets_history.xlsx (owner, 2026-12-05; Toman per kg):
-- part {k + 1} of 2, one price for every calendar day from 2021-11-29 to 2026-12-02 ({len(part) * 1605} prices), Rial per kg (the file is in Toman: x 10). The placeholder profiles
-- had fake demo prices (source «demo»): they are rejected with every other earlier price (status «rejected», the rows stay like any voided price), then the real prices are
-- written. Source «بازار», 12:00 Tehran. The latest prices are rebuilt and kept out of the price SMS (updated_at three days ago, cursors moved up).
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
WHERE s.id = p.series_id AND s.slug IN ({inl})
  AND p.status <> 'rejected';

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
{vals}
) AS w(slug, d, price)
JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s
WHERE s.id = l.series_id AND s.slug IN ({inl});
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now() - interval '3 days'
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ({inl}) AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: the old prices were rejected on purpose, and staff can void any price in the admin.
SELECT 1;
"""
    open(os.path.join(outdir, '%05d_aluminum_profiles_and_sheets_history_%02d.sql' % (262 + k, k + 1)), 'w', encoding='utf-8', newline='\n').write(sql)
print('ok', len(series), 'series', sum(len(v) for v in series.values()), 'prices')
