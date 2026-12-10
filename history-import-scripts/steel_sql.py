import json,collections
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/fc7903c505872b08/f5553b6a-927d-4948-95ab-397bb3dd5987/scratchpad/"
M="C:/Users/MOHAMAD/Desktop/alanfelez-work/services/api/migrations/"
syms=[o for o in json.load(open(S+'steel_syms.json')) if '-dri' not in o['slug']]
for o in syms:
    if o['group'] is None: o['group']=['ریل آهن بورس کالا','IME rail',20,]
q=lambda s:"'"+s.replace("'","''")+"'"
new=[o for o in syms if not o['exists']]
for o in new: o['active']=o['last']>='2025-12-01'
existing=[o for o in syms if o['exists']]
by=0; rows=[]
for o in sorted(new,key=lambda o:(o['group'][0],o['slug'])):
    by+=1
    rows.append(f"  ({q(o['slug'])}, {q(o['name']+' ('+o['prod']+')')}, {q(o['group'][0])}, {800+by}, {'true' if o['active'] else 'false'})")
nvals=",\n".join(rows)
groups={}
for o in syms: groups[o['group'][0]]=(o['group'][1],o['group'][2])
gvals=",\n".join(f"  ({q(n)}, {q(e)}, {s})" for n,(e,s) in sorted(groups.items()))
shown=sum(1 for o in new if o['active']); hidden=len(new)-shown
sql1=f"""-- +goose Up
-- The iron IME rows from the client's steel export files (client, 2026-12-01: eleven files, 1400-01-08 to 1405-09-10, the exchange
-- would not export the five years at once): every symbol with a priced trade that the site did not have is a product «name
-- (producer)» with its IME price series (Rial per kg, free tier like every IME row), in the boxes the iron IME rows already have
-- (rebar, bloom, beam, angle, sheet, channel, slab; one new box «ریل آهن بورس کالا» for the five rail symbols). {len(new)} new
-- products next to the {len(existing)} the site already has; {shown} are shown and {hidden} are created hidden (inactive: rows and price
-- history stay, staff can show them in the admin) because they have not traded since 2025-12-01, so the page does not fill with prices
-- a year old. The sponge iron is not here (00094 and 00095). Additive and safe to run twice (ON CONFLICT DO NOTHING by slug).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, g.name_fa, g.name_en, g.sort
FROM (VALUES
{gvals}
) AS g (name_fa, name_en, sort)
JOIN market.metals m ON m.slug = 'iron'
JOIN market.product_categories c ON c.slug = 'intermediate'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, name_fa, group_fa, sort, active) AS (VALUES
{nvals}),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id, n.active
  FROM n
  JOIN market.metals m ON m.slug = 'iron'
  JOIN market.product_categories c ON c.slug = 'intermediate'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT n.slug || '-ime', p.id, mk.id, 'IRR', 'kg', true, n.sort, n.active
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

-- +goose Down
-- Nothing: the products, boxes and prices stay (staff can hide or delete them in the admin).
SELECT 1;
"""
open(M+'00096_iron_ime_products.sql','w',encoding='utf8',newline='\n').write(sql1)
hist=[]
for o in sorted(syms,key=lambda o:o['slug']):
    for d,p in sorted(o['days'].items()): hist.append((o['slug']+'-ime',d,p))
mid=len(hist)//2
parts=[hist[:mid],hist[mid:]]
IRON_NOT_DRI="s.slug LIKE 'iron-ime-%' AND s.slug NOT LIKE 'iron-ime-%-dri%'"
def ins(h):
    v=",\n".join(f"  ({q(s)}, '{d}', {p})" for s,d,p in h)
    return f"""INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
{v}
) AS w (series, d, price)
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, source_id = EXCLUDED.source_id, status = 'published', reviewed_at = NULL, is_manual = true;
"""
sqlA=f"""-- +goose Up
-- Iron IME price history, first half of {len(hist)} prices (the second half is 00098), from the client's steel export files
-- (client, 2026-12-01; 1400-01-08 to 1405-09-10 = 2021-03-28 to 2026-12-01) for {len(syms)} symbols. The price of a symbol and day is
-- the weighted average of all its priced contracts that day (sum of the trade values / sum of the volumes: the export says «تن»
-- and thousand Rial, the result is Rial per kg like the other series); rows with no trade are not used. Source «بورس کالای ایران»,
-- 12:00 Tehran. The test prices of the iron IME rows (all but the sponge iron, which 00095 loaded) are cleared first: every
-- published price of those series is rejected (status «rejected»: the rows stay like any voided price), then the real ones are written
-- (a price of the same day becomes the real one). Owner OK is in the client's request («the fake prices must go»).
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE s.id = p.series_id AND p.status = 'published' AND {IRON_NOT_DRI};

{ins(parts[0])}
-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
"""
sqlB=f"""-- +goose Up
-- Iron IME price history, second half (see 00097), and the latest price of each iron IME series (the last price of its symbol),
-- kept out of the price SMS like the other history imports (updated_at three days ago, cursors moved up).
{ins(parts[1])}
DELETE FROM market.price_latest l USING market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE s.id = l.series_id AND {IRON_NOT_DRI};
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE p.status = 'published' AND {IRON_NOT_DRI}
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
FROM market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
WHERE s.id = l.series_id AND l.updated_at > now() - interval '1 hour';
UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
"""
open(M+'00097_iron_ime_history_a.sql','w',encoding='utf8',newline='\n').write(sqlA)
open(M+'00098_iron_ime_history_b.sql','w',encoding='utf8',newline='\n').write(sqlB)
import os
print('symbols',len(syms),'new',len(new),'shown',shown,'hidden',hidden,'prices',len(hist))
for f in ('00096_iron_ime_products.sql','00097_iron_ime_history_a.sql','00098_iron_ime_history_b.sql'): print(f,os.path.getsize(M+f))
