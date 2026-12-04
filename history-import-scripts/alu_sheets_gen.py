# 00167-: the aluminium SHEETS of the client's CSV aluminum_products_history_long_en.csv that the site did not have (owner, 2026-12-04: «in the
# sheets, the file is the reference: it has history for them»): 69 new products in the group «ورق آلومینیوم» (00167) and their price history
# (00168-). The file's Persian names are used as they are. Toman per kg x 10 = Rial/kg. The 8 sheets already matched to site products (alu_gen.py)
# and the other products (billet, profile) are not touched here.
# Usage: python alu_sheets_gen.py <csv> <outdir> [products per file = 9]
import sys, re, csv, collections, os, json
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 9
MATCHED = ['Sheet 99% Pure Nord Arak Alloy 1100', 'Imported Alloy 5052', 'Imported Alloy 7075', 'Bright Imported Alloy 1000', 'Imported Alloy 6063',
           'Imported Alloy 2024', 'Colored Pars Aluminum/Nord Arak Alloy 3105', 'Marine-Grade Imported Alloy 5083']
raw = collections.OrderedDict(); fa = {}; cat = {}
for d, en, fa_name, c, unit, price in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    raw.setdefault(en, {})[d.replace('/', '-')] = int(price); fa[en] = fa_name; cat[en] = c
new = [en for en in raw if cat[en].startswith('Sheet') and not any(k in en for k in MATCHED)]
assert len(new) == 69, len(new)
slug_of = {en: 'aluminum-sheet-f%03d' % (i + 1) for i, en in enumerate(new)}
assert len(set(fa[en] for en in new)) == 69, 'duplicate Persian names'
rows = {slug_of[en] + '-free': {d: p * 10 for d, p in raw[en].items()} for en in new}
skipped = set()
# 00167: the products (active: they have a price history)
vals = ',\n'.join("  ('%s', '%s', 'intermediate', 'ورق آلومینیوم', 'free', false, %d)" % (slug_of[en], fa[en].replace("'", "''"), 470 + i) for i, en in enumerate(new))
prod = f"""-- +goose Up
-- {len(new)} aluminium sheets that the site did not have, from the client's price file (owner, 2026-12-04: in the sheets the file is the reference):
-- Nord Arak, Pars Aluminum and Pars Aluman Kar sheets by thickness and size, and a few special sheets (wood pattern, anodized, embossed, ribbed).
-- Names as in the file; group «ورق آلومینیوم» like the other sheets of 00040; sold in «بازار» (Rial per kg). Their history follows in 00168 onward.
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
WHERE s.product_id = p.id AND p.slug LIKE 'aluminum-sheet-f%'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug LIKE 'aluminum-sheet-f%'
  AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
"""
open(os.path.join(outdir, '00167_aluminum_sheets_from_file.sql'), 'w', encoding='utf-8', newline='\n').write(prod)
series = sorted(rows)
assert len(series) == 69 and all(len(v) == 1605 for v in rows.values())
n = 168
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the 69 aluminium sheets added by 00167, of the market («بازار») from the client's file aluminum_products_history_long_en.csv (owner, 2026-12-04; Toman per kg): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 168 else '_' + chr(ord('a') + (n - 168))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_aluminum_sheets_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 168, 'series', len(series))
