-- +goose Up
-- Two clean-ups of the market (non-IME) prices, found by the owner on 2026-12-09:
--  1. A beam row that holds a price per BAR (a number in the millions of Toman) while its series says «per kg» (the
--     «تیرآهن N ذوب آهن کیلوگرمی 12 متری کارخانه» rows: the owner's list gives a bar price for some of them) becomes a per-bar series
--     (unit 'bar'), and its older per-kg history is multiplied by the bar weight so the chart has no jump from 90 thousand to 89 million:
--     the weights of the owner's list (12 m beam: 12 = 125 kg, 14 = 155, 16 = 190, 20 = 270, 22 = 320, 24 = 370, 27 = 440, 30 = 510); a
--     size not in the list uses the ratio of today's bar price to the last per-kg price. Only iron rows of the market (not IME) whose
--     latest price is at least 2 million Toman and whose unit is «kg» are touched; on a database without such a row nothing changes.
--  2. A lone price since 2026-09-01 that is more than 12 % away from both neighbours while the neighbours agree within 10 % is a typing
--     slip (the 45 mm sheet chart had a dip to 121,200 between prices near 150,000): it is rejected (status «rejected», like any voided
--     price, staff can restore it). The latest prices of the rows concerned are rebuilt.
-- +goose StatementBegin
DO $fix$
BEGIN
  CREATE TEMP TABLE fix_series_00285 (series_id bigint PRIMARY KEY) ON COMMIT DROP;

  -- 2. lone spikes (before the beams, so the beams' jump is not mistaken for one)
  CREATE TEMP TABLE spike_points_00285 (id bigint PRIMARY KEY, series_id bigint) ON COMMIT DROP;
  INSERT INTO spike_points_00285 (id, series_id)
  SELECT x.id, x.series_id FROM (
    SELECT p.id, p.series_id, p.observed_at, p.price_minor AS pr,
           lag(p.price_minor) OVER w AS pv, lead(p.price_minor) OVER w AS nx
    FROM market.price_points p
    JOIN market.price_series s ON s.id = p.series_id
    JOIN market.markets mk ON mk.id = s.market_id AND mk.slug <> 'ime'
    WHERE p.status = 'published' AND p.observed_at >= '2026-09-01'
    WINDOW w AS (PARTITION BY p.series_id ORDER BY p.observed_at)
  ) x
  WHERE x.pv > 0 AND x.nx > 0
    AND abs(x.pr::numeric / x.pv - 1) > 0.12 AND abs(x.pr::numeric / x.nx - 1) > 0.12
    AND abs(x.pv::numeric / x.nx - 1) < 0.10;
  UPDATE market.price_points p SET status = 'rejected', reviewed_at = now()
  FROM spike_points_00285 sp WHERE sp.id = p.id;
  INSERT INTO fix_series_00285 SELECT DISTINCT series_id FROM spike_points_00285 ON CONFLICT DO NOTHING;

  -- 1. beams (and other iron rows) that hold a per-bar price under the «kg» unit
  CREATE TEMP TABLE bar_weight_00285 (size int PRIMARY KEY, kg int) ON COMMIT DROP;
  INSERT INTO bar_weight_00285 VALUES (12, 125), (14, 155), (16, 190), (20, 270), (22, 320), (24, 370), (27, 440), (30, 510);
  CREATE TEMP TABLE bar_fix_00285 (series_id bigint PRIMARY KEY, kg numeric) ON COMMIT DROP;
  INSERT INTO bar_fix_00285 (series_id, kg)
  SELECT s.id,
         COALESCE(w.kg,
                  (SELECT round(l.price_minor::numeric / NULLIF(max(q.price_minor), 0))
                   FROM market.price_points q
                   WHERE q.series_id = s.id AND q.status = 'published' AND q.price_minor < 20000000))
  FROM market.price_series s
  JOIN market.products p ON p.id = s.product_id
  JOIN market.metals m ON m.id = p.metal_id AND m.slug = 'iron'
  JOIN market.markets mk ON mk.id = s.market_id AND mk.slug <> 'ime'
  JOIN market.price_latest l ON l.series_id = s.id
  LEFT JOIN bar_weight_00285 w ON w.size = NULLIF(substring(p.name_fa FROM 'تیرآهن\s*(\d+)'), '')::int
  WHERE s.unit = 'kg' AND l.price_minor >= 20000000;
  DELETE FROM bar_fix_00285 WHERE kg IS NULL OR kg < 5;

  UPDATE market.price_points p SET price_minor = (p.price_minor * f.kg)::bigint
  FROM bar_fix_00285 f
  WHERE p.series_id = f.series_id AND p.price_minor < 20000000;
  UPDATE market.price_series s SET unit = 'bar', updated_at = now()
  FROM bar_fix_00285 f WHERE s.id = f.series_id;
  INSERT INTO fix_series_00285 SELECT series_id FROM bar_fix_00285 ON CONFLICT DO NOTHING;

  -- rebuild the latest price (and the previous close) of every row touched
  INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
  SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
         (SELECT q.price_minor FROM market.price_points q
          WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          ORDER BY q.observed_at DESC LIMIT 1)
  FROM market.price_points p
  WHERE p.status = 'published' AND p.series_id IN (SELECT series_id FROM fix_series_00285)
  ORDER BY p.series_id, p.observed_at DESC
  ON CONFLICT (series_id) DO UPDATE
  SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
      source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = market.price_latest.updated_at;
END
$fix$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can correct a price or a unit in the admin.
SELECT 1;
