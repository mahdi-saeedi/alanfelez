# 00220-: aluminium tubes + angles and brass strips + sheets, history from four client files (owner, 2026-12-05); cleanup of products without price.
# Files (Toman per kg, x 10 = Rial/kg; the «Price (Toman)» column is the history, angles' price_low/high/midpoint are only today's range and are ignored):
#   tubes  : 288 file products = 87 sizes x 3 alloys, of 3 m or 6 m with identical prices -> 261 NEW products (size x alloy) in three groups by alloy (the 88 old brandless tubes are hidden)
#   angles : 41 products, all on the site (slug of 00040, '-ribbed' for the ribbed ones)
#   strips : 24 brass strips, all on the site; only the 10 squares without history get it (the 14 others already have the first brass file's history)
#   sheets : 9 brass sheets 65b/70b 1-5 mm, all on the site and without history
# Cleanup (00220): aluminium box sections («قوطی», same thing as profiles) removed, the 3 aluminium sheets and the 15 brandless copper pipes hidden.
# Usage: python alu_brass2_gen.py <tubes.csv> <angles.csv> <strips.csv> <sheets.csv> <outdir> [products per file = 9]
import sys, re, csv, os, collections
tubes_p, angles_p, strips_p, sheets_p, outdir = sys.argv[1:6]
per = int(sys.argv[6]) if len(sys.argv) > 6 else 9
num = lambda s: s.replace('.', 'p')

def load(path, name_i=2):
    raw = collections.OrderedDict(); meta = {}
    for x in csv.DictReader(open(path, encoding='utf-8-sig')):
        k = x['Product (FA)']
        raw.setdefault(k, {})[x['Date'].replace('/', '-')] = int(x['Price (Toman)']) * 10
        meta[k] = x
    assert all(len(v) == 1605 for v in raw.values()), path
    return raw, meta

# ---- tubes (new products)
traw0, tmeta0 = load(tubes_p)
assert len(traw0) == 288
ALLOYS = {'Alloy 6000': '6000', 'Alloy 6061': '6061', 'Alloy 6063': '6063'}
# Length does not matter (owner, 2026-12-05): a size in 3 m and in 6 m has the same price every day, so it is ONE product (od x thickness x alloy).
traw = collections.OrderedDict(); tmeta = {}; tslug = {}
for n, x in tmeta0.items():
    key = 'لوله آلومینیوم قطر خارجی %s ضخامت %s میلیمتر آلیاژ %s' % (x['Outer Diameter (mm)'], x['Thickness (mm)'], ALLOYS[x['Alloy']])
    if key in traw: assert traw[key] == traw0[n], key
    else: traw[key] = traw0[n]; tmeta[key] = x
    tslug[key] = 'aluminum-pipe-%s-%s-%s' % (x['Outer Diameter (mm)'], num(x['Thickness (mm)']), ALLOYS[x['Alloy']])
assert len(traw) == 261 and len(set(tslug.values())) == 261
tnames = sorted(traw, key=lambda n: (ALLOYS[tmeta[n]['Alloy']], float(tmeta[n]['Outer Diameter (mm)']), float(tmeta[n]['Thickness (mm)'])))
grp = lambda n: 'لوله آلومینیوم آلیاژ ' + ALLOYS[tmeta[n]['Alloy']]
gvals = ',\n'.join("       ('لوله آلومینیوم آلیاژ %s', 'Aluminium tube alloy %s', %d)" % (a, a, 30 + i) for i, a in enumerate(sorted(ALLOYS.values())))
pvals = ',\n'.join("  ('%s', '%s', 'intermediate', '%s', 'free', false, %d)" % (tslug[n], n.replace("'", "''"), grp(n), 1000 + i) for i, n in enumerate(tnames))

# ---- angles (existing)
araw, ameta = load(angles_p)
assert len(araw) == 41
aslug = {n: 'aluminum-angle-%s-%s%s' % (x['size'].replace('x', '-'), num(x['thickness']), '-ribbed' if x['angle_type'] == 'Ribbed' else '') for n, x in ameta.items()}
assert len(set(aslug.values())) == 41
A_EXIST = set(re.findall(r"'(aluminum-angle-[a-z0-9-]*)'", open(os.path.join(outdir, '00040_aluminum_products.sql'), encoding='utf-8').read()))
print('angles missing on site:', sorted(set(aslug.values()) - A_EXIST))

