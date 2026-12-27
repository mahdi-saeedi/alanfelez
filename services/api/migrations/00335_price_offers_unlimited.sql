-- +goose Up
-- No limit of five sellers any more (owner, 2026-12-27). 100 only stops a broken file from storing thousands.
ALTER TABLE market.price_offers DROP CONSTRAINT price_offers_position_check;
ALTER TABLE market.price_offers ADD CONSTRAINT price_offers_position_check CHECK (position BETWEEN 1 AND 100);

-- +goose Down
DELETE FROM market.price_offers WHERE position > 5;
ALTER TABLE market.price_offers DROP CONSTRAINT price_offers_position_check;
ALTER TABLE market.price_offers ADD CONSTRAINT price_offers_position_check CHECK (position BETWEEN 1 AND 5);
