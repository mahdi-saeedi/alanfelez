-- +goose Up
-- Owner (2026-12-10): «تیرآهن 27 ذوب آهن کیلوگرمی 12 متری کارخانه» is a per-KILO row at 147,270 Toman, not a per-bar one (the 89,545,450
-- in his Excel was a slip, and 00285 had turned the row into a per-bar series because of it). It goes back to «kg»: the prices of
-- 17 Azar are set to 147,270 Toman, the older prices 00285 multiplied by 440 kg are divided by 440 again, the latest price is rebuilt.
-- Only runs where 00285 did turn this row into a per-bar series.
-- +goose StatementBegin
DO $fix$
DECLARE sid bigint;
BEGIN
  SELECT s.id INTO sid FROM market.price_series s WHERE s.slug = 'iron-mkt-0600-free' AND s.unit = 'bar';
  IF sid IS NULL THEN RETURN; END IF;
  UPDATE market.price_points SET price_minor = 1472700
  WHERE series_id = sid AND observed_at >= TIMESTAMPTZ '2026-12-08 00:00:00+03:30';
  UPDATE market.price_points SET price_minor = price_minor / 440
  WHERE series_id = sid AND price_minor >= 20000000;
  UPDATE market.price_series SET unit = 'kg', updated_at = now() WHERE id = sid;
  INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
  SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
         (SELECT q.price_minor FROM market.price_points q
          WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
          ORDER BY q.observed_at DESC LIMIT 1)
  FROM market.price_points p
  WHERE p.status = 'published' AND p.series_id = sid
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
