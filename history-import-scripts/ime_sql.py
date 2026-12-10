import json,collections
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/fc7903c505872b08/f5553b6a-927d-4948-95ab-397bb3dd5987/scratchpad/"
M="C:/Users/MOHAMAD/Desktop/alanfelez-work/services/api/migrations/"
syms=json.load(open(S+'ime_syms.json'))
q=lambda s:"'"+s.replace("'","''")+"'"
ALWAYS_ACTIVE={'lead','cast-iron'}
def active(o):
    if o['exists']: return None
    if o['metal'] in ALWAYS_ACTIVE or o['name'].startswith('خاک روی'): return True
    return o['last']>='2025-12-01'
new=[o for o in syms if not o['exists']]
for o in new: o['active']=active(o)
# groups
groups={}
for o in syms: groups[(o['metal'],o['group'][0])]=(o['group'][1],o['group'][2])
gvals=",\n".join(f"  ({q(m)}, {q(n)}, {q(e)}, {s})" for (m,n),(e,s) in sorted(groups.items()))
by=collections.defaultdict(int); rows=[]
for o in sorted(new,key=lambda o:(o['metal'],o['group'][0],o['slug'])):
    by[o['metal']]+=1
    rows.append(f"  ({q(o['slug'])}, {q(o['metal'])}, {q(o['name']+' ('+o['prod']+')')}, {q(o['group'][0])}, {400+by[o['metal']]}, {'true' if o['active'] else 'false'})")
nvals=",\n".join(rows)
existing=[o for o in syms if o['exists']]
evals=",\n".join(f"  ({q(o['slug'])}, {q(o['metal'])}, {q(o['group'][0])})" for o in sorted(existing,key=lambda o:o['slug']))
hidden=sum(1 for o in new if not o['active']); shown=len(new)-hidden
sql1=f"""-- +goose Up
-- The Iran Mercantile Exchange rows of the prices page, from the client's export files of 1400-01-01 to 1405-09-10
-- (client, 2026-12-01): every symbol that ever had a priced trade is a product «name (producer)» with its IME price series
-- (Rial per kg, free tier like every IME row), {len(new)} new ones next to the {len(existing)} the site already has. The page shows few boxes
-- that open into the products with their prices (client: «not too many categories»): one box per kind of product,
--   aluminium: ingot, alloy, billet and wire rod, oxide and hydroxide (the two old ones without a box join it);
--   zinc: ingot and a new box «خاک روی بورس کالا» (the zinc ore, calamine) under the zinc IME rows;
--   lead: one box «شمش سرب بورس کالا» with the six symbols of the export (the deposit certificate, a row with no trades and no
--   price, is removed: client);
--   copper: cathode (the old cathode and slag rows join it), wire rod, wire and rod, slab and billet, slag;
--   cast iron: one box; sponge iron: the box it already has (15 more symbols).
-- {shown} of the new products are shown and {hidden} are created hidden (inactive: rows and price history stay, staff can show them
-- in the admin) because they have not traded since 2025-12-01, so the page does not fill with prices a year old; lead, the zinc ore
-- and the cast iron are always shown. Additive and safe to run twice (ON CONFLICT DO NOTHING by slug).
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, g.name_fa, g.name_en, g.sort
FROM (VALUES
{gvals}
) AS g (metal, name_fa, name_en, sort)
JOIN market.metals m ON m.slug = g.metal
JOIN market.product_categories c ON c.slug = 'intermediate'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, metal, name_fa, group_fa, sort, active) AS (VALUES
{nvals}),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id, n.active
  FROM n
  JOIN market.metals m ON m.slug = n.metal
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

-- The products the site already had join their box (and the IME rows on top: the old copper slag was under the raw materials).
UPDATE market.products p SET category_id = c.id, group_id = g.id, updated_at = now()
FROM (VALUES
{evals}
) AS e (slug, metal, group_fa)
JOIN market.metals m ON m.slug = e.metal
JOIN market.product_categories c ON c.slug = 'intermediate'
JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = e.group_fa
WHERE p.slug = e.slug AND (p.group_id IS DISTINCT FROM g.id OR p.category_id <> c.id);

-- The lead deposit certificate leaves (client): deleted when it never had a price, hidden otherwise.
DELETE FROM market.price_latest l USING market.price_series s, market.products p
WHERE s.id = l.series_id AND p.id = s.product_id AND p.slug = 'lead-ime-deposit-ingot'
  AND NOT EXISTS (SELECT 1 FROM market.price_points q WHERE q.series_id = s.id);
DELETE FROM market.price_series s USING market.products p
WHERE p.id = s.product_id AND p.slug = 'lead-ime-deposit-ingot'
  AND NOT EXISTS (SELECT 1 FROM market.price_points q WHERE q.series_id = s.id);
DELETE FROM market.products p
WHERE p.slug = 'lead-ime-deposit-ingot' AND NOT EXISTS (SELECT 1 FROM market.price_series s WHERE s.product_id = p.id);
UPDATE market.price_series s SET active = false, updated_at = now()
FROM market.products p WHERE p.id = s.product_id AND p.slug = 'lead-ime-deposit-ingot';
UPDATE market.products SET active = false, updated_at = now() WHERE slug = 'lead-ime-deposit-ingot';

-- +goose Down
-- Nothing: the products, boxes and prices stay (staff can hide or delete them in the admin).
SELECT 1;
"""
open(M+'00094_ime_products_and_boxes.sql','w',encoding='utf8',newline='\n').write(sql1)
# history
hist=[]
for o in sorted(syms,key=lambda o:o['slug']):
    for d,p in sorted(o['days'].items()): hist.append((o['slug']+'-ime',d,p))
