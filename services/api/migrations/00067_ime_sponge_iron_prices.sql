-- +goose Up
-- Real IME sponge iron prices (client, 2026-11-30: the IME export «tableExport (1).csv», trades of 1405-09-01 = 2026-11-22
-- and 1405-09-08 = 2026-11-29) for the 12 series of 00066. The price of a symbol and day is the weighted average of all its
-- contracts that day (sum of the trade values / sum of the volumes, in Rial per kg: the export says «تن» but the values are
-- thousand Rial per ton). Source «بورس کالای ایران» like the other IME rows, at 12:00 Tehran; a day that already has a
-- published price in the series is skipped, and the latest prices are rebuilt. Owner approval needed before the main site.
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM (VALUES
  ('iron-ime-arf-dri-00-ime', '2026-11-22', 559448),
  ('iron-ime-bmis-dri-00-ime', '2026-11-22', 599902),
  ('iron-ime-bsc-dri-00-ime', '2026-11-22', 593653),
  ('iron-ime-efgz-dri-00-ime', '2026-11-22', 478562),
  ('iron-ime-ghir-dri-00-ime', '2026-11-22', 595905),
  ('iron-ime-gisd-dri-00-ime', '2026-11-22', 583201),
  ('iron-ime-imid-dri-271-ime', '2026-11-22', 619366),
  ('iron-ime-imid-dri-616-ime', '2026-11-22', 455160),
  ('iron-ime-khss-dribri-00-ime', '2026-11-22', 632049),
  ('iron-ime-sjs-dri-00-ime', '2026-11-22', 591314),
  ('iron-ime-spsc-dri-00-ime', '2026-11-22', 585102),
  ('iron-ime-ssi-dri-00-ime', '2026-11-22', 596342),
  ('iron-ime-arf-dri-00-ime', '2026-11-29', 445833),
  ('iron-ime-bmis-dri-00-ime', '2026-11-29', 614806),
  ('iron-ime-bsc-dri-00-ime', '2026-11-29', 647755),
  ('iron-ime-ghir-dri-00-ime', '2026-11-29', 615178),
  ('iron-ime-gisd-dri-00-ime', '2026-11-29', 684676),
  ('iron-ime-imid-dri-271-ime', '2026-11-29', 664383),
  ('iron-ime-imid-dri-616-ime', '2026-11-29', 649972),
  ('iron-ime-khss-dribri-00-ime', '2026-11-29', 643191),
  ('iron-ime-sjs-dri-00-ime', '2026-11-29', 641970),
  ('iron-ime-spsc-dri-00-ime', '2026-11-29', 615712),
  ('iron-ime-ssi-dri-00-ime', '2026-11-29', 642621)
) AS w (series, d, price)
JOIN market.price_series s ON s.slug = w.series
WHERE NOT EXISTS (
  SELECT 1 FROM market.price_points q
  WHERE q.series_id = s.id AND q.status = 'published'
    AND (q.observed_at AT TIME ZONE 'Asia/Tehran')::date = w.d::date)
ON CONFLICT (series_id, observed_at) DO NOTHING;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ('iron-ime-arf-dri-00-ime', 'iron-ime-bmis-dri-00-ime', 'iron-ime-bsc-dri-00-ime', 'iron-ime-efgz-dri-00-ime', 'iron-ime-ghir-dri-00-ime', 'iron-ime-gisd-dri-00-ime', 'iron-ime-imid-dri-271-ime', 'iron-ime-imid-dri-616-ime', 'iron-ime-khss-dribri-00-ime', 'iron-ime-sjs-dri-00-ime', 'iron-ime-spsc-dri-00-ime', 'iron-ime-ssi-dri-00-ime') AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

-- +goose Down
-- Nothing: staff void any wrong price in the admin (an audited action).
SELECT 1;
