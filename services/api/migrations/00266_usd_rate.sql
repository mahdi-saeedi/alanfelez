-- +goose Up
-- Today's dollar price, shown on the prices page («امروز» card). One value, no history: staff type the new price in admin each
-- day and it replaces the old one (owner, 2026-12-06). Stored in Rial; first value 290 000 Toman as given by the owner.
INSERT INTO app.site_settings (key, value)
VALUES ('usd_rate', jsonb_build_object('rial', 2900000, 'updated_at', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')))
ON CONFLICT (key) DO NOTHING;

-- +goose Down
DELETE FROM app.site_settings WHERE key = 'usd_rate';