hvals=",\n".join(f"  ({q(s)}, '{d}', {p})" for s,d,p in hist)
sql2=f"""-- +goose Up
-- IME price history from the client's export files (client, 2026-12-01), 1400-01-08 to 1405-09-10 (2021-03-28 to 2026-12-01): the price
-- of a symbol and day is the weighted average of all its priced contracts that day (sum of the trade values / sum of the volumes;
-- the export says «تن» and thousand Rial, the result is Rial per kg like the other series). Rows with no trade (offers only) are not
-- used. {len(hist)} prices for {len(syms)} symbols; the last price of each symbol is its latest price.
-- The test prices of the IME rows are cleared first (the fake prices uploaded on staging and the main site; client's OK of
-- 2026-11-20): every published price of the IME series of aluminium, zinc, copper, lead and cast iron and of the sponge iron
-- is rejected (status «rejected»: the rows stay like any voided price), then the real prices are written (a price of the same day
-- becomes the real one). Source «بورس کالای ایران», 12:00 Tehran. The latest prices of those series are rebuilt and kept out
-- of the price SMS (updated_at three days ago, cursors moved up), like the scrap history. Owner OK is in the client's request.
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
JOIN market.products pr ON pr.id = s.product_id
JOIN market.metals m ON m.id = pr.metal_id
WHERE s.id = p.series_id AND p.status = 'published'
  AND (m.slug IN ('aluminum', 'zinc', 'copper', 'lead', 'cast-iron') OR s.slug LIKE 'iron-ime-%-dri%');

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
{hvals}
) AS w (series, d, price)
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, source_id = EXCLUDED.source_id, status = 'published', reviewed_at = NULL, is_manual = true;

DELETE FROM market.price_latest l USING market.price_series s
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
JOIN market.products pr ON pr.id = s.product_id
JOIN market.metals m ON m.id = pr.metal_id
WHERE s.id = l.series_id AND (m.slug IN ('aluminum', 'zinc', 'copper', 'lead', 'cast-iron') OR s.slug LIKE 'iron-ime-%-dri%');
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'ime'
JOIN market.products pr ON pr.id = s.product_id
JOIN market.metals m ON m.id = pr.metal_id
WHERE p.status = 'published' AND (m.slug IN ('aluminum', 'zinc', 'copper', 'lead', 'cast-iron') OR s.slug LIKE 'iron-ime-%-dri%')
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
open(M+'00095_ime_price_history.sql','w',encoding='utf8',newline='\n').write(sql2)
print('new',len(new),'shown',shown,'hidden',hidden,'existing',len(existing),'history',len(hist))
import os
for f in ('00094_ime_products_and_boxes.sql','00095_ime_price_history.sql'): print(f,os.path.getsize(M+f))
