-- +goose Up
-- Automatic world prices from brsapi.ir (owner, 2026-12-24): every 5 minutes, four metals. Does nothing until the key is
-- saved in the admin. Shown as «LME» (the owner confirmed with the provider that its base metals are LME prices).
INSERT INTO market.sources (slug, name_fa, name_en, provider, config, fetch_interval_s, stale_after_s)
VALUES ('brsapi', 'LME', 'LME', 'brsapi',
        '{"series": {"aluminum-lme": "Al", "copper-lme": "Cu", "zinc-lme": "Zn", "lead-lme": "Pb"}}', 300, 1800)
ON CONFLICT (slug) DO NOTHING;
-- On staging the demo generator also moves these four; stop it, so real prices are not overwritten with made-up ones.
-- (No demo source on production.)
UPDATE market.sources SET config = config #- '{series,aluminum-lme}' #- '{series,copper-lme}' #- '{series,zinc-lme}' #- '{series,lead-lme}'
WHERE slug = 'demo';

-- +goose Down
-- The source stays (price points may refer to it); it is only switched off.
UPDATE market.sources SET active = false WHERE slug = 'brsapi';
