# 00202: price history of the three lead products the site already has (lead-sheet-1mm-free, lead-sheet-2mm-free, lead-ingot-workshop-free) from the client's file
# lead_products_history.xlsx (owner, 2026-12-05). Toman per kg x 10 = Rial/kg (checked: 440,000 Toman/kg for the workshop ingot fits the zinc ingot at 742,500 and the LME ratio).
# The file's 4th row «شمش سرب کارگاهی (تومن/تن)» has exactly the numbers of the per-kg row (a duplicate with a wrong label): not loaded.
# Usage: python lead_gen.py <xlsx> <outdir>
import sys, os, collections, openpyxl
xlsx, outdir = sys.argv[1], sys.argv[2]
per = 3
ws = openpyxl.load_workbook(xlsx, read_only=True)['History (long)']
rows = collections.OrderedDict()
SLUG = {'ورق سربی 1 میلیمتر بنگاه تهران': 'lead-sheet-1mm-free', 'ورق سربی 2 میلیمتر بنگاه تهران': 'lead-sheet-2mm-free', 'شمش سرب کارگاهی (تومن/کیلوگرم)': 'lead-ingot-workshop-free'}
for r in ws.iter_rows(min_row=2, values_only=True):
    if r[2] not in SLUG: continue
    rows.setdefault(SLUG[r[2]], {})[r[0].replace('/', '-')] = int(r[-1]) * 10
assert len(rows) == 3 and all(len(v) == 1605 for v in rows.values())
series = sorted(rows)
assert len(series) == 3
n = 202
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the three lead products (sheets 1 and 2 mm, workshop ingot), of the market («بازار») from the client's file lead_products_history.xlsx (owner, 2026-12-05; Toman per kg): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 202 else '_' + chr(ord('a') + (n - 202))  # 00126 _b ... would overflow after z: use the number instead
    name = '00202_lead_products_history.sql'
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 202, 'series', len(series))
