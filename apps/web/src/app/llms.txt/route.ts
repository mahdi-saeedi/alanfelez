import { SITE_URL } from "@/lib/site";

// Evaluated per request (SITE_URL is runtime config).
export const dynamic = "force-dynamic";

/**
 * /llms.txt: a short plain-text guide to the site for AI assistants and search tools (owner 2026-12-06). It is only a helper:
 * it promises no ranking or citation. Describes what the site really is (price information and analysis, not a shop) and
 * where the main public pages are. No prices here: they change all day and live on the pages, with source and time.
 */
export function GET() {
  const body = `# الان‌فلز (Alan Felez)

> الان‌فلز یک پلتفرم اطلاع‌رسانی قیمت و تحلیل بازار فلزات ایران و جهان است: قیمت روز، نمودار و تاریخچه قیمت، تحلیل‌ها و مقاله‌های آموزشی و مزایده‌های بورس کالا. سایت فروشنده فلز نیست؛ قیمت‌ها اطلاعات و برآورد بازار هستند و کنار هر قیمت منبع و زمان آخرین به‌روزرسانی آمده است.
> Alan Felez is a price information and market analysis platform for the metals market of Iran and the world: daily prices, charts and price history, analysis, educational articles and Iran Mercantile Exchange auctions. It is not a metals seller; prices are market information and estimates, shown with their source and the time of the last update.

Metals covered / فلزهای تحت پوشش: aluminum, copper, iron, lead, zinc, cast iron, brass.

## Prices / قیمت‌ها
- [قیمت فلزات امروز](${SITE_URL}/prices): all metals, domestic and world prices
- [قیمت آلومینیوم](${SITE_URL}/prices/aluminum)
- [قیمت مس](${SITE_URL}/prices/copper)
- [قیمت آهن](${SITE_URL}/prices/iron)
- [قیمت سرب](${SITE_URL}/prices/lead)
- [قیمت روی](${SITE_URL}/prices/zinc)
- [قیمت چدن](${SITE_URL}/prices/cast-iron)
- [قیمت برنج](${SITE_URL}/prices/brass)
- [نمودار قیمت](${SITE_URL}/chart): price charts and history

## Articles and analysis / مقاله‌ها و تحلیل‌ها
- [مقالات آموزشی](${SITE_URL}/articles): guides on metals, scrap types, the Iran Mercantile Exchange, the LME
- [اخبار و تحلیل](${SITE_URL}/analysis): market news and analysis
- [مزایده‌ها](${SITE_URL}/auctions): Iran Mercantile Exchange auctions

## About / درباره
- [پرسش‌های متداول](${SITE_URL}/faq)
- [درباره الان‌فلز](${SITE_URL}/about)
- [تماس با ما](${SITE_URL}/contact)
- [پلن‌ها](${SITE_URL}/plans)

An English version of the site is under ${SITE_URL}/en.
`;
  return new Response(body, { headers: { "content-type": "text/plain; charset=utf-8", "cache-control": "public, max-age=3600" } });
}
