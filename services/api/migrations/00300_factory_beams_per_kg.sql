-- +goose Up
-- The four factory beams «تیرآهن N ذوب آهن کیلوگرمی 12 متری کارخانه» (N = 18, 20, 24, 30) are priced PER KILO, as their names say and as
-- the owner's file of 21 Azar 1405 gives them (127,270 / 177,270 / 145,450 / 172,730 Toman; the 27 one was put back to «kg» by 00287).
-- 00285 had turned them into per-bar series because an older list held bar prices, so the site showed a drop of 99 % (a per-kg price under
-- a per-bar history). They go back to «kg»: the bar-scale prices (at least 2,000,000 Toman) are divided by the bar weight of a 12 m beam
-- (the owner's list: 20 = 270 kg, 24 = 370 kg, 30 = 510 kg; 18 = 226 kg, 18.8 kg/m), so the chart keeps its shape and the 21 Azar
-- prices stand as they are. The latest price (and the previous close) of the four is rebuilt. Only runs where a row is still per bar.
-- +goose StatementBegin
DO $fix$
BEGIN
  CREATE TEMP TABLE beam_fix_00300 (slug text PRIMARY KEY, kg int) ON COMMIT DROP;
  INSERT INTO beam_fix_00300 VALUES
    ('iron-mkt-0581-free', 226), ('iron-mkt-0588-free', 270), ('iron-mkt-0596-free', 370), ('iron-mkt-0603-free', 510);

  CREATE TEMP TABLE beam_ids_00300 (series_id bigint PRIMARY KEY, kg int) ON COMMIT DROP;
  INSERT INTO beam_ids_00300 (series_id, kg)
  SELECT s.id, f.kg FROM market.price_series s JOIN beam_fix_00300 f ON f.slug = s.slug WHERE s.unit = 'bar';

  UPDATE market.price_points p SET price_minor = (p.price_minor / b.kg)
  FROM beam_ids_00300 b
  WHERE p.series_id = b.series_id AND p.price_minor >= 20000000;

  UPDATE market.price_series s SET unit = 'kg', updated_at = now()
  FROM beam_ids_00300 b WHERE s.id = b.series_id;

  INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
  SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
         (SELECT q.price_minor FROM market.price_points q
          WHERE q.series_id = p.series_id AND q.status = 'published'
            AND q.observed_at < p.observed_at - interval '12 hours'
          ORDER BY q.observed_at DESC LIMIT 1)
  FROM market.price_points p
  WHERE p.status = 'published' AND p.series_id IN (SELECT series_id FROM beam_ids_00300)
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
