# 00118-00121: iron raw-material history (pellets, iron ore and concentrate, sponge iron; 49 products) from the client's Excel file (Toman/ton -> Rial/ton).
# Usage: python iron_minerals_gen.py <xlsx> <out.sql> <first> <end>  (the file's one sheet; the 49 products in the order of COLMAP below; four runs:
#   0 13 -> 00118, 13 26 -> 00119, 26 38 -> 00120, 38 49 -> 00121; a migration over 2 MB broke the integration tests, these are about 1 MB)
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
# (column of the file, site product): the file has no pellet for فولاد بافت, فولاد شادگان and ارفع (iron-raw-0002/0003/0007, hidden in 00117),
# and a second «صبانور» concentrate row (column 20) the site has no product for.
COLMAP = [(4, 1), (5, 4), (6, 5), (7, 6)] + [(c, c - 1) for c in range(9, 20)] + [(c, c - 2) for c in range(21, 55)]
series = ['iron-raw-%04d-free' % n for _, n in COLMAP]
assert len(series) == 49 and len(set(series)) == 49
COLS = list(range(c0, c1))
vals = []
for r in rows:
    d = j2g(*map(int, r[1].split('/')))
    assert str(d) == r[0].strftime('%Y-%m-%d')
    for i in COLS:
        vals.append("  ('%s', '%s', %d)" % (series[i], d, round(r[COLMAP[i][0]]) * 10))
first, last = j2g(*map(int, rows[0][1].split('/'))), j2g(*map(int, rows[-1][1].split('/')))
INLIST = ', '.join("'%s'" % series[i] for i in COLS)
sql = f"""-- +goose Up
-- Iron raw-material price history from the client's Excel file «تاریخچه مواد معدنی آهن» (client, 2026-12-04; the owner's friend gave it and the owner
-- confirmed it): pellets, iron ore and concentrate, sponge iron of 49 producers, one price a day (part {c0 + 1}-{c1} of the 49 products),
-- 1402/01/05 to 1405/09/13 ({first} to {last}), {len(rows)} days, {len(vals)} prices. The file says Toman per ton; the series are in Rial per ton, so every
-- price is multiplied by 10. The file says the daily prices are rebuilt from a base price, the world iron-ore index and the dollar rate,
-- not posted trades. The second «صبانور» concentrate row of the file has no product on the site and is not loaded.
-- The prices that were on these {len(COLS)} series before are fake ones the owner typed in to check the site's look (owner's
-- decision, as for the other metals): they are rejected (status «rejected», the rows stay like any voided price), then the real prices are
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
