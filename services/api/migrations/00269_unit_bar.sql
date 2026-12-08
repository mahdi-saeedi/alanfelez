-- +goose Up
-- A third price unit, «شاخه» (one bar/pipe/beam, slug 'bar'), for copper pipes and iron beams that are sold per bar
-- (owner, 2026-12-08). The price is stored like any other IRR series (Rial per unit). No weight is attached: a «bar» series is
-- never converted to kg or ton, and the calculator and price alerts skip it.
ALTER TABLE market.price_series DROP CONSTRAINT price_series_unit_check;
ALTER TABLE market.price_series ADD CONSTRAINT price_series_unit_check CHECK (unit IN ('kg', 'ton', 'bar'));

-- +goose Down
ALTER TABLE market.price_series DROP CONSTRAINT price_series_unit_check;
ALTER TABLE market.price_series ADD CONSTRAINT price_series_unit_check CHECK (unit IN ('kg', 'ton'));
