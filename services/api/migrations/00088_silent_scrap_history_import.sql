-- +goose Up
-- The scrap history migrations (00069 to 00087) rebuild the latest price of about 40 scrap series with updated_at = now().
-- The price SMS of internal/alerts (the «قیمت‌ها به‌روزرسانی شد» SMS and the ±10 % alert) watch exactly that column and the
-- cursor app.price_update_cursor, so the first release that carries them would send subscribers SMS for prices nobody
-- entered (client, 2026-12-01: «no one should get an SMS when the history goes to the main site»). This migration runs last
-- in that release: the scrap series touched in the last hour get an updated_at of three days ago, and every cursor that
-- is older than that moves up to the same moment, so the history counts as announced. A price a staff member enters after
-- the release is newer and sends its SMS as usual. Where the history is already old (staging), nothing is touched.
-- Run it again after any later migration that loads prices into scrap series.
UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
FROM market.price_series s
JOIN market.products p ON p.id = s.product_id
JOIN market.product_categories c ON c.id = p.category_id AND c.slug = 'scrap'
WHERE s.id = l.series_id AND l.updated_at > now() - interval '1 hour';

UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';

-- +goose Down
-- Nothing: the dates are only bookkeeping for the SMS worker.
SELECT 1;
