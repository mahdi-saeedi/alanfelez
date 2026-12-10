# PROJECT_CONTEXT.md — الان‌فلز (Alan Felez): Technical Project Handover

> تاریخ تهیه: **۲۰۲۶-۱۲-۰۲ (حدود ۰۶:۲۰ UTC)** · بر اساس فایل‌های واقعی ریپازیتوری (`C:\Users\MOHAMAD\Desktop\alanfelez-work`)، `git`، API زنده‌ی staging/production و کارهای انجام‌شده در گفتگو.
> کاربر این گفتگو هم **مشتری** است و هم گاهی نقش مالک را بازی می‌کند؛ برنامه‌نویس نیست → همه‌چیز را **ساده و به فارسی** توضیح بده. نام فایل‌ها، جدول‌ها و متغیرها دقیقاً مطابق پروژه ثبت شده‌اند. **هیچ رمز یا کلیدی در این سند نیست.**
> **بخش ۱۴ (START HERE) را اول بخوان.** این فایل commit نشده (untracked)؛ فقط در ریشه‌ی پوشه‌ی کاری است.

---

## 1. معرفی و هدف پروژه
- **الان‌فلز** یک سایت **اطلاع‌رسانی بازار فلزات ایران** است: قیمت روز، نمودار قیمت، تحلیل و پیش‌بینی، داده‌ی مزایده‌ی بورس کالا، ماشین‌حساب ارزش بار، اشتراک سه‌سطحی (Free / Silver / Gold) و پیامک قیمت (Gold).
- مشتری (صاحب پروژه) فقط از طریق Claude کار می‌کند؛ توسعه‌دهنده‌ی فنی «مهدی» است (ریپو `mahdi-saeedi/alanfelez`). سرورها روی ArvanCloud (ایران)؛ دو دامنه‌ی `alanfelez.ir` و `alanfelez.com` متعلق به مشتری است.
- زبان پیش‌فرض فارسی (RTL، تاریخ شمسی، ارقام فارسی)، انگلیسی زیر `/en` (پرچم `locale.en`؛ روی staging مرورگر `/en/...` را باز می‌کند و کار می‌کند).
- مخاطب: تاجران، کارخانه‌داران و خریداران ضایعات/فلزات در ایران.
- **منطق کسب‌وکار (فعلی، ۲۰۲۶-۱۲-۰۱):** قیمت جهانی و قیمت **بورس کالا** و **تاریخچه‌ی هر دو** (همه‌ی بازه‌ها) برای همه‌ی کاربران (حتی بدون ورود) باز است. قیمت «بازار» (ضایعات، محصولات میانی بازار، مواد اولیه‌ی بازار) و **تاریخچه‌ی** آن از Silver. تحلیل/پیش‌بینی/مزایده/ماشین‌حساب/پیامک از Gold.
- **قوانین سخت** (از `CLAUDE.md`): نام برند «الان‌فلز» (نه «آلان‌فلز»)؛ متن مشتری کلمه‌به‌کلمه؛ هیچ متن ثابتی در کامپوننت (همه در `messages/{fa,en}.json`)؛ پول = ریال صحیح (`bigint`)، نمایش تومان؛ زمان UTC؛ فقط کلاس‌های CSS منطقی (`ms-`/`me-`)؛ هیچ فونت/CDN خارجی؛ داده‌ی قفل‌شده **هرگز** به مرورگر نمی‌رود؛ هرگز «قیمت قطعی/تضمین سود»؛ کنار قیمت همیشه منبع و زمان.
- حذف‌شده از v1: اعلام بار/آگهی، نشان تأیید، گروه معاملاتی، Matching، پلن Enterprise، API عمومی.

## 2. تکنولوژی‌ها و معماری
- **Monorepo** pnpm 12.6، Node ≥ 24 (`mise.toml`: go 1.27.4, node 24.21.0, pnpm 12.6.0, task 3.53.1, lefthook, sqlc 1.31.1, golangci-lint 2.14.0, k6, helm 3.17.3).
- **Backend** `services/api` (Go 1.27.4): chi v5.3.2، OpenAPI spec-first (oapi-codegen v2.8.0، `contracts/openapi.yaml`)، pgx/v5، sqlc 1.31.1، goose/v3 3.28.0، River 0.47.0، go-redis/v9، minio-go، go-oidc/v3، bluemonday. یک باینری: `cmd/alanfelez {serve|worker|migrate|seed|bootstrap|healthcheck|version}`.
- **Web** `apps/web`: Next.js 16.4.1 (App Router) + React 19.3 + next-intl 4.14.7 + Auth.js 5 beta (Keycloak) + Tailwind 4.3.3 + TS 5.9.
- **Admin** `apps/admin`: Refine 5 + React Router 7 + Vite 8.3 + react-query؛ سرو با `server.mjs`.
- **Keycloak** `services/keycloak` (26.8.2): OTP پیامکی (SPI جاوا در `services/keycloak/extensions`) + تم Keycloakify 11.16 در `apps/keycloak-theme`.
- **DB**: PostgreSQL 16 (CloudNativePG در k3s)، Redis (cache، rate limit، pub/sub SSE).
- **Infra**: Docker Compose (لوکال)، k3s + Helm + Argo CD/Rollouts روی ArvanCloud، GitHub Actions، Sealed Secrets، cert-manager.
- **سرویس‌های خارجی**: sms.ir (پیامک و OTP)، ArvanCloud S3 (ویدیوی مقالات و بکاپ)، ArvanCloud Registry، ArvanCloud MCP (proxy `/mcp`)، Aparat (فریم ویدیو)، درگاه پرداخت (فعلاً **mock**).
- **احراز هویت**: ورود با OTP موبایل؛ API فقط Bearer (go-oidc؛ audience `alanfelez-api`)؛ نقش‌های realm: `staff`، `admin`، `editor`، `support`. کلاینت‌ها: `alanfelez-web`، `alanfelez-admin`، `alanfelez-api-admin`. **حساب کارکنان به سایت عمومی راه ندارد** (پیام «این حساب مخصوص پنل مدیریت است»).
- **ارتباط اجزا**: مرورگر → web (Next؛ همه‌ی داده سمت سرور) → Go API → Postgres/Redis. ادمین مستقیم به API. قیمت زنده با SSE از Go از طریق proxy سایت `/api/prices/stream` (روی staging و production سنجیده شد: در <۱ ثانیه باز می‌شود، >۷۰ ثانیه باز می‌ماند، `: ping` می‌فرستد).

