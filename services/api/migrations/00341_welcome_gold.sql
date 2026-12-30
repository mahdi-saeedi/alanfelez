-- +goose Up
-- Welcome gift (owner, 2026-12-30): after the launch gift (end of 11 Dey 1405) an account that registers for the first
-- time gets 7 days of free Gold. A normal manual subscription (note 'welcome-gift'), created the first time the new account
-- is seen (internal/subscription). One per user, enforced here.
CREATE UNIQUE INDEX subscriptions_welcome_gift_idx ON app.subscriptions (user_id) WHERE note = 'welcome-gift';

-- The switch: admin → «قابلیت‌ها». Off until the owner turns it on.
INSERT INTO app.feature_flags (key, enabled, description, owner)
VALUES ('welcome.gold', false, '7 days of free Gold for accounts registering after the launch gift', 'owner')
ON CONFLICT (key) DO NOTHING;

-- +goose Down
DROP INDEX app.subscriptions_welcome_gift_idx;
DELETE FROM app.feature_flags WHERE key = 'welcome.gold';
