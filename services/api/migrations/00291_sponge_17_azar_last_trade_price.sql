-- +goose Up
-- Sponge iron raw rows: the 17 Azar 1405 prices (owner's Excel) are the exchange's BASE offering prices («قیمت پایه عرضه», e.g. Gol Gohar 444,810 Rial/kg),
-- not trade prices (owner checked his IME file on 2026-12-10; trades closed at 61-67 million Toman/ton on 15 Azar). Owner's decision: use the last trade
-- price. 8 rows whose producer traded on 1405-09-08 or 09-15 get that price (Rial per ton = IME Rial/kg x 1000) at the 17 Azar point; the rows of
-- Khuzestan, Chadormalu, Arfa and Neyriz (last trade in 2025-26 spring/autumn, price already near it) and the two unmapped rows stay.
-- Previous close by the 10-day rule; no price SMS.
-- +goose StatementBegin
DO $mig$
BEGIN
CREATE TEMP TABLE sp_fix_00291 (series text, price bigint) ON COMMIT DROP;
INSERT INTO sp_fix_00291 VALUES
  ('iron-raw-0039-free', 615806000),  -- GHIR 2026-12-06
  ('iron-raw-0043-free', 635087000),  -- SJS 2026-12-06
  ('iron-raw-0044-free', 641472000),  -- BSC 2026-12-06
  ('iron-raw-0045-free', 642621000),  -- SSI 2026-11-29
  ('iron-raw-0046-free', 613788000),  -- BMIS 2026-12-06
  ('iron-raw-0047-free', 672986000),  -- GISD 2026-12-06
  ('iron-raw-0049-free', 445833000),  -- ARF 2026-11-29
  ('iron-raw-0052-free', 664785000)  -- SPSC 2026-12-06
;
UPDATE market.price_points pp SET price_minor = f.price, is_manual = true, status = 'published', reviewed_at = NULL
FROM sp_fix_00291 f JOIN market.price_series s ON s.slug = f.series
WHERE pp.series_id = s.id AND pp.observed_at = ('2026-12-08'::date + time '12:00') AT TIME ZONE 'Asia/Tehran';

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published'
          AND q.observed_at < p.observed_at - interval '12 hours' AND q.observed_at >= p.observed_at - interval '10 days'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE p.status = 'published' AND s.slug IN (SELECT series FROM sp_fix_00291)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM sp_fix_00291));
UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';
END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
