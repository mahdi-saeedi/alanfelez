# 00164-: aluminium intermediate products (billet, sheet, profile) price history of the market («بازار»), from the client's CSV
# aluminum_products_history_long_en.csv (Date, Product (EN), Product (FA), Category, Unit, Price (Toman); Gregorian dates; the unit column says
# «Toman/piece» for billets but the owner confirmed (2026-12-04) that every price is Toman per kg). Toman x 10 = Rial/kg.
# The file's products were matched to the site's by hand (the PAIRS below, from the comparison the owner saw). Billet 7 inch: the file has four
# variants (Salco long, Alumtek, Iralco short, Iralco long) and the owner chose their average per day.
# Usage: python alu_gen.py <csv> <outdir> [products per file = 14]
import sys, re, csv, collections, os, json
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 14
PAIRS = [
 ('Series 4000 Size 30x30 thk 1mm', 'aluminum-profile-30-30-1-4000'), ('Series 4000 Size 20x20 thk 1mm', 'aluminum-profile-20-20-1-4000'),
 ('Series 4000 Size 100x40 thk 1mm', 'aluminum-profile-100-40-1-4000'), ('Series 4000 Size 40x100 thk 1.8mm', 'aluminum-profile-100-40-1p8-4000'),
 ('Series 4000 Size 40x40 thk 2mm', 'aluminum-profile-40-40-2-4000'), ('Series 4000 Size 40x80 thk 3mm', 'aluminum-profile-80-40-3-4000'),
 ('Series 6000 Size 60x40 thk 1.8mm', 'aluminum-profile-60-40-1p8-6000'), ('Series 6000 Size 80x80 thk 2mm', 'aluminum-profile-80-80-2-6000'),
 ('Series 6000 Size 100x40 thk 2mm', 'aluminum-profile-100-40-2-6000'), ('Series 6000 Size 100x100 thk 2mm', 'aluminum-profile-100-100-2-6000'),
 ('Series 6000 Size 60x40 thk 3mm', 'aluminum-profile-60-40-3-6000'), ('Series 6000 Size 20x40 thk 3mm', 'aluminum-profile-20-40-3-6000'),
 ('Iralco Alloy 6063 6in Long', 'aluminum-billet-6-6063'), ('Salco Alloy 6063 11in', 'aluminum-billet-11-6063'), ('Iralco Alloy 6063 8in', 'aluminum-billet-8-6063'),
 ('Iralco Alloy 6063 5in', 'aluminum-billet-5-6063'), ('Unspecified Alloy 6063 7in', 'aluminum-billet-dc-6063'),
 ('Sheet 99% Pure Nord Arak Alloy 1100', 'aluminum-sheet-1100-99'), ('Imported Alloy 5052', 'aluminum-sheet-5052-imp'), ('Imported Alloy 7075', 'aluminum-sheet-7075-imp'),
 ('Bright Imported Alloy 1000', 'aluminum-sheet-1000-shiny'), ('Imported Alloy 6063', 'aluminum-sheet-6063'), ('Imported Alloy 2024', 'aluminum-sheet-2024-imp'),
 ('Colored Pars Aluminum/Nord Arak Alloy 3105', 'aluminum-sheet-3105-color'), ('Marine-Grade Imported Alloy 5083', 'aluminum-sheet-5083'),
]
BILLET7 = ['Salco Alloy 6063 7in Long 600cm', 'Alumtek Alloy 6063 7in Long+Short', 'Iralco Alloy 6063 7in Short 61cm', 'Iralco Alloy 6063 7in Long 600cm']
raw = collections.defaultdict(dict)  # EN name -> {day: Toman}
for d, en, fa, cat, unit, price in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    raw[en][d.replace('/', '-')] = int(price)
def one(key):
    c = [en for en in raw if key in en]
    assert len(c) == 1, (key, c)
    return c[0]
rows = {}
for key, slug in PAIRS:
    rows[slug + '-free'] = {d: p * 10 for d, p in raw[one(key)].items()}
b7 = [raw[one(k)] for k in BILLET7]
assert all(set(x) == set(b7[0]) for x in b7)
rows['aluminum-billet-7-6063-free'] = {d: round(sum(x[d] for x in b7) * 10 / 4) for d in b7[0]}
skipped = set()
series = sorted(rows)
assert len(series) == 26 and all(len(v) == 1605 for v in rows.values()) and all(len(v) == 1605 for v in rows.values())
n = 164
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of aluminium intermediate products (billet, sheet, profile) of the market («بازار») from the client's file aluminum_products_history_long_en.csv (owner, 2026-12-04; Toman per kg, billet 7 inch = the average of the file's four variants): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 164 else '_' + chr(ord('a') + (n - 164))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_aluminum_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 164, 'series', len(series))
