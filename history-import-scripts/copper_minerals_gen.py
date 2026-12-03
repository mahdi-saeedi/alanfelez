# 00104: copper raw-material history (oxide ore, cement, sulphide concentrate; 27 products) from the client's Excel file (Toman/ton -> Rial/ton).
# Usage: python copper_minerals_gen.py <xlsx> <out.sql> <first column> <end column>  (columns of the 27 products, 0-based; run twice:
#   0 14 -> 00104, 14 27 -> 00105; one migration of 2 MB broke the integration tests, the others are 1 MB at most)
import sys, datetime, openpyxl
def j2g(jy,jm,jd):
    jy-=979;jm-=1;jd-=1
    jdn=365*jy+jy//33*8+(jy%33+3)//4
    for i in range(jm): jdn+=31 if i<6 else 30
    jdn+=jd
    gdn=jdn+79;gy=1600+400*(gdn//146097);gdn%=146097;leap=True
    if gdn>=36525:
        gdn-=1;gy+=100*(gdn//36524);gdn%=36524
        if gdn>=365: gdn+=1
        else: leap=False
    gy+=4*(gdn//1461);gdn%=1461
    if gdn>=366: leap=False;gdn-=1;gy+=gdn//365;gdn%=365
    ms=[31,29 if leap else 28,31,30,31,30,31,31,30,31,30,31];i=0
    while gdn>=ms[i]: gdn-=ms[i];i+=1
    return datetime.date(gy,i+1,gdn+1)
# (j2g copied from an8.py: importing an8 reads a scratchpad file)
xlsx, out, c0, c1 = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
ws = openpyxl.load_workbook(xlsx, data_only=True).active
rows = [r for r in ws.iter_rows(min_row=2, values_only=True) if r[0]]
series = ['copper-oxide-ore-' + x + '-free' for x in '0p5 0p6 0p7 0p8 0p9 1 1p1 1p2 1p3 1p4 1p5 1p6 1p7 1p8 1p9 2'.split()] +          ['copper-cement-' + x + '-free' for x in 'lt40 50 60 70 80'.split()] +          ['copper-sulfide-conc-' + x + '-free' for x in '20 21 22 23 24 25'.split()]
assert len(series) == len(rows[0]) - 1 == 27
COLS = list(range(c0, c1))
vals = []
for r in rows:
    d = j2g(*map(int, r[0].split('/')))
    for i in COLS:
        vals.append("  ('%s', '%s', %d)" % (series[i], d, round(r[i + 1]) * 10))
first, last = j2g(*map(int, rows[0][0].split('/'))), j2g(*map(int, rows[-1][0].split('/')))
INLIST = ', '.join("'%s'" % series[i] for i in COLS)
sql = f"""-- +goose Up
-- Copper raw-material price history from the client's Excel file «تاریخچه مواد معدنی مس» (client, 2026-12-03): oxide copper ore
-- (16 grades, 0.5 to 2 %), copper cement (5 grades) and sulphide copper concentrate (6 grades, 20 to 25 %), one price a day (part {c0 + 1}-{c1} of the 27 products), 1402/01/05 to 1405/09/11 ({first} to {last}), {len(rows)} days, {len(vals)} prices. The file
-- says Toman per ton; the series are in Rial per ton, so every price is multiplied by 10 (the file's fractions are rounded to a
-- whole Toman first). Daily jumps of about 11 % (the same days as in the aluminium file) (all products move together) are kept as they are
-- (owner's decision, as for the aluminium raw materials, 00103).
-- The prices that were on these {len(COLS)} series before are fake ones the owner typed in to check the site's look (owner,
-- 2026-12-03: «delete them»): they are rejected (status «rejected», the rows stay like any voided price), then the real prices are
-- written (a rejected price at the same time becomes the real one). Source «بازار», 12:00 Tehran. The latest prices are rebuilt
-- and kept out of the price SMS (updated_at three days ago, cursors moved up), like the scrap history.
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
WHERE s.id = p.series_id AND s.slug IN ({INLIST})
  AND p.status <> 'rejected';

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بازار' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
{',\n'.join(vals)}
) AS w(slug, d, price)
JOIN market.price_series s ON s.slug = w.slug
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, status = 'published', is_manual = true, source_id = EXCLUDED.source_id, reviewed_at = NULL;

DELETE FROM market.price_latest l USING market.price_series s
WHERE s.id = l.series_id AND s.slug IN ({INLIST});
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1),
       now() - interval '3 days'
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ({INLIST}) AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC;

UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: the old prices were fake and rejected on purpose, and staff can void any price in the admin.
SELECT 1;
"""
open(out, 'w', encoding='utf-8', newline='\n').write(sql)
print(len(vals), first, last)
