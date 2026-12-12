-- +goose Up
-- Launch gift (owner, 2026-12-12): until the end of 30 Azar 1405 everyone with a mobile account gets Gold for free,
-- because the payment gateway isn't connected yet. The gift is a normal manual subscription (note 'launch-gift'),
-- created the first time the account is seen without a plan (internal/subscription). One per user, enforced here.
CREATE UNIQUE INDEX subscriptions_launch_gift_idx ON app.subscriptions (user_id) WHERE note = 'launch-gift';

-- The switch: admin → «قابلیت‌ها». Off: nobody new gets the gift and the website banner disappears.
INSERT INTO app.feature_flags (key, enabled, description, owner)
VALUES ('launch.gold', true, 'Free Gold for every account until the end of 30 Azar 1405 (launch gift)', 'owner')
ON CONFLICT (key) DO NOTHING;

-- +goose Down
DROP INDEX app.subscriptions_launch_gift_idx;
DELETE FROM app.feature_flags WHERE key = 'launch.gold';
