import type { MetadataRoute } from "next";
import { articleHref } from "@/lib/article-href";
import { api } from "@/lib/api";
import { SITE_URL, englishEnabled } from "@/lib/site";
import { calculatorEnabled } from "@/lib/features";
import { filterPrices } from "@/lib/prices";
import { LANDING_CATEGORIES, LANDING_MARKETS, minLandingRows, PRICE_FORMS, landingPath, SCRAP_PAGES } from "@/lib/price-landing";

// Rendered on request, never at build time (it needs the API); the API calls below are cached for 10 minutes.
export const dynamic = "force-dynamic";

const PAGES_ALL = ["/", "/prices", "/chart", "/analysis", "/articles", "/auctions", "/calculator", "/plans", "/faq", "/methodology", "/about", "/contact", "/terms", "/privacy"];

/**
 * sitemap.xml (NFR SEO-2): every public page, each metal's price page and published article, with the English alternate when the English
 * site is on. Locked analyses are listed too: their pages are public teasers (the body is never in the HTML).
 */
export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const english = await englishEnabled();
  // If the API is unreachable, still answer with the fixed pages rather than failing.
  const site = await api.GET("/v1/site", { next: { revalidate: 600 } }).then((r) => r.data, () => undefined);
  const articles: { type: string; slug: string; publishedAt: string; updatedAt?: string }[] = [];
  for (let page = 1; page <= 40; page++) { // up to 2,000 articles
    const res = await api.GET("/v1/articles", { params: { query: { limit: 50, page } }, next: { revalidate: 600 } }).then((r) => r.data, () => undefined);
    articles.push(...(res?.items ?? []));
    if (!res || page * res.limit >= res.total) break;
  }
  const metals = await api.GET("/v1/metals", { next: { revalidate: 600 } }).then((r) => r.data?.items ?? [], () => []);
  // Search landing pages on the price tables: one filter alone («قیمت بورس کالا», «قیمت ضایعات»), alone on a metal's page
  // only with enough rows, and the product types (شمش، بیلت…). Same rules as the pages' own metadata.
  const prices = await api.GET("/v1/prices", { next: { revalidate: 600 } }).then((r) => r.data, () => undefined);
  const landings: string[] = [];
  if (prices) {
    const filters = [...LANDING_MARKETS.map((v) => ({ kind: "market" as const, value: v })), ...LANDING_CATEGORIES.map((v) => ({ kind: "category" as const, value: v }))];
    const rowsOf = (f: { metal?: string; category?: string; market?: string }) => {
      const r = filterPrices(prices, f);
      return r.items.length + (r.lockedSeries ?? []).length;
    };
    for (const l of filters) {
      if (rowsOf({ [l.kind]: l.value }) > 0) landings.push(landingPath(undefined, l));
      for (const m of metals) if (filterPrices(prices, { metal: m.slug, [l.kind]: l.value }).items.length >= minLandingRows(l)) landings.push(landingPath(m.slug, l));
    }
  }
  const forms = PRICE_FORMS.filter((f) => metals.some((m) => m.slug === f.metal)).map((f) => `/prices/${f.metal}/${f.slug}`);
  const PAGES = PAGES_ALL.filter((p) => p !== "/calculator" || calculatorEnabled());
  const paths = [...PAGES, ...metals.map((m) => `/prices/${m.slug}`), ...forms, ...SCRAP_PAGES.map((p) => `/prices/${p.metal}/scrap/${p.type}`), ...landings, ...(site?.licensesPage ? ["/licenses"] : [])];
  const entry = (path: string, lastModified?: string): MetadataRoute.Sitemap[number] => {
    const clean = path === "/" ? "" : path;
    return {
      url: `${SITE_URL}${clean || "/"}`,
      ...(lastModified ? { lastModified } : {}),
      ...(english ? { alternates: { languages: { fa: `${SITE_URL}${clean || "/"}`, en: `${SITE_URL}/en${clean}` } } } : {}),
    };
  };
  return [...paths.map((p) => entry(p)), ...articles.map((a) => entry(articleHref(a), a.updatedAt ?? a.publishedAt))];
}
