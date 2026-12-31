-- +goose Up
-- The owner asked (2026-12-31) to show the mobile numbers of the public setadiran notices that 00342 and 00344 left
-- out (6 lots), and to fix the typo «اردبیا» in notice 7 of 9 Dey. Each number goes under the fixed line's row.
UPDATE market.auctions AS a
SET details_fa = regexp_replace(a.details_fa, '(تلفن ثابت[^\n]*)', '\1' || E'\nتلفن همراه: ' || v.mobile)
FROM (VALUES
  ('00000000-0000-4000-a000-00000000b160'::uuid, '09141026270'),
  ('00000000-0000-4000-a000-00000000b168'::uuid, '09171771692'),
  ('00000000-0000-4000-a000-00000000b169'::uuid, '09141026270'),
  ('00000000-0000-4000-a000-00000000b170'::uuid, '09153729756'),
  ('00000000-0000-4000-a000-00000000b171'::uuid, '09188422250'),
  ('00000000-0000-4000-a000-00000000b172'::uuid, '09188422250')
) AS v (id, mobile)
WHERE a.id = v.id AND a.details_fa NOT LIKE '%' || v.mobile || '%';

UPDATE market.auctions
SET location_fa = replace(location_fa, 'اردبیا ', 'اردبیل '), details_fa = replace(details_fa, 'اردبیا ', 'اردبیل ')
WHERE id = '00000000-0000-4000-a000-00000000b173';

-- +goose Down
-- Nothing: staff can edit an auction in the admin.
SELECT 1;