## 3. ساختار فایل‌ها و پوشه‌ها
```
alanfelez-work/
├─ CLAUDE.md, CONTRIBUTING.md, ONBOARDING.md, README.md      # قوانین کار با Claude و مشارکت
├─ PROJECT_CONTEXT.md                                         # همین سند (untracked)
├─ history-import-scripts/                                    # (untracked) اسکریپت‌های مولد migrationهای تاریخچه + README
├─ Taskfile.yml, compose.yaml, mise.toml, lefthook.yml, .env.example
├─ apps/
│  ├─ web/            # سایت عمومی: src/app/[locale]/…, src/components/, src/lib/, messages/{fa,en}.json, CLAUDE.md
│  ├─ admin/          # پنل ادمین: src/pages/*.tsx, src/api.ts, src/i18n.ts, server.mjs
│  └─ keycloak-theme/ # تم ورود
├─ services/
│  ├─ api/            # Go: cmd/alanfelez, internal/*, migrations/00001..00101, queries/*.sql, CLAUDE.md
│  └─ keycloak/       # Dockerfile, extensions (Maven), realm/alanfelez-realm.json
├─ packages/ui/       # tokens.css, fonts, src/format.ts (ارقام/تومان/تاریخ), src/jalali.ts
├─ packages/api-client/  # openapi-fetch + schema.d.ts (تولیدشده؛ دست نزن)
├─ contracts/openapi.yaml    # قرارداد API
├─ config/seed/{reference,demo}/*.yaml   # داده‌ی اولیه (README.md قواعد)
├─ deploy/            # helm/{alanfelez,alanfelez-data}, environments/{local,staging,production}, argocd/, observability/, server/, CLAUDE.md
├─ docs/              # product/SCOPE.md (منبع اصلی)، architecture/ (ARCHITECTURE, ADRها 0001–0031)، guides/، TODO.md (به‌روز)
└─ .github/workflows/{ci,ship,release,publish,rollback,mirror-images}.yml
.claude/  settings.json, hooks/{guard,protect-files,format}.mjs, skills/{ship-change,release-to-production,db-change,update-todo,add-*,paid-feature,…}
```
**مهم‌ترین نقاط توسعه:** `contracts/openapi.yaml` → `services/api/internal/api/*.go` → `apps/web/src/lib/*.ts` + `components/`؛ `services/api/migrations/`؛ `config/seed/reference/{40-prices,45-product-list}.yaml`؛ `apps/web/src/components/prices/{PricesView,PriceTable,AreaChart,ProductPicker,LivePrices}.tsx`؛ `apps/web/src/app/[locale]/chart/page.tsx`؛ `services/api/internal/access/access.go`؛ `services/api/internal/api/prices.go`.

**پکیج‌های Go** (`services/api/internal/`): `access` (ماتریس سطح + `OpenHistory`)، `alerts` (پیامک قیمت)، `api` (handlerها)، `auctions`، `audit`، `auth`، `billing`، `calculator`، `community`، `content`، `identity`، `jobs` (River)، `mcpproxy`، `notify` (SMS)، `payment`(+`mock`)، `platform/*`، `prices` (+`live`, `source`, `source/demo`)، `seed`، `storage`، `subscription`، `support`، `testdb`، `visits`.

## 4. وضعیت صفحات سایت (`apps/web/src/app/[locale]/`)
| مسیر | کار | وضعیت |
|---|---|---|
| `/` | هرو، `GlobalChartCarousel`، کارت قیمت، آخرین مزایده/تحلیل، پلن‌ها | کامل |
| `/prices`, `/prices/[metal]` | `PricesView`: سه گام فلز ← دسته ← بازار؛ گروه‌های تاشو | کامل |
| `/chart` | نمودار (بازه‌ها 1D…MAX)، مقایسه ۴ سری | کامل؛ **تغییرات تازه در `ship/chart-ime-category` (merge نشده)** |
| `/analysis`, `/articles`, `/auctions`, `/faq`, `/contact`, `/plans`, `/about`, `/terms`, `/privacy`, `/account`, `/checkout` | محتوا/CMS/حساب/خرید | کامل؛ `/checkout` درگاه **mock** |
| `/calculator` | ماشین‌حساب (Gold) | فقط staging (`FEATURE_CALCULATOR`)؛ فرمول نهایی نیست |
| `/search` | جست‌وجو | ناقص (۵۰ مقاله‌ی جدید) |
- API routeها: `api/health`, `api/auth/[...nextauth]`, `api/prices/stream`, `api/search`, `api/visit`, `api/checkout/callback`, `api/articles/[id]/image`, `api/community/[id]/image`, `api/auctions/[id]/pdf`.
- `src/proxy.ts`: ریدایرکت میزبان، refresh نشست، `/en` ← فارسی وقتی پرچم خاموش، CSP nonce.

