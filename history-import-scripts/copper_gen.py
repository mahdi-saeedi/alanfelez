# 00176-: copper intermediates (cables, strips, sheets, pipes) from the client's file copper_products_history_long_en.csv (owner, 2026-12-05:
# «load all of them per kg»: the file's labels (branch/m/sheet) are ignored, the numbers are Toman per kg x 10 = Rial/kg).
# 64 products already on the site (47 cables, 7 strips, 10 sheets: slugs of 00042/00044) only get history; 65 are new (6 cables, 6 sheets,
# 53 branded pipes); the 15 brandless pipes of 00042 get no history (not the same products as the file's branded ones).
# Usage: python copper_gen.py <csv> <outdir> [products per file = 9]
import sys, re, csv, collections, os
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 9
raw = collections.OrderedDict(); fa = {}; cat = {}; brand = {}
for d, en, fa_name, c, b, unit, price in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    raw.setdefault(fa_name, {})[d.replace('/', '-')] = int(price); fa[fa_name] = fa_name; cat[fa_name] = c; brand[fa_name] = b
assert len(raw) == 129
num = lambda s: s.replace('.', 'p').replace('+', '-')
EXIST = set(re.findall(r"'(copper-(?:cable|strip|sheet)-[a-z0-9-]*)'", open(os.path.join(outdir, '00042_copper_products.sql'), encoding='utf-8').read() + open(os.path.join(outdir, '00044_copper_names_sheets.sql'), encoding='utf-8').read()))
slug_of = {}; new = []  # new: (slug, name, group, sort)
pipe_i = 0
for n in raw:
    c = cat[n]
    if c == 'Copper Stranded Cable':
        m = re.match(r'کابل افشان (\S+) \* (\d+) ', n); s = 'copper-cable-%sx%s' % (m[2], num(m[1]))
        if s not in EXIST: new.append((s, 'کابل افشان %s*%s' % (m[2], m[1]), 'کابل مسی'))
    elif c == 'Copper Strip':
        m = re.match(r'تسمه مسی (\d+) (\d+) ', n); s = 'copper-strip-%s-%s' % (m[1], m[2]); assert s in EXIST
    elif c == 'Copper Sheet':
        m = re.search(r'ضخامت (\S+) سایز', n); s = 'copper-sheet-%s-2000-660' % num(m[1])
        if s not in EXIST: new.append((s, 'ورق مسی با ضخامت %s و سایز 2000*660' % m[1], 'ورق مسی'))
    else:
        pipe_i += 1; s = 'copper-pipe-f%03d' % pipe_i; new.append((s, n, 'لوله مسی'))
    slug_of[n] = s
print(len(EXIST), len(new), collections.Counter(s.split("-")[1] for s,_,_ in new)); assert len(new) == 65
rows = {slug_of[n] + '-free': {d: p * 10 for d, p in raw[n].items()} for n in raw}
vals = ',\n'.join("  ('%s', '%s', 'intermediate', '%s', 'free', false, %d)" % (s, nm.replace("'", "''"), g, 700 + i) for i, (s, nm, g) in enumerate(new))
prod = f"""-- +goose Up
-- {len(new)} copper intermediate products that the site did not have, from the client's price file copper_products_history_long_en.csv (owner, 2026-12-05):
-- 6 stranded cables and 6 sheets (thicknesses) of the lists of 00042/00044, and 53 pipes by brand (Mehr Asl, Bahner, Babak) with size, thickness and length
-- as the file names them. Groups «کابل مسی», «ورق مسی», «لوله مسی» of 00042/00044; sold in «بازار» (Rial per kg). History follows in 00177 onward.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
{vals}
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'copper'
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
WHERE s.product_id = p.id AND (p.slug LIKE 'copper-pipe-f%' OR p.slug IN ({', '.join("'%s'" % s for s, nm, g in new if not s.startswith('copper-pipe-f'))}))
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE (p.slug LIKE 'copper-pipe-f%' OR p.slug IN ({', '.join("'%s'" % s for s, nm, g in new if not s.startswith('copper-pipe-f'))}))
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00176_copper_products_from_file.sql'), 'w', encoding='utf-8', newline='\n').write(prod)
series = sorted(rows)
assert len(series) == 129 and all(len(v) == 1605 for v in rows.values())
n = 177
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the 129 copper products (cables, strips, sheets, pipes; new ones added by 00176), of the market («بازار») from the client's file copper_products_history_long_en.csv (owner, 2026-12-05; Toman per kg): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 177 else '_' + chr(ord('a') + (n - 177))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_copper_products_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 177, 'series', len(series))
