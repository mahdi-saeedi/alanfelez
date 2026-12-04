# 00192-: «ورق گالوانیزه» by FACTORY from the client's file galvanized_zinc_history.xlsx (owner, 2026-12-05: «categories of galvanized sheet by the file, rebuilt by factory»):
# 69 new products in four groups (Shahr-e Kord, Kashan, Haft Almas, Shahriyar Tabriz), Toman per kg x 10 = Rial/kg. The 22 brandless galvanized sheets of 00048 are hidden
# (they have no price) and their group is deleted. The two zinc ingots of the file wait for the owner (their numbers look like Rial/kg, not Toman/ton).
# Usage: python zinc_gen.py <xlsx> <outdir> [products per file = 9]
import sys, re, os, collections, openpyxl
xlsx, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 9
ws = openpyxl.load_workbook(xlsx, read_only=True)['History (long)']
raw = collections.OrderedDict(); meta = {}
for r in ws.iter_rows(min_row=2, values_only=True):
    d, en, fa_name, c, b, t, w = r[0], r[1], r[2], r[3], r[4], r[5], r[6]
    if c != 'Galvanized Sheet': continue
    raw.setdefault(fa_name, {})[d.replace('/', '-')] = int(r[-1]); meta[fa_name] = (b, str(t), str(w))
assert len(raw) == 69 and all(len(v) == 1605 for v in raw.values()), len(raw)
FACT = collections.OrderedDict([('Shahr-e Kord', ('شهرکرد', 'shahrekord')), ('Kashan', ('کاشان', 'kashan')), ('Haft Almas', ('هفت الماس', 'haftalmas')), ('Shahriyar Tabriz', ('شهریار تبریز', 'shahriyar'))])
num = lambda x: x.replace('.', 'p')
slug_of = {n: 'zinc-galv-%s-%s-%s' % (FACT[meta[n][0]][1], num(meta[n][1]), meta[n][2]) for n in raw}
assert len(set(slug_of.values())) == 69
rows = {slug_of[n] + '-free': {d: p * 10 for d, p in raw[n].items()} for n in raw}
names = list(raw)
vals = ',\n'.join("  ('%s', '%s', 'intermediate', 'ورق گالوانیزه %s', 'free', false, %d)" % (slug_of[n], n.replace("'", "''"), FACT[meta[n][0]][0], 800 + i) for i, n in enumerate(names))
gvals = ',\n'.join("       ('ورق گالوانیزه %s', 'Galvanised sheet %s', %d)" % (fa, en, 11 + i) for i, (en, (fa, sl)) in enumerate(FACT.items()))
prod = f"""-- +goose Up
-- «ورق گالوانیزه» by factory, as the client's file galvanized_zinc_history.xlsx has it (owner, 2026-12-05): four groups (Shahr-e Kord, Kashan, Haft Almas, Shahriyar Tabriz)
-- and the 69 products of the file in them, names as in the file, sold in «بازار» (Rial per kg). Their history follows in 00193 onward.
-- The 22 brandless galvanized sheets of 00048 never had a price: they are hidden (rows stay) and their group «ورق گالوانیزه» is deleted (products stay ungrouped).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, g.name_fa, g.name_en, g.sort
FROM market.metals m JOIN market.product_categories c ON c.slug = 'intermediate',
     (VALUES
{gvals}) AS g (name_fa, name_en, sort)
WHERE m.slug = 'zinc'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
{vals}
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'zinc'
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

UPDATE market.products SET active = false, updated_at = now() WHERE slug LIKE 'zinc-galv-sheet-%';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug LIKE 'zinc-galv-sheet-%';
DELETE FROM market.product_groups g USING market.metals m
WHERE g.metal_id = m.id AND m.slug = 'zinc' AND g.name_fa = 'ورق گالوانیزه';

-- +goose Down
-- Only rows that never got a price (the old hidden products stay hidden).
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug LIKE 'zinc-galv-%' AND p.slug NOT LIKE 'zinc-galv-sheet-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug LIKE 'zinc-galv-%' AND p.slug NOT LIKE 'zinc-galv-sheet-%'
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00192_zinc_galvanized_by_factory.sql'), 'w', encoding='utf-8', newline='\n').write(prod)
series = sorted(rows)
assert len(series) == 69 and all(len(v) == 1605 for v in rows.values())
n = 193
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the 129 galvanized sheets added by 00192, of the market («بازار») from the client's file galvanized_zinc_history.xlsx (owner, 2026-12-05; Toman per kg): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
-- (the file is in Toman: × 10). The prices that were on these series before are the test prices typed in to check the site's look
-- (owner's decision of 2026-11-20 to clear test prices before the real history): they are rejected (status «rejected», the rows stay
-- like any voided price), then the real prices are written (a rejected price on the same day becomes the real one). Source «بازار»,
-- 12:00 Tehran. The latest prices are rebuilt and kept out of the price SMS (updated_at three days ago, cursors moved up).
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
-- Nothing: the old prices were test prices and rejected on purpose, and staff can void any price in the admin.
SELECT 1;
"""
    suffix = '' if n == 193 else '_' + chr(ord('a') + (n - 193))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_galvanized_sheets_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 193, 'series', len(series))
