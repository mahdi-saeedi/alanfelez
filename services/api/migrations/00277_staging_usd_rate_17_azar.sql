-- +goose Up
-- Today's dollar price of 17 Azar 1405 (owner, 2026-12-09): 293 000 Toman. STAGING ONLY (written only where the demo seed profile has run):
-- on production the owner types the price in the admin himself, as every day.
UPDATE app.site_settings
SET value = jsonb_build_object('rial', 2930000, 'updated_at', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')),
    updated_at = now()
WHERE key = 'usd_rate' AND EXISTS (SELECT 1 FROM app.seed_runs WHERE profile = 'demo');

-- +goose Down
SELECT 1;
