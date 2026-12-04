# 00201: price history of the two zinc ingots of the client's file galvanized_zinc_history.xlsx (Tehran agency, 99.97 % and 99.98 %). The file says Toman/ton, but the owner
# checked (2026-12-05): on 1405/09/11 (2026-12-02) 99.98 % was 742,500 Toman/kg, i.e. the file's 7,425,000 is Rial per kg already: values are loaded AS THEY ARE.
# Series zinc-ingot-99p97-free and zinc-ingot-99p98-free exist since 00048 (Rial/kg).
# Usage: python zinc_ingot_gen.py <xlsx> <outdir>
import sys, os, collections, openpyxl
xlsx, outdir = sys.argv[1], sys.argv[2]
per = 2
ws = openpyxl.load_workbook(xlsx, read_only=True)['History (long)']
rows = collections.OrderedDict()
SLUG = {'99.97': 'zinc-ingot-99p97-free', '99.98': 'zinc-ingot-99p98-free'}
for r in ws.iter_rows(min_row=2, values_only=True):
    if r[3] != 'Zinc Ingot': continue
    rows.setdefault(SLUG['99.97' if '99.97' in r[2] else '99.98'], {})[r[0].replace('/', '-')] = int(r[-1])
assert len(rows) == 2 and all(len(v) == 1605 for v in rows.values())
series = sorted(rows)
assert len(series) == 2
n = 201
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the two zinc ingots (99.97 % and 99.98 %, Tehran agency), of the market («بازار») from the client's file galvanized_zinc_history.xlsx (owner, 2026-12-05; Rial per kg, as the file says Toman/ton): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
-- (the file's numbers are already Rial per kg although it says Toman/ton: the owner checked 2026-12-02, 99.98 % = 742,500 Toman/kg = 7,425,000 Rial/kg). The prices that were on these series before are the test prices typed in to check the site's look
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
    suffix = '' if n == 201 else '_' + chr(ord('a') + (n - 201))  # 00126 _b ... would overflow after z: use the number instead
    name = '00201_zinc_ingots_history.sql'
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 201, 'series', len(series))
