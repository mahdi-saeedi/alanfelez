-- +goose Up
-- The four «(نمونه)» demo auctions (config/seed/demo/30-auctions.yaml, now removed) are replaced by the real notices of
-- 14 Azar 1405. The owner asked for them to be deleted on 2026-12-06. Only these four fixed ids; a no-op where they are absent.
DELETE FROM market.auctions
 WHERE id IN ('00000000-0000-4000-a000-00000000a001', '00000000-0000-4000-a000-00000000a002',
              '00000000-0000-4000-a000-00000000a003', '00000000-0000-4000-a000-00000000a004');

-- +goose Down
-- Deleted demo rows are not restored.
SELECT 1;
