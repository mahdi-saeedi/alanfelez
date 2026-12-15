-- +goose Up
-- The scrap batteries notice of 23 Azar 1405 (notice 6 of the owner's Word file, same notice number as b064/b065), left out of 00309
-- because no metal was named; the owner said (2026-12-15) they are lead batteries: added with the metal lead, 26 pieces. Fixed id b066.
-- +goose StatementBegin
DO $mig$
BEGIN
INSERT INTO market.auctions (id, title_fa, metal_id, category, quantity, unit, status, deadline_at, location_fa, details_fa, created_at)
SELECT v.id, v.title_fa, m.id, v.category, v.quantity, v.unit, 'open', v.deadline_at, v.location_fa, v.details_fa, v.created_at
FROM (VALUES
  ('00000000-0000-4000-a000-00000000b066'::uuid, $a$فروش 6 قلم کالای اسقاط - باطری اسقاط$a$, 'lead', 'scrap', 26, 'piece', '2027-01-03T20:00:00Z'::timestamptz, $a$مشهد بلوار فرهنگ - بین فرهنگ 28 و 30 - شرکت توزیع نیروی برق استان خراسان رضوی$a$, $a$شرح: باطری اسقاط
تاریخ مزایده: 23/9/1405 تا 13/10/1405
شماره مزایده: 1005005166000036
شماره پارتی: 1105005166000174
آدرس: مشهد بلوار فرهنگ - بین فرهنگ 28 و 30 - شرکت توزیع نیروی برق استان خراسان رضوی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 30,000,000
تلفن ثابت: 38937290
تعداد یا مقدار: 26 عدد
منبع: ستاد ایران$a$, '2026-12-14 06:26:00+03:30'::timestamptz)
) AS v (id, title_fa, metal, category, quantity, unit, deadline_at, location_fa, details_fa, created_at)
JOIN market.metals m ON m.slug = v.metal
ON CONFLICT (id) DO NOTHING;
END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can delete an auction in the admin.
SELECT 1;
