-- +goose Up
-- A lone spike that 00090 could not see (client, 2026-12-01: the staging chart of «ضایعات چدن ریز بار» still dips from about
-- 60,000 to 23,000 Toman for a day). 00090 only looked at a day that differs from both neighbours when the two neighbours
-- agree, and at the jumps of the data it was written on; staging and the main site hold prices of their own. This rule is
-- about the price itself: in every scrap series of «بازار آزاد», a published price that differs by more than 15 % from the
-- median of its up to two previous and two next published prices (not more than 10 days away, at least three of them) is
-- rejected (status «rejected», the row stays like any voided price) and the chart draws a line across the day. A real
-- step of the market is not touched: its neighbours are on both sides of it, so the median is near it. Then the latest
-- prices are rebuilt and kept out of the price SMS like 00088. Running it again changes nothing.
UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
WHERE p.id IN (
  SELECT x.id FROM (
    SELECT q.id, q.price_minor, q.series_id, q.observed_at,
           (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY n.price_minor)
            FROM (
              (SELECT n1.price_minor, n1.observed_at FROM market.price_points n1
               WHERE n1.series_id = q.series_id AND n1.status = 'published' AND n1.observed_at < q.observed_at
               ORDER BY n1.observed_at DESC LIMIT 2)
              UNION ALL
              (SELECT n2.price_minor, n2.observed_at FROM market.price_points n2
               WHERE n2.series_id = q.series_id AND n2.status = 'published' AND n2.observed_at > q.observed_at
               ORDER BY n2.observed_at LIMIT 2)
            ) n
            WHERE abs(extract(epoch FROM n.observed_at - q.observed_at)) <= 10 * 86400) AS med,
           (SELECT count(*) FROM (
              (SELECT n1.observed_at FROM market.price_points n1
               WHERE n1.series_id = q.series_id AND n1.status = 'published' AND n1.observed_at < q.observed_at
               ORDER BY n1.observed_at DESC LIMIT 2)
              UNION ALL
              (SELECT n2.observed_at FROM market.price_points n2
               WHERE n2.series_id = q.series_id AND n2.status = 'published' AND n2.observed_at > q.observed_at
               ORDER BY n2.observed_at LIMIT 2)
            ) c WHERE abs(extract(epoch FROM c.observed_at - q.observed_at)) <= 10 * 86400) AS cnt
    FROM market.price_points q
    JOIN market.price_series ps ON ps.id = q.series_id
    JOIN market.products pr ON pr.id = ps.product_id
    JOIN market.product_categories c ON c.id = pr.category_id AND c.slug = 'scrap'
    JOIN market.markets mk ON mk.id = ps.market_id AND mk.slug = 'free'
    WHERE q.status = 'published'
  ) x
  WHERE x.cnt >= 3 AND x.med > 0 AND abs(x.price_minor::numeric / x.med - 1) > 0.15);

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
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
