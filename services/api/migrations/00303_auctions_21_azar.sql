-- +goose Up
-- The 3 metal auction notices of 21 Azar 1405 (owner's Word file «مزایدات 21 آذر», «مزایدات ستاد ایران», given 2026-12-13), same shape as
-- 00301: fixed ids b04a–b04c (a second run adds nothing), each notice's own end date («تا …») is its deadline (end of that day, Tehran),
-- created_at is its start date. Left out: notice 2 (power-plant furnace residue and ash, not a metal; the owner decides) and the empty
-- notice 5 of the file. Metals read plainly: copper wire scrap (40 t), scrap iron; notice 3 has quantity 1 = one lot (unit piece).
-- +goose StatementBegin
DO $mig$
BEGIN
INSERT INTO market.auctions (id, title_fa, metal_id, category, quantity, unit, status, deadline_at, location_fa, details_fa, created_at)
SELECT v.id, v.title_fa, m.id, v.category, v.quantity, v.unit, 'open', v.deadline_at, v.location_fa, v.details_fa, v.created_at
FROM (VALUES
  ('00000000-0000-4000-a000-00000000b04a'::uuid, $a$فروش 40 تن انواع سیم مسی اسقاط$a$, 'copper', 'scrap', 40000, 'kg', '2027-01-10T20:00:00Z'::timestamptz, $a$چهارمحال بختیاری بلوار شریعتی - تقاطع خیابان فردوسی$a$, $a$شرح: فروش 40 تن انواع سیم مسی اسقاط
تاریخ مزایده: 21/9/1405 تا 20/10/1405
شماره مزایده: 1005009004000012
شماره پارتی: 1105009004000018
آدرس: چهارمحال بختیاری بلوار شریعتی - تقاطع خیابان فردوسی
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 35,550,000,000
تلفن ثابت: 32226277
مقدار و تعداد: 40000
منبع: ستاد ایران$a$, '2026-12-12 06:01:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b04b'::uuid, $a$فروش آهن آلات و درب و پنجره حاصل از تخریب$a$, 'iron', 'scrap', 1, 'piece', '2026-12-26T20:00:00Z'::timestamptz, $a$دشتسنان برازجان شبکه بهداشت دشتستان$a$, $a$شرح: ضایعات آهن الات حاصل از تخریب
تاریخ مزایده: 21/9/1405 تا 5/10/1405
شماره مزایده: 1005000383000037
شماره پارتی: 1105000383000039
آدرس: دشتسنان برازجان شبکه بهداشت دشتستان
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 30,000
تلفن ثابت: 33323123
مقدار و تعداد: 1
قیمت پایه: 300,000
قیمت کل: 300,000
منبع: ستاد ایران$a$, '2026-12-12 06:02:00+03:30'::timestamptz),
  ('00000000-0000-4000-a000-00000000b04c'::uuid, $a$مزایده میلگرد حاصل از تخریب سگمنت ها و ستون های بتنی ضایعات شده پروژه شرکت قطارشهری مشهد مقدس-22$a$, 'iron', 'scrap', 131000, 'kg', '2026-12-30T20:00:00Z'::timestamptz, $a$مشهد انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد$a$, $a$شرح: مزایده فروش میلگرد حاصل از تخریب سگمنت ها و ستون های بتنی ضایعات شده پروژه شرکت قطارشهری مشهد مقدس به وزن تقریبی 131 تن
تاریخ مزایده: 21/9/1405 تا 9/10/1405
شماره مزایده: 1005001644000003
شماره پارتی: 1105001644000003
آدرس: مشهد انتهای بلوار رستمی - حاشیه بزرگراه بسیج - ساختمان قطار شهری مشهد
مالیات بر ارزش افزوده: 10.0
مبلغ ریالی ودیعه: 3,078,500,000
تلفن ثابت: 33030402
مقدار و تعداد: 131000
قیمت پایه: 470,000
قیمت کل: 61,570,000,000
منبع: ستاد ایران$a$, '2026-12-12 06:03:00+03:30'::timestamptz)
) AS v (id, title_fa, metal, category, quantity, unit, deadline_at, location_fa, details_fa, created_at)
JOIN market.metals m ON m.slug = v.metal
ON CONFLICT (id) DO NOTHING;
END
$mig$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can delete an auction in the admin.
SELECT 1;