**صفحه‌ی قیمت‌ها** (`components/prices/`):
- `PricesView.tsx`: ۳ گام لینکی؛ روی صفحه‌ی یک فلز فقط دسته‌هایی که فلز محصول دارد. **اگر فلز = `brass` و بازار = `ime` و ردیفی نیست، پیام `prices.brassNoIme` نشان داده می‌شود** («هیچ کالای برنجی در بورس کالای ایران عرضه نمی‌شود؛ برنج یک آلیاژ است…»؛ fa و en). ستون کناری (`aside`) حالا `min-w-0` دارد (نام‌های بلند انگلیسی صفحه را در موبایل پهن می‌کردند).
- `PriceTable.tsx`: جدول/کارت موبایل؛ جعبه‌های تاشو (`FOLD_AT`) با میانگین؛ ترتیب بخش‌ها: **قیمت جهانی و بورس کالا** ← «مواد اولیه معدنی» ← بازار آزاد؛ همه‌ی جعبه‌ها بسته شروع می‌شوند؛ «باز کردن همه».
- `LivePrices.tsx`: SSE؛ وضعیت اولیه حالا «متصل» است و «Reconnecting…» فقط بعد از خطای واقعی (`es.onerror`) می‌آید.
- `AreaChart.tsx`: خط از **تمام نقاط** می‌گذرد؛ حفره‌ها با **خط مستقیم** وصل می‌شوند (تصمیم مشتری ۲۰۲۶-۱۱-۳۰؛ `chart-gaps.ts` PR #180 ساخته و با PR #182 **برگردانده شد**).
- `ProductPicker.tsx`: انتخاب محصول با جست‌وجو؛ فقط محصولات **دسته‌ی انتخاب‌شده** (تغییر ۲۰۲۶-۱۲-۰۱، production v0.50.0).

**صفحه‌ی نمودار** (`chart/page.tsx`): `CATS = ["global","intermediate","scrap","raw"]` روی main؛ در شاخه‌ی `ship/chart-ime-category` (کامیت `739319e`، **هنوز merge نشده**) تبدیل شده به `["global","ime","intermediate","scrap","raw"]`، `catOf()` برای `market.slug==="ime"` مقدار `"ime"` می‌دهد (برچسب `chart.categories.ime` = «بورس کالای ایران»/«Iran Mercantile Exchange»). همان شاخه: اگر بازه‌ی خواسته‌شده برای سری بورس <۲ نقطه دارد، بازه‌ی بعدی که دارد نشان داده می‌شود و یادداشت `chart.rangeWidened` می‌آید. `chartLocked` برای رایگان فقط سری‌های **غیرجهانی و غیر-ime** را قفل می‌کند.

## 5. طراحی رابط و تجربه
- **رنگ‌ها** (`packages/ui/tokens.css`): bg `#f2f2f0`, surface `#fff`, surface-2 `#f8f8f6`, graphite `#1c2331`/`#2d3748`/`#3d4a5c`, hero `#282e3b`, silver `#6b7280`/`#9ca3af`, border `#e2e2df`/`#c8c8c4`, gold `#c9a227`/`#e8c547`/`#a8841a`, up `#16a34a`/`#dcfce7`, down `#dc2626`/`#fee2e2`, info `#2563eb`/`#dbeafe`, text `#1a1a1f`/`#4b5563`/`#9ca3af`؛ radius کارت ۱۴px، کنترل ۱۰px.
- **فونت**: Vazirmatn (self-host، `packages/ui/fonts/`).
- **RTL**: فقط کلاس‌های منطقی؛ نمودارها `dir=ltr`؛ mobile-first (۳۶۰px)؛ جدول زیر `md` کارت.
- **Header/Footer/ناوبری**: `src/lib/nav.ts` (`MAIN_NAV`، `MORE_NAV`)، `Header`+`StickyHeader`، `MobileNav`+`BottomTabs`، `Footer` (لینک‌های اجتماعی/تلفن از تنظیمات سایت).
- **i18n**: `messages/fa.json` و `en.json` ۲۹ namespace یکسان؛ هر رشته‌ی جدید در هر دو. قالب‌بندی فقط از `@alanfelez/ui/format`.
- **نکات طراحی ثبت‌شده:** جعبه‌ی هر گروه با سربرگ تیره + فلش طلایی وقتی باز است؛ بازار با برچسب کوچک؛ آیکن‌ها duotone (نه ایموجی)؛ انیمیشن‌ها با `prefers-reduced-motion` خاموش.
- **مشکل ثبت‌شده:** در صفحه‌ی `/en/chart` با عرض ≈۱۰۰۰px دکمه‌ی «Sign up» هدر ۵۰px بیرون می‌زند (پیمایش افقی). موبایل درست است. **اصلاح نشده.**
- برچسب «Category» در موبایل ۳۷۵px کوتاه می‌شود («Categor…»): جزئی، اصلاح نشده.

## 6. دیتابیس و اطلاعات
**Schemaها:** `market`، `app`، `river`. مهاجرت‌ها `00001`..**`00101`** روی `main` (آخرین: `00101_ime_english_names_fix.sql`). `DATA_MODEL.md` تا حدی کهنه است؛ به migrationها اعتماد کن.

**`market.*`:** `metals` (aluminum, copper, zinc, lead, brass, cast-iron, iron)؛ `product_categories` (`raw`, `intermediate`, `scrap`)؛ `markets` (`ime` بورس کالای ایران [scope domestic]، `free` بازار، `global` قیمت جهانی)؛ `product_groups` (UNIQUE(metal_id, category_id, name_fa))؛ `products` (`active=false` یعنی پنهان با حفظ تاریخچه؛ `name_fa`, `name_en`, `group_id`, `sort`)؛ `sources`؛ `price_series` (slug یکتا با CHECK `^[a-z0-9-]+$`؛ `currency` IRR|USD، `unit` kg|ton، `is_base`، `max_jump_bp`=1500، `active`)؛ `price_points` (`price_minor`، `status` published|quarantined|rejected، `is_manual`، `entered_by`، **UNIQUE(series_id, observed_at)** — ردیف rejected هم آن زمان را اشغال می‌کند)؛ `price_latest` (آخرین قیمت + `prev_close_minor` + `updated_at`)؛ `source_runs`؛ `auctions`, `auction_files`.
- **واحد ذخیره:** ایران = **ریال بر کیلو** (مواد اولیه از 00059 ریال بر تن)؛ جهانی = سنت دلار بر تن. نمایش تومان = ریال ÷ ۱۰.
- **قراردادهای slug:** سری بازار `…-free`؛ سری بورس = **slug محصول + `-ime`** (محصول: `{فلز}-ime-{نماد با حروف کوچک}` که `-00` آخر برای آلومینیوم/روی/مس/چدن حذف می‌شود ولی برای آهن (`iron-ime-…-00`) می‌ماند؛ `.` و کاراکترهای غیرمجاز → `-`).
- **بورس کالا (IME):** هر نماد یک محصول «نوع (تولیدکننده)» در دسته‌ی `intermediate` (همه‌ی ردیف‌های بورس زیر «قیمت جهانی و بورس کالا» نشان داده می‌شوند). جعبه‌ها (`product_groups`) برای هر فلز:
  - آلومینیوم: «شمش آلومینیوم بورس کالا»، «آلیاژ آلومینیوم بورس کالا»، «بیلت و مفتول بورس کالا»، «اکسید و هیدروکسید آلومینیوم بورس کالا».
  - روی: «شمش روی بورس کالا»، «خاک روی بورس کالا».
  - سرب: «شمش سرب بورس کالا» (۶ نماد). مس: «مس کاتد بورس کالا»، «مس مفتول بورس کالا»، «سیم و مفتول مسی بورس کالا»، «اسلب و بیلت مسی بورس کالا»، «سرباره مس بورس کالا». چدن: «شمش چدن بورس کالا». آهن: میلگرد، شمش بلوم، تیرآهن، نبشی، ورق، ناودانی، تختال «… بورس کالا» + «ریل آهن بورس کالا» + «آهن اسفنجی بورس کالا». برنج: **هیچ**.
  - **۱۹۴۲ نماد/محصول** از فایل‌ها ساخته شد؛ محصولاتی که از ۱۴۰۴/۰۹/۱۰ (۲۰۲۵-۱۲-۰۱) معامله نشده‌اند **غیرفعال (مخفی)** ساخته شدند (آلومینیوم/روی/مس ۱۵۳، آهن ۹۱۶)، به‌جز سرب، خاک روی و چدن که همیشه نمایش داده می‌شوند. فعال‌کردن‌شان با یک migration یا ادمین («فلزات و محصولات») ممکن است (تاریخچه‌شان در پایگاه است).
  - قیمت هر نماد/روز = **مجموع ارزش معامله ÷ مجموع حجم همان روز** (ستون‌های «ارزش معامله (هزارریال)» و «حجم قرارداد»؛ فایل «تن» می‌نویسد ولی نتیجه ریال بر کیلو است؛ آزمون: شمش ۹۹٫۸ آلومینیوم `۸٬۸۸۳٬۲۸۳` ریال = ۸۸۸ هزار تومان)؛ `observed_at` = ۱۲:۰۰ تهران؛ منبع `market.sources.name_fa='بورس کالای ایران'`؛ ردیف‌های فقط‌عرضه (بدون قیمت/حجم) استفاده نمی‌شوند.
  - **قیمت‌های آزمایشی** (fake) سری‌های بورس آلومینیوم/روی/مس/سرب/چدن/آهن‌اسفنجی (00095) و سایر آهن بورس (00097) `rejected` شدند (پاک نشدند). سری‌های بورس بدون نماد در فایل‌ها قیمتشان ردشده و بدون قیمت‌اند (۴۲ محصول قدیمی آهن + چند آلومینیوم/مس).
  - `price_latest.prev_close_minor` برای سری بورس **NULL** است وقتی قیمت قبلی بیش از ۱۰ روز قدیمی‌تر است (00099) تا «Top gainers» درصد بی‌معنی نشان ندهد.
  - **نام انگلیسی** (`products.name_en`) برای ۱٬۸۷۳ محصول بورس (00100) + ۱۹۹ اصلاح دستی (00101). مولد: `history-import-scripts/en_names.py` (دیکشنری کلمات؛ شرکت‌ها با کلمه‌ی «سر» در آخر: «Kaveh Steel Industries»). نام‌گذاری شرکت‌ها مطابق املای رسمی نیست.
- **`app.*`:** `plans`, `plan_prices`, `feature_flags` (`locale.en`, `payments.enabled`, `page.licenses`, …), `site_settings`, `seed_runs`, `audit_log`, `users`, `orders`, `payments`, `subscriptions`, `subscription_sms_metals`, `entitlement_usage`, `refunds`, `notifications`, `calculations`, `price_alerts`, `price_update_cursor (metal_id, market, notified_through)`, `sms_prefs`, `article*`, `faq_*`, `pages`, `contact_messages`, `tickets`, `community_*`, آمار بازدید، `customer_notes`.
- **Seed:** `config/seed/reference/` (همیشه؛ `insert_missing`؛ **یک‌بار** اعمال می‌شود)، `config/seed/demo/` (فقط لوکال/staging). **تغییر داده‌ی موجود production = migration یا ادمین، نه ویرایش seed.** `45-product-list.yaml` هنوز ردیف `brass-fittings` (حذف‌شده با 00091) را دارد (روی سایت‌های فعلی اثری ندارد؛ ویرایشش محصولات حذف‌شده‌ی کارکنان را برمی‌گرداند).
- **مولد demo** (`config/seed/demo/10-demo.yaml`): روی staging برای سری‌های `aluminum-ingot-ime, zinc-ingot-ime, lead-ingot-ime` (و قبلاً چند سری دیگر) برای هر روز یک قیمت ۱۲:۰۰ می‌نویسد؛ تاریخچه‌ی واقعی را می‌پوشاند → روی production وجود ندارد.

## 7. پنل مدیریت (`apps/admin`)
- ورود OIDC با Keycloak؛ نقش‌ها: `staff` (فقط‌خواندن/فروش)، `support`، `editor` (قیمت، محتوا، مزایده)، `admin` (همه + تنظیمات + اعطای پلن + پرچم‌ها + کارکنان). مرز واقعی نقش‌ها در Go (`requireRoles`).
- صفحه‌ها (`src/pages/`): Dashboard، Activity، Analytics، Visits، SmsLog، **Prices**، **Bulk** (CSV/xlsx)، Quarantine، **Catalog** (محصول/گروه/دسته؛ همین‌جا محصولات مخفی بورس را فعال می‌کنی)، Auctions، Sources، Articles، Community، Categories، Faq، Pages، Support، Users، Revenue، Orders، Subscriptions، Settings، Staff، Flags، Markets/Plans.
- ادمین صفحه‌ی جدا برای بورس ندارد؛ audit مستقل نیست (در Go نوشته می‌شود).

## 8. منطق‌ها و محاسبات مهم
- **ماتریس سطح** (`internal/access/access.go`): `prices.base`/`chart.basic`/`articles.read` = free؛ `prices.full`/`chart.full`/`news.read`/`community.*` = silver؛ `analysis.read`/`forecast.read`/`auctions.read`/`calculator.use`/`alerts.sms`/`support.priority` = gold.
  - **`OpenHistory(marketSlug, marketScope)`** (جدید، #201): `scope=="global" || slug=="ime"` → تاریخچه برای همه باز؛ `ListSeriesPoints` (`internal/api/prices.go`) فقط برای سری‌های غیر-OpenHistory `chart.full` می‌خواهد. `chart.history_days` = **۰ (نامحدود) برای همه‌ی پلن‌ها** (قبلاً Free ۳۰). سری غیر-base بدون `prices.full` همچنان ۴۰۳ است.
  - تغییر ماتریس پلن طبق CLAUDE.md باید مالک هم ببیند؛ این بار مشتری مستقیم خواست و در `docs/TODO.md` ثبت شد.
- **ورود قیمت** (`prices/service.go`, `rules.go`): `JumpBp`؛ منبع خودکار با پرش > `max_jump_bp` → quarantined؛ دستی بدون `Force` → رد؛ `NextLatest`.
- **Billing**: دوره‌ها ۳۰/۹۰/۳۶۵؛ Silver 10M/28.5M/102M، Gold 20M/57M/204M ریال؛ پیامک پولی هر فلز ۱٬۰۰۰٬۰۰۰ ریال/ماه؛ بازگشت وجه ۷ روز بدون استفاده از قابلیت پولی.
- **پیامک قیمت** (`internal/alerts/auto.go`): «قیمت‌ها به‌روزرسانی شد» (`MetalPriceChanges`: `price_latest.updated_at > price_update_cursor.notified_through`، دسته‌ای، ۱۵ دقیقه سکوت، بیرون ۲۲–۰۸) و هشدار ±۱۰٪ (`BigDailyMoves`، `MoveWindow=36h`). **هر migration که `price_latest` را بازسازی می‌کند باید `updated_at = now() - 3 days` بگذارد و `price_update_cursor.notified_through` را همان‌قدر جلو ببرد** (الگوی 00088) وگرنه مشترکان پیامک می‌گیرند.
- **Jobها** (River): Fetch، Cleanup، ExpireOrders (۵ دقیقه)، Remind (ساعتی)، Alerts و Greet (دقیقه‌ای).
- **منبع قیمت:** فقط `manual` و `demo`؛ هیچ adapter واقعی نیست. منبع نمایشی: «بازار»، «بورس کالای ایران»، «قیمت جهانی».
- **ماشین‌حساب:** خالص = وزن×(۱−ناخالصی٪)؛ ارزش = خالص×قیمت×(۱−کسر٪) − حمل؛ نهایی نشده.

**الگوریتم‌های واردکردن تاریخچه** (مولدها در `history-import-scripts/`، مسیرهای آن‌ها به scratchpad موقت اشاره می‌کند):
1. تاریخ شمسی→میلادی: `j2g` (آزمون: 1405/09/01 = 2026-11-22؛ 1405/09/10 = 2026-12-01).
2. ضایعات: پست‌های کانال (هزار تومان/کیلو → ریال ×۱۰) → نگاشت به slugهای `…-free` → تمیزکاری ±۳۰ روز (اصلاح ×۱۰/÷۱۰ فقط با تأیید همسایه) → حذف >۲۵٪ از قیمت‌های بارگذاری‌شده → `INSERT … FROM (VALUES …) … ON CONFLICT DO NOTHING` که روزی را که قیمت منتشرشده دارد رد می‌کند → بازسازی `price_latest` (`DISTINCT ON … ON CONFLICT DO UPDATE`).
3. **فرمول‌های مشتری** (فقط در روزهای بدون پست واقعی؛ از 00082/00084): «دم قیچی برنجی» = زرد بار ×۱٫۱۰؛ «مس آسیابی» = مس ذوبی ×۱٫۰۱۸۵؛ «مس کابلی سیاه» = مس کابلی قرمز ×۰٫۹۹۳۳؛ گرد به ۱٬۰۰۰ تومان.
4. **خانواده‌ی چدن** (00087): از چدن درشت‌بار با ضرایب مشتری: ریزبار ×۰٫۹۹۱۲۹، داکتیل ریزبار ×۱٫۰۷۸۹۳، داکتیل درشت‌بار ×۰٫۹۴۲۱۶، سوفاله ×۰٫۸۵۳۱۶، نایهارد ×۲٫۱۷۳۰۵. سطح خود درشت‌بار = «چدن» فایل ۱۱ (امروز ۷۳٬۰۰۰ تومان؛ **عمداً** به ۶۵٬۸۰۶ مشتری مقیاس **نشد**).
5. **پرکردن حفره/کوتاه‌ها با ضریب هم‌فلز** (00085، 00087): برای هر حفره >۳۰ روز، پایدارترین محصول هم‌فلز (MAD نسبت ≤۶٪، تغییر ≤۱۲٪)، نسبت از روزهای مشترک ±۴۵ روز، درون‌یابی خطی؛ فقط قیمت‌های واقعی مرجع هستند نه تخمین‌ها.
6. **پیک‌ها** (00090، 00093): تغییر روزانه >۱۰٪ اشتباه است (مشتری)؛ 00090 در هر سری ضایعات «بزرگ‌ترین زنجیره‌ی بدون جهش» (وزن ×۴ برای فایل اصلی سری) را نگه می‌دارد و بقیه را با تخمین ضریب هم‌فلز جایگزین/ردّ می‌کند؛ 00093 قیمتی را که >۱۵٪ از میانه‌ی دو قیمت قبل و دو قیمت بعد (≤۱۰ روز) دور است ردّ می‌کند.
7. **بورس:** بخش ۶ (value÷volume، مخفی‌سازی ۱ ساله، ردّ قیمت‌های آزمایشی، `prev_close` حداکثر ۱۰ روز).

## 9. اتصال به سرویس‌ها و زیرساخت
- GitHub: `mahdi-saeedi/alanfelez` (عمومی؛ `main` محافظت‌شده نیست).
- دامنه‌ها — production: `alanfelez.ir`, `api.`, `auth.`, `admin.`؛ staging: `staging.alanfelez.ir`, `api.staging.…`, `auth.staging.…`, `admin.staging.…`. `alanfelez.com` → ریدایرکت.
- **Deploy** (ADR-0026؛ **هرگز روی main push نکن**):
  1. شاخه‌ی کاری از `origin/main`؛ تست محلی (بخش ۱۴).
  2. `git push origin HEAD:refs/heads/ship/<slug>` → `ship.yml`: همه‌ی CI، سپس PR و squash-merge و `release.yml` (تصویر `sha-<12>` در `deploy/environments/staging/values.yaml` ← Argo CD ← staging؛ **۱۰–۲۰ دقیقه**؛ بعد از کامیت `chore(deploy): staging → sha-…` پادها هنوز ~۵–۱۵ دقیقه طول می‌کشد).
  3. با «بفرست روی سایت اصلی» مشتری: `git commit --allow-empty -m "chore: publish production"` (پیام **بدون** `skip`) و `git push origin HEAD:refs/heads/publish/production` → `publish.yml` همان تصویرهای staging را `vX.Y.Z` می‌کند (feat → minor)؛ Argo CD با canary اعمال می‌کند (~۱۰–۲۰ دقیقه). rollback: شاخه‌ی `rollback/production`.
  - **تله‌ها:** push کامیت `[skip ci]` (کامیت deploy) به `publish/production` هیچ workflow‌ای راه نمی‌اندازد؛ push دوباره به همان نام `ship/<slug>` ممکن است اجرای جدید بسازد ولی **force-push توسط hook ممنوع است** → برای rebase نام تازه (`-2`, `-3`) بده؛ اگر دو شاخه هر دو `docs/TODO.md` را عوض کنند، دومی در «Merge into main» تداخل می‌دهد (CI سبز ولی merge شکست) → rebase، حل تداخل، نام تازه.
  - شاخه‌های `ship/*` قدیمی زیادی روی remote مانده‌اند (بی‌اثر).
- **وضعیت فعلی (۲۰۲۶-۱۲-۰۲):** production = **`v0.51.0`** (= `sha-1db1c98`؛ شامل همه‌ی migrationها تا 00093). staging = `sha-41a0097` (+ در راه: `51fb35a` = merge شده‌ی #202 با 00101 و `min-w-0` که دیپلوی‌اش هنوز نیامده بود). `main` = `51fb35a`.
- **متغیرهای محیطی** (فقط نام): `APP_ENV`, `HTTP_ADDR`, `DATABASE_URL`, `REDIS_URL`, `OIDC_ISSUER_URL`, `OIDC_JWKS_URL`, `OIDC_AUDIENCE`, `KEYCLOAK_ADMIN_*`, `SEED_DIR`, `SEED_PROFILES`, `PRICES_DEMO_ALLOWED`, `PAYMENTS_GATEWAY`, `SMS_PROVIDER`, `SMSIR_API_KEY`, `SMSIR_TEMPLATES`, `STORAGE_*`, `MCP_UPSTREAM`؛ وب: `AUTH_URL`, `AUTH_SECRET`, `AUTH_KEYCLOAK_*`, `SITE_URL`, `SITE_INDEXABLE`, `API_INTERNAL_URL`, `FEATURE_CALCULATOR`, `CSP_FORM_ORIGINS`, `MEDIA_ORIGINS`؛ ادمین: `ADMIN_API_URL`, `ADMIN_OIDC_*`. رمزها SealedSecret در `deploy/environments/<env>/secrets/`.
- **لوکال:** `task up`، `task otp`، `task check`. **روی این ماشین Go و Task نصب نیستند** (CI اجرا می‌کند)؛ `gh` نصب نیست؛ GitHub API بی‌توکن سقف دارد (از `git fetch`/`git ls-remote` استفاده کن؛ برای وضعیت CI `…/actions/runs?branch=ship/<slug>` را کم‌تعداد بزن).
- **Guardها** (`.claude/hooks/`): `guard.mjs` (kubectl با `--context` صریح؛ production فقط‌خواندنی؛ push به main و force-push ممنوع)، `protect-files.mjs`، `format.mjs`. دورشان نزن.
- **حافظه‌ی Claude:** `C:\Users\MOHAMAD\.claude\projects\C--Users-MOHAMAD-Desktop-alanfelez-work\memory\` (`MEMORY.md`, `scrap-history-rules.md`, `iron-scrap-history-reminders.md`, `ime-history-rules.md`).

## 10. تصمیمات و توافقات (باید رعایت شوند)
**کلی**
- هر ارسال به staging/production **فقط با درخواست مشتری در چت**. production فقط بعد از «بفرست روی سایت اصلی» و دقیقاً همان‌چیزی که staging دارد. مشتری گاهی صریح گفته «برای این مورد نیاز نیست اجازه بگیری» (پیک‌ها): فقط همان مورد.
- migration ادغام‌شده ویرایش نمی‌شود؛ شماره‌ی بعدی؛ migrationها ترتیبی‌اند (شماره‌ی بعدی را بعد از merge قبلی push کن).
- migration **بدون** `CREATE TEMP TABLE` (sqlc آن را مدل می‌بیند و `task generate:check` می‌شکند) → `WITH … VALUES` یا `INSERT … FROM (VALUES …)`.
- هر migration بزرگ: روی Postgres 16 در Docker دوبار، و `sqlc generate` (Docker `sqlc/sqlc:1.31.1`) بدون تغییر در `services/api/internal`.
- پیامک: هر واردکردن تاریخچه نباید پیامک بفرستد (بخش ۸).
- قیمت‌ها اطلاعات و تخمین‌اند؛ «قطعی/تضمین» ممنوع. نام برند «الان‌فلز».

**تاریخچه‌ی ضایعات (مشتری)**
- فقط **داده‌ی واقعی**؛ فایل‌های ساختگی رد؛ قیمت قبلی‌ها اولویت دارند (فایل جدید فقط روزهای خالی را پر می‌کند)؛ یک کانال اصلی برای هر سری؛ کانال‌های دیگر فقط جایی که تا ±۱۵٪ موافق‌اند.
- نگاشت‌ها: مس یک/کابلی/ضخیم/مفتول = مس کابلی قرمز؛ «نرم شاخه»/«شاخه بار» = «ضایعات آلومینیوم نرم درهم»؛ «آلمینیوم نرم شاخه بار در پنجره» = پروفیل و شاخه؛ «فلز رانی/رانی» = قوطی رانی؛ «برنج/برنج لبار» = «برنج سفید بار (لپ بار)»؛ «خشک یکدست درشت» = آلومینیوم خشک درهم؛ «سفاله نرم/خشک» = سوفاله آلومینیوم نرم/خشک؛ باتری ماشین/ماشینی/خشک/خراب = باتری خشک؛ «سنگین» (یک و دو، درب و پنجره، برشی) = هم «آهن سنگین» هم «درب و پنجره آهنی»؛ «حلب نو (شرکتی)» جایگزین «فله حلب نو» (قیمت‌های قدیمی ردشده)؛ «چدن» فایل ۱۱ = ضایعات چدن درشت‌بار؛ «چدن ریز بار» و «سفاله چدنی» → ریزبار و سوفاله چدن.
- **نخواسته‌ها:** استیل، داغونی، دینام، آرمیچر (پوسته‌ی آهنی)، ظرف غذایی، سیم افشان/درهم، نما، ترانس هسته، شوفاژ/خشکه موتوری، سرب خشک «پارسه»، رادیات کولری، «کابل» (فعلاً)، باتری یو‌پی‌اس، قلع، زینک، روی ضایعاتی.
- **ضایعات روی عمداً پنهان است** (00060). **ضایعات سرب دقیقاً ۴ محصول:** سرب نرم، سرب خشک، باتری خشک، باتری موتوری (00080؛ «ضایعات باتری سربی» و «ضایعات لوله و ورق سربی» پنهان). **دو محصول برنج حذف شدند:** «ته میل برنجی»، «شیرآلات برنجی» (00091). «مس کابلی قرمز» ۷–۱۰ آذر ۱۴۰۵ = ۲٬۸۰۰٬۰۰۰/۲٬۹۰۰٬۰۰۰/۲٬۹۸۰٬۰۰۰/۳٬۰۳۰٬۰۰۰ تومان (00092).
- جعبه‌های آلومینیوم بازار: «ضایعات آلومینیوم نرم»، «ضایعات آلومینیوم خشک» (00089). اکسید/هیدروکسید آلومینیوم بورس در ردیف‌های بورس (00089/00094).
- اجازه‌ی صاحبان کانال‌ها: مشتری گفت همه‌ی فایل‌ها را با اجازه‌ی صاحبانشان داده و **دیگر نپرس**.
- حفره‌ی مشترک اسفند–فروردین (۱۴۰۴/۱۲/۰۹ تا ۱۴۰۵/۰۱/۲۷ ≈ ۲۰۲۶-۰۲-۲۸ تا ۰۴-۱۶): در هیچ فایلی نیست؛ با خط وصل می‌شود.
- «ریسک‌های تخمینی» (دم قیچی، آسیابی، سیاه، سوفاله‌های آلومینیوم، حفره‌های پرشده، چدن) **مشتری تأیید کرد؛ ریسک ثبت نکن.**

**بورس کالا (مشتری، ۲۰۲۶-۱۲-۰۱)**
- همه‌ی نمادهای فایل‌ها (به‌جز سرب که همه‌ی ۶ نماد با تاریخچه‌ی کوتاه‌شان) محصول شوند؛ **مخفی‌سازی بر اساس «معامله در ۱ سال گذشته» مورد تأیید مشتری است** (او یک‌بار «۳ سال» نوشت ولی در پیام آخر همین ۱ سال را «خوب» دانست).
- **«گواهی سپرده شمش سرب» حذف شود** (و فایل سرب جایش).
- دسته‌ها کم و با کلیک باز شوند (نه شلوغ).
- **برنج:** وقتی بورس انتخاب شود، پیام «هیچ کالای برنجی در بورس کالا عرضه نمی‌شود…» (fa/en).
- قیمت‌های آزمایشی بورس حذف و جایگزین (ردّ، نه پاک).
- نمودار بورس برای رایگان باز؛ «بورس کالای ایران» دسته‌ی جدا در نمودار؛ نام‌های انگلیسی ترجمه شوند.
- تصمیم‌های من که مشتری نپذیرفته/نرد کرده: ندارم؛ همه‌ی موارد بالا پذیرفته شد.

## 11. مشکلات و باگ‌ها
**رفع‌شده (مهم):** نقاط demo روی staging تاریخچه را می‌پوشاندند (00065/00073)؛ قیمت دستی ۵۶۰ دلار آهن (00062)؛ temp table در migration؛ ۵ قیمت مس ذوبی ۸۰۰–۸۱۰ هزار (00077)؛ پیک‌های ضایعات (00090/00093: دو فایل با سطح ۱۱۳ و ۷۰ هزار برای قوطی رانی در فروردین–اردیبهشت ۱۴۰۴ و … پرش می‌کردند)؛ «Top gainers» با +۸۵۷٪ (00099)؛ صفحه‌ی قیمت‌ها در موبایل ۶۸۷px پهن بود (`aside` بدون `min-w-0`)؛ «Reconnecting…» اولیه؛ انتشار با کامیت `[skip ci]` اجرا نمی‌شد.
**شناخته‌شده/باز:**
- **CI «Smoke test (Docker Compose)»** دو بار روی کامیت بی‌تقصیری قرمز شد (۸۷ ثانیه، `docker compose up --wait` exit 1) ولی `alanfelez bootstrap` روی Postgres تازه با همان کامیت **بدون خطا** تمام می‌شد → احتمالاً گذرا؛ لاگ CI بدون دسترسی ادمین خوانده نمی‌شود. راه بازتولید محلی: `docker build -f services/api/Dockerfile -t af-api-debug .` و `docker run --network … -e DATABASE_URL=… -e SEED_PROFILES=reference af-api-debug bootstrap` (کار می‌کند؛ `go build` مستقیم در Docker به‌خاطر TLS شبکه شکست می‌خورد).
- هدر انگلیسی در ≈۱۰۰۰px (بخش ۵)؛ برچسب «Category» کوتاه در موبایل.
- نام‌های انگلیسی IME نویسه‌گردانی‌اند (املای رسمی نیستند).
- ۴۲ محصول قدیمی بورس آهن و چند محصول بورس آلومینیوم/مس بدون نماد در فایل‌ها بی‌قیمت‌اند.
- «لوله مس»: فایل ۱۰ ۱٫۷ برابر بالاتر بود، استفاده نشد؛ ۸۹ روز دارد.
- شیرآلات برنجی/دم قیچی… در seed (`45-product-list.yaml`): بخش ۶.
- درگاه پرداخت واقعی (F13)، منبع قیمت خودکار (F5)، `/search` ناقص، ماشین‌حساب فقط staging، production «حالت آزمایشی» (`indexable=false`).
- نمودار تاریخچه‌ی بازار برای رایگان قفل (تصمیم مشتری)؛ نمودار سری‌های جهانی/بورس برای رایگان باز.
- `docs/product/OPEN_QUESTIONS.md` و DATA_MODEL تا حدی کهنه‌اند.
- محدودیت ابزار: Go/Task/gh نصب نیستند؛ نمی‌توانم با حساب نقره‌ای/طلایی وارد شوم (رمز/کد را نباید بدهند)؛ فقط رایگان (بدون ورود) را می‌بینم.
- **اجرای 00099–00101 روی production هنوز نشده؛ تست‌شان فقط روی Postgres بازسازی‌شده و staging بوده.**

## 12. کارهای انجام‌شده و باقی‌مانده
**Completed (روی production v0.51.0):** تاریخچه‌ی قیمت جهانی ۷ فلز (00061–00065)؛ آهن اسفنجی بورس (۱۲ محصول، 00066–00068)؛ تاریخچه‌ی ضایعات از ۱۱ فایل (00069–00087)، چهار محصول سرب (00080)، حذف دو محصول برنج (00091)، قیمت مس قرمز ۷–۱۰ آذر (00092)، تعمیر پیک‌ها (00088–00090، 00093)، فیلتر نمودار (محصولات هر دسته)، جعبه‌ها و نام‌ها (00089)؛ پیامک‌های صامت برای واردکردن‌ها.
**Completed (فقط staging + main، منتظر تأیید و «بفرست روی سایت اصلی»):**
- بورس: 00094 (محصولات و جعبه‌ها، حذف «گواهی سپرده»)، 00095 (۱۰٬۷۵۴ قیمت)، 00096–00098 (آهن: ۱٬۲۸۳ محصول، ۳۳٬۴۷۰ قیمت)، 00099 (`prev_close` ≤۱۰ روز)، 00100–00101 (نام انگلیسی)، پیام برنج، تاریخچه‌ی باز برای رایگان (`access.OpenHistory`، #201)، «Reconnecting»، `aside min-w-0` (#202).
**In Progress:**
- `ship/chart-ime-category` (کامیت `739319e`): دسته‌ی «بورس کالای ایران» در نمودار + باز شدن بازه‌ی خالی. CI در جریان یا منتظر merge؛ بعد از آن باید روی staging با داده‌ی واقعی در fa/en/موبایل چک شود (هنوز در مرورگر دیده نشده).
- دیپلوی staging برای `51fb35a` (merge #202): پادها را بعد از آمدن کامیت `staging → sha-51fb35a…` با `GET /v1/prices?metal=iron&market=ime` (Accept-Language: en؛ نام‌های فارسی = ۰ و >۴۵۰ ردیف) بسنج.
**Pending:**
- چک مشتری روی staging (بورس: آلومینیوم، روی، سرب، مس، چدن، آهن، برنج؛ نمودار رایگان؛ انگلیسی/موبایل) و سپس «بفرست روی سایت اصلی» (بخش ۱۳).
- اگر مشتری خواست: تاریخچه‌ی **بازار** هم برای رایگان باز شود (تصمیم ماتریس پلن)؛ اصلاح هدر انگلیسی ~۱۰۰۰px؛ ترجمه‌ی رسمی نام شرکت‌ها؛ نمایش همه‌ی محصولات قدیمی بورس (یا حد ۳ ساله).
- بورس: سری‌های بدون نماد؛ «لوله مس»؛ چدن داکتیل/نایهارد (ساخته‌شده از ضریب).
- `docs/TODO.md`: به‌روز است (خط «Scrap price history … migrations 00069–00101» + Done)؛ بعد از هر کار به‌روز کن (skill `update-todo`).
- کارهای مشتری/مهدی (`docs/TODO.md` بخش Waiting): درگاه، SMS، نماد اعتماد، SEO (`indexable`)، حذف محتوای نمونه، GitHub Pro، ذخیره‌ی کلید Sealed Secrets، حذف سرورهای قدیمی، زیرساخت بکاپ (CNPG 1.31)، مانیتورینگ بخش ۲.
**Known Issues:** بخش ۱۱.

## 13. اولویت و وابستگی
1. `git fetch origin --tags`؛ ببین `ship/chart-ime-category` merge و روی staging دیپلوی شد؛ سپس (fa/en/موبایل) با مرورگر داخلی چک کن: `/chart?metal=aluminum&cat=ime`، بازه‌ی ۱ ماه برای «هیدروکسید آلومینیوم» (باید بازه را باز کند و یادداشت بدهد)، `/en/prices/iron?market=ime`، `/en/prices/brass?market=ime`.
2. به مشتری فارسی ساده بگو چه چیزی را چک کند و **منتظر** «بفرست روی سایت اصلی» بمان.
3. بعد از آن: `publish/production` (بخش ۹)، رصد با `git fetch` (tag جدید + `deploy/environments/production/values.yaml`)، سپس `curl` صفحه‌ها و `GET https://api.alanfelez.ir/v1/prices?metal=…&market=ime` (رایگان). حواست باشد انتشار شامل **00094–00101 (بورس)، تاریخچه‌ی باز، جعبه‌ها** است: بزرگ‌ترین انتشار؛ تعداد ردیف‌ها بزرگ است (حدود ۱۱۵۰۰ نقطه + ۳۳۵۰۰ نقطه).
4. بعدی‌ها طبق خواست مشتری (بخش «Pending»).
وابستگی: production همیشه از staging؛ migrationها ترتیبی؛ تغییر ماتریس پلن/پول/Keycloak/migration مخرب = از مالک بپرس.

## 14. START HERE (برای چت جدید)
**ابتدا بخوان:** `CLAUDE.md`، `services/api/CLAUDE.md`، `apps/web/CLAUDE.md`، `deploy/CLAUDE.md`، این سند، `docs/TODO.md`، `memory/*.md` (بخش ۹)، `.claude/skills/{ship-change,release-to-production,db-change,update-todo}/SKILL.md`، آخرین migrationها `00094`..`00101`، `history-import-scripts/README.md`.

**قبل از هر تغییر:** `git fetch origin --tags`؛ `git log --oneline origin/main -6`؛ شاخه‌ی تازه از `origin/main`؛ شماره‌ی بعدی migration (`git ls-tree --name-only origin/main services/api/migrations/ | tail -3`)؛ وضعیت staging/production: `git show origin/main:deploy/environments/{staging,production}/values.yaml | grep -m1 'api: {'`؛ `git ls-remote --heads origin 'ship/*'` برای شاخه‌های در راه؛ Docker Desktop بالا باشد.

**آزمون migration (دستی، چون Go نداری):** (۱) `docker run -d postgres:16-alpine`، (۲) هر فایل `00001..N` را با `sed '/^-- +goose Down/,$d' file | docker exec -i <c> psql -U postgres -d af -v ON_ERROR_STOP=1 -q -1` اجرا کن؛ **قبل از 00040** سطرهای `metals/product_categories/markets(ime,free,global)/sources('بورس کالای ایران','بازار','manual')` را بساز وگرنه migrationهای افزایشی هیچ‌کاری نمی‌کنند، (۳) دوبار اجرا و شمارش، (۴) `docker run --rm -v "$(pwd)/services/api:/src" -w /src sqlc/sqlc:1.31.1 generate` و `git status --short services/api/internal` خالی باشد. (۵) اجرای واقعی: `docker build -f services/api/Dockerfile -t af-api-debug .` سپس `docker run --network <net> -e DATABASE_URL=… -e SEED_PROFILES=reference af-api-debug bootstrap`.

**از این تصمیم‌ها عدول نکن:** بخش ۱۰ (فقط داده‌ی واقعی؛ نگاشت‌ها و «نخواسته‌ها»؛ ضایعات روی پنهان؛ سرب ۴ محصول؛ حفره‌ها با خط؛ فرمول‌های دم قیچی/آسیابی/سیاه؛ ضرایب چدن؛ مخفی‌سازی ۱ ساله‌ی بورس؛ «گواهی سپرده» حذف؛ رایگان: جهانی+بورس باز، بازار قفل؛ پیامک نباید برود؛ production فقط با دستور صریح؛ guardها را دور نزن؛ migration ادغام‌شده را ویرایش نکن).

**دقیقاً از کجا ادامه بده:** (۱) وضعیت `ship/chart-ime-category` و دیپلوی `51fb35a` را بسنج؛ (۲) روی staging چک کن؛ (۳) به مشتری اعلام کن و منتظر «بفرست روی سایت اصلی» بمان؛ (۴) بعد از انتشار به او بگو سایت اصلی را چک کند (او با حساب نقره‌ای/طلایی نمودارهای بازار را می‌بیند؛ تو فقط رایگان).

**دوباره انجام نده:** بررسی فایل‌های ضایعات ۱–۱۱ و فایل‌های بورس (۷ فایل غیرفولاد + ۱۱ فایل فولاد) و نگاشت‌های تأییدشده؛ ساخت داده‌ی ساختگی/برآوردی خارج از فرمول‌های مشتری؛ پرسیدن اجازه‌ی کانال‌ها؛ بازسازی `chart-gaps`؛ پرسیدن «ریسک تخمین»؛ اجرای دوباره‌ی migrationهای ادغام‌شده؛ ساخت دوباره‌ی محصولات بورس.