# ---- brass strips (existing squares only) and sheets
sraw, smeta = load(strips_p)
assert len(sraw) == 24
SQUARES = {'7x7', '8x8', '9x9', '10x10', '12x12', '15x15', '20x20', '25x25', '30x30', '40x40'}
sslug = {n: 'brass-strip-' + x['size'] for n, x in smeta.items() if x['size'] in SQUARES}
assert len(sslug) == 10
hraw, hmeta = load(sheets_p)
assert len(hraw) == 9
hslug = {n: 'brass-sheet-%s-%s' % (x['thickness'], x['alloy'].lower()) for n, x in hmeta.items()}
B_EXIST = set(re.findall(r"'(brass-(?:strip|sheet)-[a-z0-9-]*)'", open(os.path.join(outdir, '00053_brass_products.sql'), encoding='utf-8').read()))
print('brass missing on site:', sorted((set(sslug.values()) | set(hslug.values())) - B_EXIST))

# ---- 00220 cleanup
clean = """-- +goose Up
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
"""
open(os.path.join(outdir, '00220_aluminum_cleanup_hide_unpriced.sql'), 'w', encoding='utf-8', newline='\n').write(clean)

# ---- 00221 tube products
prod = f"""-- +goose Up
-- 261 aluminium tubes from the client's file (owner, 2026-12-05): 87 sizes x 3 alloys (6000 / 6061 / 6063); length does not matter (3 m and 6 m have the same prices), names like the site's tubes + the alloy, in three groups by alloy,
-- sold in «بازار» (Rial per kg). History follows in 00222 onward. Additive only (ON CONFLICT DO NOTHING).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, g.name_fa, g.name_en, g.sort
FROM market.metals m JOIN market.product_categories c ON c.slug = 'intermediate',
     (VALUES
{gvals}) AS g (name_fa, name_en, sort)
WHERE m.slug = 'aluminum'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, category, group_fa, market, is_base, sort) AS (VALUES
{pvals}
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
WHERE s.product_id = p.id AND p.slug ~ '^aluminum-pipe-[0-9]+-[0-9p]+-(6000|6061|6063)$'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug ~ '^aluminum-pipe-[0-9]+-[0-9p]+-(6000|6061|6063)$'
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00221_aluminum_tubes_by_alloy.sql'), 'w', encoding='utf-8', newline='\n').write(prod)

# ---- history files
rows = {}
for n in tnames: rows[tslug[n] + '-free'] = traw[n]
for n in araw: rows[aslug[n] + '-free'] = araw[n]
for n, s in sslug.items(): rows[s + '-free'] = sraw[n]
for n in hraw: rows[hslug[n] + '-free'] = hraw[n]
order = [tslug[n] + '-free' for n in tnames] + sorted(aslug[n] + '-free' for n in araw) + sorted(s + '-free' for s in sslug.values()) + sorted(hslug[n] + '-free' for n in hraw)
label = lambda s: 'tubes' if 'aluminum-pipe' in s else 'angles' if 'aluminum-angle' in s else 'brass'
# one batch never mixes the kinds, so the file names say what is inside
batches = []
for kind in ('tubes', 'angles', 'brass'):
    ss = [s for s in order if label(s) == kind]
    for i in range(0, len(ss), per): batches.append((kind, ss[i:i + per]))
n_file = 222
cnt = collections.Counter()
for kind, part in batches:
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of {len(part)} {'aluminium tubes' if kind == 'tubes' else 'aluminium angles' if kind == 'angles' else 'brass strips / sheets'}, of the market («بازار») from the client's file of 2026-12-05 (owner; Toman per kg): one price for every calendar day
-- from {first} to {last} ({len(part) * 1605} prices), Rial per kg (the file is in Toman: x 10). The prices that were on these series before (none, or test prices typed in
-- to check the site's look, owner's decision of 2026-11-20) are rejected (status «rejected», the rows stay like any voided price), then the real prices are written (a
-- rejected price on the same day becomes the real one). Source «بازار», 12:00 Tehran. The latest prices are rebuilt and kept out of the price SMS (updated_at three days ago,
-- cursors moved up).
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
    cnt[kind] += 1
    name = '%05d_%s_history_%02d.sql' % (n_file, {'tubes': 'aluminum_tubes', 'angles': 'aluminum_angles', 'brass': 'brass_strips_sheets'}[kind], cnt[kind])
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n_file += 1
print('history files', n_file - 222, 'series', len(order), 'last', n_file - 1)
