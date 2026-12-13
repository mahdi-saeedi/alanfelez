-- +goose Up
-- Owner (2026-12-13): the two aluminium IME groups get clearer names: «شمش آلومینیوم بورس کالا» → «شمش خالص آلومینیوم بورس کالا»
-- and «آلیاژ آلومینیوم بورس کالا» → «شمش های آلیاژی بورس کالا». Only the group's display name changes: product slugs and series
-- slugs stay the same, so the bulk price Excel files keep working (their «گروه» column is only a label).
UPDATE market.product_groups g SET name_fa = 'شمش خالص آلومینیوم بورس کالا', name_en = 'IME pure aluminum ingot'
FROM market.metals m
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.name_fa = 'شمش آلومینیوم بورس کالا';

UPDATE market.product_groups g SET name_fa = 'شمش های آلیاژی بورس کالا', name_en = 'IME alloy ingots'
FROM market.metals m
WHERE g.metal_id = m.id AND m.slug = 'aluminum' AND g.name_fa = 'آلیاژ آلومینیوم بورس کالا';

-- +goose Down
-- Nothing: staff can rename a group in the admin.
SELECT 1;
