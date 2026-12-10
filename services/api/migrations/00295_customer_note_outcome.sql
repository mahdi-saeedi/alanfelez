-- +goose Up
-- The result of a sales call, picked from a short list in the «لیست تماس» page (owner, 2026-12-10). Additive: old notes keep NULL.
ALTER TABLE app.customer_notes ADD COLUMN outcome text
  CHECK (outcome IN ('answered', 'no_answer', 'will_renew', 'wont_renew', 'call_back'));

-- +goose Down
ALTER TABLE app.customer_notes DROP COLUMN outcome;
