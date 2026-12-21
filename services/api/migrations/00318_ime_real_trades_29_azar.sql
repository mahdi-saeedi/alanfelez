-- +goose Up
-- IME prices of 1405/09/29 (2026-12-20), rule changed by the owner (2026-12-21: «the real trade matters»): when a symbol traded at its base
-- supply price AND above it on the same day, the price of that day is the weighted average of the trades ABOVE the base price only
-- (the first, uncontested round at the base price is left out). A symbol whose trades were all at the base price, or all above it, keeps
-- the plain weighted average of 00317. Three aluminium ingot symbols change that day (the rest of the 72 prices are the same):
-- Almahdi 1000p-99.75 8,112,975 -> 8,151,279; South Aluminum 1000p-99.8 7,983,032 -> 8,331,118; Almahdi 1000p-99.8 8,214,132 -> 8,301,034
-- (Rial per kg). The same rule applies from now on to every new day of IME prices.
-- +goose StatementBegin
DO $fix$
BEGIN
CREATE TEMP TABLE wk_real (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_real VALUES
  ('aluminum-ime-alm-ap10151-ime', '2026-12-20', 8151279),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-20', 8331118),
  ('aluminum-ime-alm-ap06101-ime', '2026-12-20', 8301034);

UPDATE market.price_points p SET price_minor = w.price
FROM wk_real w, market.price_series s
WHERE s.slug = w.series AND p.series_id = s.id AND p.observed_at = (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran';

-- The latest price, when that day's point is the latest one.
UPDATE market.price_latest l SET price_minor = p.price_minor, updated_at = now()
FROM market.price_points p
WHERE l.point_id = p.id AND l.series_id IN (SELECT s.id FROM market.price_series s JOIN wk_real w ON w.series = s.slug);
END
$fix$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can correct any price in the admin.
SELECT 1;
