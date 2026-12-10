import json,collections
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
fx=json.load(open(S+'fixes_final.json'))
rep=[f for f in fx if f[3] is not None]; rej=[f for f in fx if f[3] is None]
vals=",\n".join(f"  ('{s}', '{d}', {old}, {new if new is not None else 'NULL'})" for s,d,old,new in sorted(fx))
n=len(fx)
sql=f"""-- +goose Up
-- Jumps of the scrap charts (client, 2026-12-01: «a price that changes by more than 10 % in one day is a mistake of the data
-- I sent; take the other scrap of the same metal and put an approximate price instead, found with a ratio»).
-- How the {n} prices below were found, on the data the migrations 00069 to 00088 load: for each series of the scrap
-- category in «بازار آزاد» the largest set of days whose neighbours never differ by more than the allowed jump (10 % for two
-- days at most 3 days apart, 1.5 points more for each further day, at most 35 %) is kept; the prices of the series' main
-- source file count four times as much, so that all the scrap of a metal agree on one level where two files disagree
-- (e.g. the Parseh file and the Hoveida file in April and May 2025: 113 and 70 to 80 thousand Toman in turns). Every other day is
-- a mistake. It is replaced by what the other scrap series of the same metal give for that day: each one's price times
-- the ratio of the two over the days both are kept, within 45 days (the median), using the three steadiest (median deviation
-- of the ratio at most 8 %, at least 5 days of proof), their median rounded to 1,000 Toman. Where no other scrap of the metal
-- has a clean price that day, or the estimate does not fit its neighbours, the price stops being published (status
-- «rejected», the row stays like any voided price) and the chart draws a line across the day. {len(rep)} prices are replaced and {len(rej)} rejected
-- ({round(100*n/20876,1)} % of the scrap prices); no jump over the limit remains in the data they were found on.
-- A change is made only if the row still has the price seen when the list was made (a price a staff member changed
-- since is left alone). A last statement rejects, on any data, a single day that differs by more than 10 % from both its
-- neighbours (at most a week away) when those two agree within 10 %. Running it again changes nothing.
-- The latest prices of the scrap series are then rebuilt and, as in 00088, kept out of the price SMS (updated_at three days
-- ago, cursors moved up): nothing here is news for the subscribers.
UPDATE market.price_points p SET price_minor = v.new_price
FROM (VALUES
{vals}
) AS v (series, d, old_price, new_price)
JOIN market.price_series s ON s.slug = v.series
WHERE p.series_id = s.id AND p.status = 'published' AND v.new_price IS NOT NULL
  AND (p.observed_at AT TIME ZONE 'Asia/Tehran')::date = v.d::date AND p.price_minor = v.old_price;

UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
FROM (VALUES
{vals}
) AS v (series, d, old_price, new_price)
JOIN market.price_series s ON s.slug = v.series
WHERE p.series_id = s.id AND p.status = 'published' AND v.new_price IS NULL
  AND (p.observed_at AT TIME ZONE 'Asia/Tehran')::date = v.d::date AND p.price_minor = v.old_price;

UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
WHERE p.id IN (
  SELECT x.id FROM (
    SELECT q.id, q.price_minor,
           lag(q.price_minor) OVER w AS prev_price, lead(q.price_minor) OVER w AS next_price,
           q.observed_at - lag(q.observed_at) OVER w AS prev_gap, lead(q.observed_at) OVER w - q.observed_at AS next_gap
    FROM market.price_points q
    JOIN market.price_series ps ON ps.id = q.series_id
    JOIN market.products pr ON pr.id = ps.product_id
    JOIN market.product_categories c ON c.id = pr.category_id AND c.slug = 'scrap'
    JOIN market.markets mk ON mk.id = ps.market_id AND mk.slug = 'free'
    WHERE q.status = 'published'
    WINDOW w AS (PARTITION BY q.series_id ORDER BY q.observed_at)
  ) x
  WHERE x.prev_price IS NOT NULL AND x.next_price IS NOT NULL
    AND x.prev_gap <= interval '7 days' AND x.next_gap <= interval '7 days'
    AND abs(x.price_minor::numeric / x.prev_price - 1) > 0.10
    AND abs(x.price_minor::numeric / x.next_price - 1) > 0.10
    AND abs(x.next_price::numeric / x.prev_price - 1) <= 0.10);

DELETE FROM market.price_latest l USING market.price_series s, market.products pr, market.product_categories c, market.markets mk
WHERE s.id = l.series_id AND pr.id = s.product_id AND c.id = pr.category_id AND c.slug = 'scrap'
  AND mk.id = s.market_id AND mk.slug = 'free';
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
JOIN market.products pr ON pr.id = s.product_id
JOIN market.product_categories c ON c.id = pr.category_id AND c.slug = 'scrap'
JOIN market.markets mk ON mk.id = s.market_id AND mk.slug = 'free'
WHERE p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
FROM market.price_series s
JOIN market.products p ON p.id = s.product_id
JOIN market.product_categories c ON c.id = p.category_id AND c.slug = 'scrap'
WHERE s.id = l.series_id AND l.updated_at > now() - interval '1 hour';

UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: the wrong prices were wrong on purpose, and staff can void or correct any price in the admin.
SELECT 1;
"""
open('services/api/migrations/00090_scrap_spike_repair.sql','w',encoding='utf8',newline='\n').write(sql)
print(n,len(rep),len(rej))
