-- +goose Up
-- Placeholder prices for the nine new aluminium profiles of 00122, on staging and local only (owner, 2026-12-04: «put a fake price for now so
-- they show on the site, like the other products; delete it when I give you the real price»). It runs only where the demo price source exists
-- (staging, local); production has none, so there this does nothing. One price (yesterday 12:00 Tehran, Rial per kg), source «demo»,
-- so the real prices can replace it: reject the points of these series whose source is «demo» (as 00065 did). The latest prices are
-- rebuilt and kept out of the price SMS.
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, ((now() AT TIME ZONE 'Asia/Tehran')::date - 1 + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price, src.id, false
FROM (VALUES
  ('aluminum-profile-white-conv-free', 3100000),
  ('aluminum-profile-conv-screen-free', 3150000),
  ('aluminum-profile-white-conv-in-paint-free', 3300000),
  ('aluminum-profile-white-conv-label-free', 3250000),
  ('aluminum-profile-custom-conv-free', 3400000),
  ('aluminum-profile-plated-conv-free', 3500000),
  ('aluminum-profile-white-std-free', 3600000),
  ('aluminum-profile-plated-std-free', 3900000),
  ('aluminum-profile-white-std-label-free', 3700000)
) AS w (slug, price)
JOIN market.price_series s ON s.slug = w.slug
JOIN market.sources src ON src.slug = 'demo'
ON CONFLICT (series_id, observed_at) DO NOTHING;

DELETE FROM market.price_latest l USING market.price_series s
WHERE s.id = l.series_id AND s.slug IN ('aluminum-profile-white-conv-free', 'aluminum-profile-conv-screen-free', 'aluminum-profile-white-conv-in-paint-free', 'aluminum-profile-white-conv-label-free', 'aluminum-profile-custom-conv-free', 'aluminum-profile-plated-conv-free', 'aluminum-profile-white-std-free', 'aluminum-profile-plated-std-free', 'aluminum-profile-white-std-label-free')
  AND EXISTS (SELECT 1 FROM market.price_points p WHERE p.series_id = s.id AND p.status = 'published');
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id, NULL, now() - interval '3 days'
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE s.slug IN ('aluminum-profile-white-conv-free', 'aluminum-profile-conv-screen-free', 'aluminum-profile-white-conv-in-paint-free', 'aluminum-profile-white-conv-label-free', 'aluminum-profile-custom-conv-free', 'aluminum-profile-plated-conv-free', 'aluminum-profile-white-std-free', 'aluminum-profile-plated-std-free', 'aluminum-profile-white-std-label-free') AND p.status = 'published'
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO NOTHING;

UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: the placeholder points are rejected when the real prices come.
SELECT 1;
