# 00125-00145: ribbed rebar (میلگرد آجدار) price history of the market («بازار»), from the client's long-format CSV
# rebar_price_history_long_en.csv (columns Date, Product (EN), Price (Rial/kg); Gregorian dates, Rial per kg like the site).
# Usage: python rebar_gen.py <csv> <outdir> [products per file = 14]
#   writes <outdir>/00125_rebar_history.sql, 00126_..., one file per 14 products (a migration over 2 MB broke the integration tests).
# The product of each CSV name is found by (size, producer, A2/A3, Factory/Tehran Agency) among the site's «میلگرد N <کارخانه> آجدار A3 کارخانه»
# products of migration 00057; the nine Rohina (روهینا) products are new (00124) and hidden.
import sys, re, csv, collections, os
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 14
EN = {'امیرکبیر':'Amirkabir','نیشابور':'Nishabur','شاهین بناب':'Shahin Bonab','کاوه تیکمه داش':'Kaveh Tikmeh Dash','پردیس':'Pardis','کاشان':'Kashan','شاهرود':'Shahroud','ظفر بناب':'Zafar Bonab','بافق یزد':'Bafq Yazd','هیربد':'Hirbad','ابهر':'Abhar','آناهیتا گیلان':'Anahita Gilan','درپاد تبریز':'Dorpad Tabriz','راد همدان':'Rad Hamedan','پرشین فولاد':'Persian Foolad','صبا فولاد زاگرس':'Saba Foolad Zagros','فایکو':'Fayko','میانه':'Miyaneh','آریان فولاد':'Arian Foolad','ذوب آهن اصفهان':'Zob Ahan Esfahan','ابرکوه':'Abarkuh','قائم':'Ghaem','جهان فولاد سیرجان':'Jahan Foolad Sirjan','کوثر اهواز':'Kosar Ahvaz','خلیج فارس':'Khalij Fars','فولاد سپهر ایرانیان':'Foolad Sepehr Iranian','نورد گرم سمنان':'Nourd Garm Semnan','روهینا':'Rohina'}
here = os.path.dirname(os.path.abspath(__file__))
t = open(os.path.join(here, '..', 'services', 'api', 'migrations', '00057_iron_products.sql'), encoding='utf-8').read()
pat = re.compile(r"^میلگرد (\d+) (.+?) آجدار (A\d)(?: (.+))?$")
site = {}
for slug, name in re.findall(r"\('(iron-mkt-\d+)', '([^']+)', 'intermediate', 'میلگرد آجدار', 'free'", t):
    sz, p, gr, ch = pat.match(name).groups()
    site[(int(sz), EN[p], gr, 'Tehran Agency' if ch == 'بنگاه تهران' else 'Factory')] = slug
assert len(site) == 278
ROHINA = {sz: 'iron-mkt-%04d' % (910 + i) for i, sz in enumerate([10, 12, 14, 16, 18, 20, 22, 25, 28])}
rows = collections.defaultdict(dict)
for d, name, _fa, price in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    m = re.match(r"Rebar (\d+)mm (.+) (A\d) (Factory|Tehran Agency)$", name)
    key = (int(m[1]), m[2], m[3], m[4])
    slug = ROHINA[key[0]] if key[1] == 'Rohina' else site[key]
    assert (key[1] == 'Rohina') == (key not in site)
    day = d.replace('/', '-')
    assert day not in rows[slug + '-free'], (slug, day)
    rows[slug + '-free'][day] = int(price)
series = sorted(rows)
assert len(series) == 287 and all(len(v) == 1605 for v in rows.values())
n = 125
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Ribbed rebar price history of the market («بازار») from the client's file rebar_price_history_long_en.csv (owner, 2026-12-04; found by the
-- owner): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
-- like the site (no conversion). The prices that were on these series before are the test prices typed in to check the site's look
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
    suffix = '' if n == 125 else '_' + chr(ord('a') + (n - 125))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_rebar_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 125, 'series', len(series))
