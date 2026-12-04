# 00147-: the other iron intermediate products (sheet, pipe, angle, I-beam, channel, strip, plain rebar) price history of the market («بازار»),
# from the client's CSV extra_products_history_long_en.csv (Date, Product (EN), Product (FA), Unit, Price (Toman) per kg; Gregorian dates).
# The file's products were matched to the site's by name (extra_match3.py → extra_pairs.json, the «pairs» list); Toman × 10 = Rial/kg.
# Usage: python extra_gen.py <csv> <outdir> [products per file = 14]
import sys, re, csv, collections, os, json
csv_path, outdir = sys.argv[1], sys.argv[2]
per = int(sys.argv[3]) if len(sys.argv) > 3 else 14
here = os.path.dirname(os.path.abspath(__file__))
pairs = json.load(open(os.path.join(here, 'extra_pairs.json'), encoding='utf-8'))['pairs']
slug_of = {p[0]: p[2] + '-free' for p in pairs}
assert len(set(slug_of.values())) == len(slug_of) == 256
# Prices «per branch» (unit 'branch'): the site's series are per kg. I-beams have the branch weight in the name («...per-Branch 155kg»), so the
# price is divided by it (Rial per kg, rounded). Pipes per branch have no weight in the file: they are NOT loaded (and stay hidden, 00146).
rows = collections.defaultdict(dict)
skipped = set()
for d, en, fa, unit, price in list(csv.reader(open(csv_path, encoding='utf-8-sig')))[1:]:
    if en not in slug_of: continue
    day = d.replace('/', '-')
    if unit == 'branch':
        m = re.search(r'(\d+)kg$', en)
        if not m:
            skipped.add(slug_of[en]); continue
        rial = round(int(price) * 10 / int(m[1]))
    else:
        assert unit == 'kg'
        rial = int(price) * 10
    assert day not in rows[slug_of[en]]
    rows[slug_of[en]][day] = rial
open(os.path.join(here, 'extra_skipped.json'), 'w').write(json.dumps(sorted(skipped)))
series = sorted(rows)
assert len(series) == 256 - len(skipped) and True, (len(series), len(skipped)) and all(len(v) == 1605 for v in rows.values())
n = 147
for i in range(0, len(series), per):
    part = series[i:i + per]
    vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in part for d in sorted(rows[s]))
    inl = ', '.join("'%s'" % s for s in part)
    first, last = min(min(rows[s]) for s in part), max(max(rows[s]) for s in part)
    sql = f"""-- +goose Up
-- Price history of the other iron intermediate products (sheet, pipe, angle, I-beam, channel, strip, plain rebar) of the market («بازار») from the client's file extra_products_history_long_en.csv (owner, 2026-12-04): part {i // per + 1} of {-(-len(series) // per)}, {len(part)} products, one price for every calendar day from {first} to {last} ({len(part) * 1605} prices), Rial per kg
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
    suffix = '' if n == 147 else '_' + chr(ord('a') + (n - 147))  # 00126 _b ... would overflow after z: use the number instead
    name = '%05d_extra_history_%02d.sql' % (n, i // per + 1)
    open(os.path.join(outdir, name), 'w', encoding='utf-8', newline='\n').write(sql)
    n += 1
print('files', n - 147, 'series', len(series))
