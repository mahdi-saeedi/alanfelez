# 00259-00260: history of the 7 aluminium ingots from the client's file aluminum_ingots_history.xlsx (owner, 2026-12-05; Toman per kg x 10 = Rial/kg; the last day equals the
# file's «Product Mapping» price, e.g. 660,000 Toman) and the removal of the hemisphere («نیمکره خلوص 96%», owner: no price source).
# The file has ONLY ingots (no profiles). Usage: python aluminum_ingots_gen.py <xlsx> <outdir>
import sys, os, collections, openpyxl
xlsx, outdir = sys.argv[1:3]
SLUG = {  # file name (EN) -> site product slug of 00040/00089
    'Aluminum Ingot Purity 96% iron >1.1': 'aluminum-ingot-96-1p1-gt',
    'Aluminum Ingot Purity 96% iron 1': 'aluminum-ingot-96-1',
    'Aluminum Ingot Purity 97% iron 1': 'aluminum-ingot-97-1-1p1',
    'Aluminum Ingot Purity 97.5% iron <1': 'aluminum-ingot-97p5-1-lt',
    'Aluminum Ingot Purity 98% iron 1': 'aluminum-ingot-98-1',
    'Aluminum Ingot Purity 98% iron <1': 'aluminum-ingot-98-1-lt',
    'Aluminum Ingot Purity 98.5% iron <1': 'aluminum-ingot-98p5-1-lt',
}
wb = openpyxl.load_workbook(xlsx, read_only=True)
rows = {}
for r in wb['History (long)'].iter_rows(min_row=2, values_only=True):
    assert r[8] == 'Toman/kg'
    rows.setdefault(SLUG[r[1]] + '-free', {})[r[0].replace('/', '-')] = int(r[9]) * 10
assert len(rows) == 7 and all(len(v) == 1605 for v in rows.values())
series = sorted(rows)
vals = ',\n'.join("  ('%s', '%s', %d)" % (s, d, rows[s][d]) for s in series for d in sorted(rows[s]))
inl = ', '.join("'%s'" % s for s in series)
sql = f"""-- +goose Up
-- Price history of the 7 aluminium ingots (the grades of 00040/00089 in the group «شمش آلومینیوم»), of the market («بازار») from the client's file aluminum_ingots_history.xlsx
-- (owner, 2026-12-05; Toman per kg): one price for every calendar day from 2021-11-29 to 2026-12-02 (11235 prices), Rial per kg (the file is in Toman: x 10). Prices that
-- were on these series before are rejected (status «rejected», the rows stay like any voided price), then the real prices are written. Source «بازار», 12:00 Tehran. The latest
-- prices are rebuilt and kept out of the price SMS (updated_at three days ago, cursors moved up).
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
-- Nothing: the old prices were rejected on purpose, and staff can void any price in the admin.
SELECT 1;
"""
open(os.path.join(outdir, '00259_aluminum_ingots_history.sql'), 'w', encoding='utf-8', newline='\n').write(sql)
rm = """-- +goose Up
-- The aluminium hemisphere («نیمکره خلوص 96%») is removed from the site (owner, 2026-12-05: no price source). Hidden first; the rows are deleted only if no price, alert or
-- calculation points at them.
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'aluminum-hemisphere-96';
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'aluminum-hemisphere-96';
DELETE FROM market.price_latest l USING market.price_series s, market.products p
WHERE l.series_id = s.id AND s.product_id = p.id AND p.slug = 'aluminum-hemisphere-96'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id AND pp.status = 'published');
DELETE FROM market.price_series s USING market.products p
WHERE s.product_id = p.id AND p.slug = 'aluminum-hemisphere-96'
  AND NOT EXISTS (SELECT 1 FROM market.price_points pp WHERE pp.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.price_alerts a WHERE a.series_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM app.calculations c WHERE c.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug = 'aluminum-hemisphere-96' AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);

-- +goose Down
-- Nothing: a hidden product can be shown again in the admin; a deleted one never had a price.
SELECT 1;
"""
open(os.path.join(outdir, '00260_aluminum_hemisphere_removed.sql'), 'w', encoding='utf-8', newline='\n').write(rm)
print('ok', len(series), 'series', sum(len(v) for v in rows.values()), 'prices')
