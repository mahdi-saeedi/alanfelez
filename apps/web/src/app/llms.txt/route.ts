import { api } from "@/lib/api";
import { articleHref } from "@/lib/article-href";
import { SITE_URL } from "@/lib/site";

// Evaluated per request (SITE_URL is runtime config).
export const dynamic = "force-dynamic";

/**
 * /llms.txt: a short plain-text guide to the site for AI assistants and search tools (owner 2026-12-06). It is only a helper:
 * it promises no ranking or citation. Describes what the site really is (price information and analysis, not a shop) and
 * where the main public pages are, and every published educational article (read from the API, so a new article appears by itself).
 * No prices here: they change all day and live on the pages, with source and time.
 */
export async function GET() {
  const articles: { type: string; slug: string; title: string; summary?: string }[] = [];
  for (let page = 1; page <= 10; page++) { // up to 500 articles
    const res = await api.GET("/v1/articles", { params: { query: { type: ["article"], limit: 50, page } }, next: { revalidate: 3600 } }).then((x) => x.data, () => undefined);
    articles.push(...(res?.items ?? []));
    if (!res || page * res.limit >= res.total) break;
  }
  const oneLine = (t: string) => t.replace(/\s+/g, " ").trim();
  const articleLines = articles.map((a) => `- [${oneLine(a.title)}](${SITE_URL}${articleHref(a)})${a.summary ? `: ${oneLine(a.summary).slice(0, 180)}` : ""}`).join("\n");
  const body = `# الان‌فلز (Alan Felez)

> الان‌فلز یک پلتفرم اطلاع‌رسانی قیمت و تحلیل بازار فلزات ایران و جهان است: قیمت روز، نمودار و تاریخچه قیمت، تحلیل‌ها و مقاله‌های آموزشی و مزایده‌های بورس کالا. سایت فروشنده فلز نیست؛ قیمت‌ها اطلاعات و برآورد بازار هستند و کنار هر قیمت منبع و زمان آخرین به‌روزرسانی آمده است.
> Alan Felez is a price information and market analysis platform for the metals market of Iran and the world: daily prices, charts and price history, analysis, educational articles and Iran Mercantile Exchange auctions. It is not a metals seller; prices are market information and estimates, shown with their source and the time of the last update.

Metals covered / فلزهای تحت پوشش: aluminum, copper, iron, lead, zinc, cast iron, brass.

## Prices / قیمت‌ها
Domestic (Toman) prices are listed without VAT; each price table has a switch that adds 10% VAT. / قیمت‌های داخلی بدون ارزش افزوده‌اند و بالای هر جدول کلید افزودن ۱۰٪ هست.

- [قیمت فلزات امروز](${SITE_URL}/prices): all metals, domestic and world prices
- [قیمت آلومینیوم](${SITE_URL}/prices/aluminum)
- [قیمت مس](${SITE_URL}/prices/copper)
- [قیمت آهن](${SITE_URL}/prices/iron)
- [قیمت سرب](${SITE_URL}/prices/lead)
- [قیمت روی](${SITE_URL}/prices/zinc)
- [قیمت چدن](${SITE_URL}/prices/cast-iron)
- [قیمت برنج](${SITE_URL}/prices/brass)
- [قیمت بورس کالا](${SITE_URL}/prices?market=ime): metal prices on the Iran Mercantile Exchange, by product and producer
- [قیمت جهانی فلزات](${SITE_URL}/prices?market=global): world prices
- [قیمت ضایعات فلزی](${SITE_URL}/prices?category=scrap): scrap rates
- [قیمت ضایعات آلومینیوم](${SITE_URL}/prices/aluminum/scrap), [قیمت ضایعات مس](${SITE_URL}/prices/copper/scrap), [قیمت ضایعات آهن](${SITE_URL}/prices/iron/scrap), [قیمت ضایعات برنج](${SITE_URL}/prices/brass/scrap), [قیمت ضایعات سرب](${SITE_URL}/prices/lead/scrap), [قیمت ضایعات چدن](${SITE_URL}/prices/cast-iron/scrap): each scrap type explained
- [قیمت شمش آلومینیوم](${SITE_URL}/prices/aluminum/ingot), [قیمت بیلت آلومینیوم](${SITE_URL}/prices/aluminum/billet), [قیمت مفتول آلومینیوم](${SITE_URL}/prices/aluminum/wire-rod)
- [قیمت مس کاتد](${SITE_URL}/prices/copper/cathode), [قیمت مفتول مس](${SITE_URL}/prices/copper/wire-rod), [قیمت شمش روی](${SITE_URL}/prices/zinc/ingot)
- [قیمت ضایعات مس کابلی قرمز](${SITE_URL}/prices/copper/scrap/red-cable), [قیمت ضایعات مس آرمیچری](${SITE_URL}/prices/copper/scrap/armature), [قیمت ضایعات آلومینیوم نرم](${SITE_URL}/prices/aluminum/scrap/soft), [قیمت ضایعات آلومینیوم خشک](${SITE_URL}/prices/aluminum/scrap/hard)
- [نمودار قیمت](${SITE_URL}/chart): price charts and history

## Articles and analysis / مقاله‌ها و تحلیل‌ها
- [مقالات آموزشی](${SITE_URL}/articles): guides on metals, scrap types, the Iran Mercantile Exchange, the LME
- [اخبار و تحلیل](${SITE_URL}/analysis): market news and analysis
- [مزایده‌ها](${SITE_URL}/auctions): Iran Mercantile Exchange auctions
- [خوراک RSS](${SITE_URL}/feed.xml): newest articles and analyses
${articleLines ? `\n## Educational articles / مقالات آموزشی\n${articleLines}\n` : ""}

## About / درباره
- [پرسش‌های متداول](${SITE_URL}/faq)
- [درباره الان‌فلز](${SITE_URL}/about)
- [روش و منبع قیمت‌ها](${SITE_URL}/methodology): where each price comes from (Iran Mercantile Exchange, LME, market contacts) and how often it is updated
- [تماس با ما](${SITE_URL}/contact)
- [پلن‌ها](${SITE_URL}/plans)

An English version of the site is under ${SITE_URL}/en.
`;
  return new Response(body, { headers: { "content-type": "text/plain; charset=utf-8", "cache-control": "public, max-age=3600" } });
}
