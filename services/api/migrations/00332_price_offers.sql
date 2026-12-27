-- +goose Up
-- The sellers behind a market price (owner, 2026-12-27): up to five people or companies with their name, phone number and
-- price, entered with the daily prices. It is today's list only, not a history: each entry replaces it. Position 1 is the
-- best offer (scrap: the highest price; raw materials and intermediate products: the lowest) and its price is the series'
-- price (market.price_points). Shown only to plans that see market prices (access.PricesFull).
CREATE TABLE market.price_offers (
  series_id   int      NOT NULL REFERENCES market.price_series (id) ON DELETE CASCADE,
  position    smallint NOT NULL CHECK (position BETWEEN 1 AND 5),
  name        text     NOT NULL CHECK (char_length(name) BETWEEN 1 AND 60),
  phone       text     NOT NULL CHECK (phone ~ '^\+?[0-9]{8,15}$'),
  price_minor bigint   NOT NULL CHECK (price_minor > 0),
  entered_by  uuid,
  updated_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (series_id, position)
);

-- +goose Down
DROP TABLE market.price_offers;
