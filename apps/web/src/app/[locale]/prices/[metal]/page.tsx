import { JsonLd } from "@/components/JsonLd";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { seo } from "@/lib/seo";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { getMetals } from "@/lib/content";
import { SITE_URL } from "@/lib/site";
import { PricesView, type PricesQuery } from "@/components/prices/PricesView";
import { filterPrices, getPrices } from "@/lib/prices";
import { landingOf, landingPath, landingText, MIN_METAL_LANDING_ROWS } from "@/lib/price-landing";
import { MetalInfo } from "@/components/prices/MetalInfo";

export const dynamic = "force-dynamic";

type Params = { params: Promise<{ locale: Locale; metal: string }>; searchParams: Promise<PricesQuery> };

async function metalOf(locale: Locale, slug: string) {
  return (await getMetals(locale)).find((m) => m.slug === slug);
}

/** A single filter alone on a metal's page (?market=ime, ?category=scrap) with enough rows is a landing page of its own. */
async function landingFor(locale: Locale, metal: string, name: string, query: Record<string, unknown>) {
  const l = landingOf(query);
  if (!l) return null;
  const all = await getPrices(locale);
  if (!all) return null;
  const f = filterPrices(all, { metal, [l.kind]: l.value });
  if (f.items.length < MIN_METAL_LANDING_ROWS) return null;
  return { l, text: await landingText(await getTranslations({ locale, namespace: "seo" }), l, name) };
}

export async function generateMetadata({ params, searchParams }: Params): Promise<Metadata> {
  const { locale, metal } = await params;
  const m = await metalOf(locale, metal);
  if (!m) return {};
  const land = await landingFor(locale, m.slug, m.name, await searchParams);
  if (land) return seo(locale, landingPath(m.slug, land.l), { title: land.text.title, description: land.text.description });
  const t = await getTranslations({ locale, namespace: "seo" });
  // The seven metals have their own wording (their best-known products); a metal added later in the admin gets the general one.
  const own = t.has(`metals.${m.slug}.title`);
  return seo(locale, `/prices/${m.slug}`, {
    title: own ? t(`metals.${m.slug}.title`) : t("metal.title", { metal: m.name }),
    description: own ? t(`metals.${m.slug}.description`) : t("metal.description", { metal: m.name }),
  });
}

/**
 * One metal's prices at its own address («قیمت مس امروز», client 2026-10-27), for search engines: the /prices page
 * filtered to that metal, same look; only the heading and the page title name the metal.
 */
export default async function MetalPricesPage({ params, searchParams }: Params) {
  const { locale, metal } = await params;
  const query = await searchParams;
  setRequestLocale(locale);
  const m = await metalOf(locale, metal);
  if (!m) notFound();
  const land = await landingFor(locale, m.slug, m.name, query);
  const t = await getTranslations("prices");
  const tn = await getTranslations("nav");
  const base = `${SITE_URL}${locale === "en" ? "/en" : ""}`;
  // Breadcrumbs for search results (not shown on the page).
  const crumbs = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: tn("home"), item: `${base}/` },
      { "@type": "ListItem", position: 2, name: tn("prices"), item: `${base}/prices` },
      { "@type": "ListItem", position: 3, name: m.name, item: `${base}/prices/${m.slug}` },
    ],
  };
  return (
    <>
      <JsonLd data={crumbs} />
      <PricesView locale={locale} metal={m.slug} query={query} title={land?.text.h1 ?? t("metalTitle", { metal: m.name })} subtitle={t("metalSubtitle", { metal: m.name })} />
      <MetalInfo locale={locale} slug={m.slug} name={m.name} />
    </>
  );
}
