# 00203-: brass intermediate products (pipes, sheets, round bars, strips) from the client's file brass_products_history_long_en.csv (owner, 2026-12-05).
# The file labels its units Toman/m and Toman/sheet, but the prices do not depend on weight or size (all pipes 2,240,000, bars ~2.23 M, strips ~2.235 M, sheets by alloy
# 65b 3.10 M and 70b 3.25 M): they are Toman PER KG (the site's series are kg), x 10 = Rial/kg.
# 102 file products are on the site already (slugs of 00053: 18 pipes, 55 rods, 14 strips, 15 sheets) and only get history; the rest are new strips (00203).
# The site's squares (7x7 ... 40x40) and the 9 sheets of 65b/70b thick 1-5 mm that the file lacks stay as they are (no history).
# Usage: python brass_gen.py <csv> <outdir> [products per file = 9]
import sys, re, csv, collections, os
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 9
raw = collections.OrderedDict(); cat = {}
for x in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    raw.setdefault(x[2], {})[x[0].replace('/', '-')] = int(x[-1]); cat[x[2]] = x[3]
assert len(raw) == 127 and all(len(v) == 1605 for v in raw.values())
num = lambda s: s.replace('.', 'p')
EXIST = set(re.findall(r"'(brass-(?:pipe|rod|strip|sheet)-[a-z0-9-]*)'", open(os.path.join(outdir, '00053_brass_products.sql'), encoding='utf-8').read()))
slug_of = {}; new = []
for n in raw:
    c = cat[n]
    if c == 'Brass Pipe': m = re.search(r'سایز (\d+)/(\d+)', n); s = 'brass-pipe-%s-%s' % m.groups()
    elif c == 'Brass Round Bar': m = re.search(r'قطر (\d+)', n); s = 'brass-rod-' + m[1]
    elif c == 'Brass Strip':
        m = re.search(r'(\d+)x(\d+)', n); s = 'brass-strip-%sx%s' % (m[2], m[1])
        if s not in EXIST: new.append((s, 'تسمه برنجی %s*%s' % (m[2], m[1]), 'تسمه برنجی'))
    else:
        m = re.search(r'ضخامت (\S+) میلیمتر آلیاژ (\d+b)', n); s = 'brass-sheet-%s-%s' % (num(m[1]), m[2])
    if c != 'Brass Strip': assert s in EXIST, s
    slug_of[n] = s
print(len(EXIST), len(new), collections.Counter(cat.values()))
assert len(set(slug_of.values())) == 127
rows = {slug_of[n] + '-free': {d: p * 10 for d, p in raw[n].items()} for n in raw}
vals = ',\n'.join("  ('%s', '%s', 'intermediate', '%s', 'free', false, %d)" % (s, nm, g, 560 + i) for i, (s, nm, g) in enumerate(new))
prod = f"""-- +goose Up
-- {len(new)} brass strips that the site did not have, from the client's price file brass_products_history_long_en.csv (owner, 2026-12-05): width*thickness like the
-- site's other strips of 00053 (the file writes thickness x width). Group «تسمه برنجی»; sold in «بازار» (Rial per kg). History follows in 00204 onward.
-- Additive only (ON CONFLICT DO NOTHING).
WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
{vals}
),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id
  FROM n
  JOIN market.metals m ON m.slug = 'brass'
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
WHERE s.product_id = p.id AND p.slug IN ({', '.join("'%s'" % s for s, nm, g in new)})
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug IN ({', '.join("'%s'" % s for s, nm, g in new)})
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00203_brass_strips_from_file.sql'), 'w', encoding='utf-8', newline='\n').write(prod)
series = sorted(rows)
assert len(series) == 127 and all(len(v) == 1605 for v in rows.values())
n = 204
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the 129 brass products (pipes, sheets, rods, strips; new strips added by 00203), of the market («بازار») from the client's file brass_products_history_long_en.csv (owner, 2026-12-05; Toman per kg): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 204 else '_' + chr(ord('a') + (n - 204))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_brass_products_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 204, 'series', len(series))
