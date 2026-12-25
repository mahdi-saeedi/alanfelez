import { CrumbsLd } from "@/components/CrumbsLd";
import type { Metadata } from "next";
import { permanentRedirect } from "next/navigation";
import { seo } from "@/lib/seo";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { PricesView, type PricesQuery } from "@/components/prices/PricesView";
import { filterPrices, getPrices } from "@/lib/prices";
import { landingOf, landingPath, landingText } from "@/lib/price-landing";

export const dynamic = "force-dynamic";

type Params = { params: Promise<{ locale: Locale }>; searchParams: Promise<{ metal?: string } & PricesQuery> };

/** A single filter alone (?market=ime, ?category=scrap) is a landing page of its own: own title, heading and canonical. */
async function landingFor(locale: Locale, query: Record<string, unknown>) {
  const l = landingOf(query);
  if (!l) return null;
  const all = await getPrices(locale);
  if (!all) return null;
  const f = filterPrices(all, { [l.kind]: l.value });
  if (f.items.length + (f.lockedSeries ?? []).length === 0) return null;
  return { l, text: await landingText(await getTranslations({ locale, namespace: "seo" }), l) };
}

export async function generateMetadata({ params, searchParams }: Params): Promise<Metadata> {
  const { locale } = await params;
  const land = await landingFor(locale, await searchParams);
  if (land) return seo(locale, landingPath(undefined, land.l), { title: land.text.title, description: land.text.description });
  const t = await getTranslations({ locale, namespace: "seo.prices" });
  return seo(locale, "/prices", { title: t("title"), description: t("description") });
}

/** Every metal's prices. The old ?metal= links move to the metal's own page (/prices/copper). */
export default async function PricesPage({ params, searchParams }: Params) {
  const { locale } = await params;
  const { metal, ...query } = await searchParams;
  if (metal && /^[a-z0-9-]{1,40}$/.test(metal)) {
    const rest = new URLSearchParams(Object.entries(query).filter((e): e is [string, string] => typeof e[1] === "string")).toString();
    const q = rest ? `?${rest}` : "";
    permanentRedirect(`${locale === "en" ? "/en" : ""}/prices/${metal}${q}`);
  }
  setRequestLocale(locale);
  const t = await getTranslations("prices");
  const land = await landingFor(locale, query);
  return (
    <>
      <CrumbsLd locale={locale} path="/prices" name={(await getTranslations("nav"))("prices")} />
      <PricesView locale={locale} query={query} title={land?.text.h1 ?? t("title")} subtitle={t("subtitle")} />
    </>
  );
}
