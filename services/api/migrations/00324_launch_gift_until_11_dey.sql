-- +goose Up
-- The launch gift lasts until the end of 11 Dey 1405 (owner, 2026-12-22): every free Gold of the launch gift that ended at the end of 1 Dey
-- (2026-12-22 20:30 UTC) now ends at the end of 11 Dey (2027-01-01 20:30 UTC); members need to do nothing. Only gifts (note 'launch-gift')
-- with exactly that end are moved; purchased or staff-granted plans are not touched. Safe to run twice.
UPDATE app.subscriptions
SET ends_at = '2027-01-01 20:30:00+00', updated_at = now()
WHERE note = 'launch-gift' AND status = 'active' AND ends_at = '2026-12-22 20:30:00+00';

-- +goose Down
UPDATE app.subscriptions
SET ends_at = '2026-12-22 20:30:00+00', updated_at = now()
WHERE note = 'launch-gift' AND status = 'active' AND ends_at = '2027-01-01 20:30:00+00';
