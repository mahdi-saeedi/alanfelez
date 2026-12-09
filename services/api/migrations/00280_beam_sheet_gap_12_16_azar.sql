-- +goose Up
-- The owner's history files end on 2 Dec 2026 (11 Azar). The price did not change until 17 Azar, so 3-7 Dec (12-16 Azar) get the 2 Dec price
-- (owner, 2026-12-09: «قیمت تغییری نکرده، آخرین قیمت را بگذار»). For the 29 per-bar beams and the 50 mm black sheet «… فابریک بنگاه تهران»
-- loaded by 00276 and 00279. Only series that have the 2 Dec point; a day that already has a point is left alone.
-- +goose StatementBegin
DO $mig$
BEGIN
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT p.series_id, ((d.day) + time '12:00') AT TIME ZONE 'Asia/Tehran', p.price_minor, p.source_id, p.is_manual
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
CROSS JOIN generate_series(date '2026-12-03', date '2026-12-07', interval '1 day') AS d (day)
WHERE p.observed_at = (date '2026-12-02' + time '12:00') AT TIME ZONE 'Asia/Tehran'
  AND p.status = 'published'
  AND s.slug IN (
    'iron-beam-zob-12-teh-bar-free',
    'iron-beam-zob-14-esf-bar-free',
    'iron-beam-zob-14-teh-bar-free',
    'iron-beam-zob-16-esf-bar-free',
    'iron-beam-zob-16-teh-bar-free',
    'iron-beam-zob-20-esf-bar-free',
    'iron-beam-zob-20-teh-bar-free',
    'iron-beam-zob-22-esf-bar-free',
    'iron-beam-zob-22-teh-bar-free',
    'iron-beam-zob-24-esf-bar-free',
    'iron-beam-zob-24-teh-bar-free',
    'iron-beam-zob-27-esf-bar-free',
    'iron-beam-zob-27-teh-bar-free',
    'iron-beam-zob-30-esf-bar-free',
    'iron-beam-zob-30-teh-bar-free',
    'iron-beam-yazd-14-teh-bar-free',
    'iron-beam-yazd-16-teh-bar-free',
    'iron-beam-yazd-18-teh-bar-free',
    'iron-beam-yazd-24-teh-bar-free',
    'iron-beam-fayco-14-teh-bar-free',
    'iron-beam-fayco-16-teh-bar-free',
    'iron-beam-fayco-24-teh-bar-free',
    'iron-beam-khayyam-20-teh-bar-free',
    'iron-beam-khayyam-16-teh-bar-free',
    'iron-beam-khayyam-14-teh-bar-free',
    'iron-beam-aryan-24-teh-bar-free',
    'iron-beam-atlas-14-teh-bar-free',
    'iron-beam-ahvaz-14-teh-bar-free',
    'iron-beam-mahan-18-teh-bar-free',
    'iron-beam-kermanshah-14-teh-bar-free',
    'iron-mkt-0075-free'
  )
ON CONFLICT (series_id, observed_at) DO NOTHING;
END
$mig$;
-- +goose StatementEnd

-- +goose Down
SELECT 1;
