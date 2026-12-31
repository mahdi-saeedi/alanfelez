import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { JsonLd } from "@/components/JsonLd";
import { PricesView } from "@/components/prices/PricesView";
import { Link } from "@/i18n/navigation";
import { getMetals } from "@/lib/content";
import { scrapPageKey, scrapPageOf } from "@/lib/price-landing";
import { seo } from "@/lib/seo";
import { SITE_URL } from "@/lib/site";

export const dynamic = "force-dynamic";

type Params = { params: Promise<{ locale: Locale; metal: string; form: string; type: string }> };

/**
 * One kind of scrap at its own address (`/prices/copper/scrap/red-cable` = «قیمت ضایعات مس کابلی قرمز», SEO, owner
 * 2026-12-30): the metal's table cut to that product (same plan rules as every price table), then how to recognise,
 * prepare and sell it. Only the kinds listed in `SCRAP_PAGES` exist; add one only with text of its own.
 */
export async function generateMetadata({ params }: Params): Promise<Metadata> {
  const { locale, metal, form, type } = await params;
  const p = form === "scrap" ? scrapPageOf(metal, type) : undefined;
  if (!p) return {};
  const t = await getTranslations({ locale, namespace: "scrapPages" });
  return seo(locale, `/prices/${p.metal}/scrap/${p.type}`, { title: t(`${scrapPageKey(p)}.title`), description: t(`${scrapPageKey(p)}.description`) });
}

export default async function ScrapTypePage({ params }: Params) {
  const { locale, metal, form, type } = await params;
  const p = form === "scrap" ? scrapPageOf(metal, type) : undefined;
  if (!p) notFound();
  setRequestLocale(locale);
  const m = (await getMetals(locale)).find((x) => x.slug === p.metal);
  if (!m) notFound();
  const t = await getTranslations({ locale, namespace: "scrapPages" });
  const tg = await getTranslations({ locale, namespace: "scrapGuide" });
  const tf = await getTranslations({ locale, namespace: "seo.forms" });
  const tn = await getTranslations("nav");
  const key = scrapPageKey(p);
  const { sections, faq } = t.raw(key) as { sections: Record<string, { h: string; text: string }>; faq: Record<string, { q: string; a: string }> };
  const base = `${SITE_URL}${locale === "en" ? "/en" : ""}`;
  const crumbs = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      [tn("home"), "/"],
      [tn("prices"), "/prices"],
      [m.name, `/prices/${m.slug}`],
      [tf(`${m.slug}-scrap.h1`), `/prices/${m.slug}/scrap`],
      [t(`${key}.h1`), `/prices/${m.slug}/scrap/${p.type}`],
    ].map(([name, path], i) => ({ "@type": "ListItem", position: i + 1, name, item: `${base}${path}` })),
  };
  const faqLd = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: Object.values(faq).map((x) => ({ "@type": "Question", name: x.q, acceptedAnswer: { "@type": "Answer", text: x.a } })),
  };
  return (
    <>
      <JsonLd data={crumbs} />
      <JsonLd data={faqLd} />
      <PricesView locale={locale} metal={m.slug} form={{ metal: p.metal, slug: "scrap", product: p.product }} query={{}} title={t(`${key}.h1`)} subtitle={t(`${key}.intro`)} />
      <section className="mx-auto max-w-7xl px-4 pb-12">
        <div className="rounded-card border border-border bg-surface p-5 shadow-soft sm:p-8">
          {Object.values(sections).map((x) => (
            <div key={x.h} className="mb-6">
              <h2 className="text-lg font-bold">{x.h}</h2>
              <p className="mt-2 leading-8 text-text-2">{x.text}</p>
            </div>
          ))}
          <h2 className="text-lg font-bold">{tg("faqHeading")}</h2>
          <div className="mt-3 space-y-4">
            {Object.values(faq).map((x) => (
              <div key={x.q}>
                <h3 className="font-bold">{x.q}</h3>
                <p className="mt-1 leading-8 text-text-2">{x.a}</p>
              </div>
            ))}
          </div>
          <p className="mt-6 text-sm">
            <Link href={`/prices/${m.slug}/scrap`} className="font-bold text-gold-dark hover:text-gold">{tf(`${m.slug}-scrap.h1`)}</Link>
          </p>
        </div>
      </section>
    </>
  );
}
