-- +goose Up
-- The metal auction notices of 25 Azar 1405 (owner's Word file «مزایدات 25 آذر», «مزایدات ستاد ایران», given 2026-12-17), same shape as 00312:
-- fixed ids b076-b080 (a second run adds nothing), each notice's own end date («تا …») is its deadline (end of that day, Tehran), created_at is
-- its start date. Notice 1 (scrap incl. iron, 40 tons) and notices 3-5 (boilers, two scrap Pride cars: 1 piece each) name no single metal:
-- added as scrap iron like the Meteorology and railway notices of 00309/00312, to be confirmed by the owner. Notice 2 is bare copper wire,
-- 100,000 kg, scrap copper like b067. Notices 4 and 5 share the auction number and have their own party numbers.
-- +goose StatementBegin
DO $mig$
BEGIN
INSERT INTO market.auctions (id, title_fa, metal_id, category, quantity, unit, status, deadline_at, location_fa, details_fa, created_at)
SELECT v.id, v.title_fa, m.id, v.category, v.quantity, v.unit, 'open', v.deadline_at, v.location_fa, v.details_fa, v.created_at
FROM (VALUES
  ('00000000-0000-4000-a000-00000000b076'::uuid, $a$فروش ضایعات از جمله آهن آلات،تجهیزات و سایر اقلام اسقاطی برابر شرایط و اسناد پیوستی$a$, 'iron', 'scrap', 40000, 'kg', '2027-01-02T20:00:00Z'::timestamptz, $a$استان لرستان-شهرستان سلسله(شهر الشتر) -شهرداری الشتر -خیابان آیت اله بروجردی$a$, $a$تاریخ مزایده: 25/9/1405 تا 12/10/1405
شماره مزایده: 1005091795000001
شماره پارتی : 1105091795000001
آدرس: استان لرستان-شهرستان سلسله(شهر الشتر) -شهرداری الشتر -خیابان آیت اله بروجردی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 200,000,000
تلفن ثابت: 32522033
تعداد یا مقدار: 40 تن
منبع: ستاد ایران$a$, '2026-12-16 06:20:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b077'::uuid, $a$فروش 100000 کیلو گرم سیم مسی بدون روکش هوایی مزایده 263/د/405$a$, 'copper', 'scrap', 100000, 'kg', '2026-12-31T20:00:00Z'::timestamptz, $a$بیرجند.بلوار پیامبر اعظم.سایت اداری.شرکت توزیع برق خراسان جنوبی$a$, $a$تاریخ مزایده: 25/9/1405 تا 10/10/1405
شماره مزایده: 1005007011000003
شماره پارتی : 1105007011000003
آدرس: بیرجند.بلوار پیامبر اعظم.سایت اداری.شرکت توزیع برق خراسان جنوبی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 81,380,000,000
تلفن ثابت: 32400450
تعداد یا مقدار: 100000 کیلوگرم
منبع: ستاد ایران$a$, '2026-12-16 06:21:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b078'::uuid, $a$لوازم تاسیسات(دیگ بخار-دیگ آبگرم)$a$, 'iron', 'scrap', 1, 'piece', '2027-01-16T20:00:00Z'::timestamptz, $a$خراسان جنوبی خیابان امام خمینی$a$, $a$تاریخ مزایده: 25/9/1405 تا 26/10/1405
شماره مزایده: 1005092155000009
شماره پارتی : 1105092155000009
آدرس: خراسان جنوبی خیابان امام خمینی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 200,000,000
تلفن ثابت: 32723326
تعداد یا مقدار: 1دستگاه
منبع: ستاد ایران$a$, '2026-12-16 06:22:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b079'::uuid, $a$فروش اسقاطی 2 دستگاه خودرو سواری به مراکز مجاز اسقاط$a$, 'iron', 'scrap', 1, 'piece', '2027-01-03T20:00:00Z'::timestamptz, $a$اصفهان هتل پل ابتدای بلوار آئینه خانه جنب بن بست ماه$a$, $a$تاریخ مزایده: 25/9/1405 تا 13/10/1405
شماره مزایده: 1005003334000002
شماره پارتی : 1105003334000003
آدرس: اصفهان هتل پل ابتدای بلوار آئینه خانه جنب بن بست ماه
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 100,000,000
تلفن ثابت: 36673227
تعداد یا مقدار: 1 دستگاه
منبع: ستاد ایران$a$, '2026-12-16 06:23:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b080'::uuid, $a$فروش اسقاطی 2 دستگاه خودرو سواری به مراکز مجاز اسقاط$a$, 'iron', 'scrap', 1, 'piece', '2027-01-03T20:00:00Z'::timestamptz, $a$اصفهان هتل پل ابتدای بلوار آئینه خانه جنب بن بست ماه$a$, $a$تاریخ مزایده: 25/9/1405 تا 13/10/1405
شماره مزایده: 1005003334000002
شماره پارتی : 1105003334000004
آدرس: اصفهان هتل پل ابتدای بلوار آئینه خانه جنب بن بست ماه
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 100,000,000
تلفن ثابت: 36673227
تعداد یا مقدار: 1 دستگاه
منبع: ستاد ایران$a$, '2026-12-16 06:24:00+03:30'::timestamptz)
) AS v (id, title_fa, metal, category, quantity, unit, deadline_at, location_fa, details_fa, created_at)
JOIN market.metals m ON m.slug = v.metal
ON CONFLICT (id) DO NOTHING;
END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can delete an auction in the admin.
SELECT 1;
