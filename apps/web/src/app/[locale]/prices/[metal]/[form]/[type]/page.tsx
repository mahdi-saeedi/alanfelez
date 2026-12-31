import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { JsonLd } from "@/components/JsonLd";
import { PricesView } from "@/components/prices/PricesView";
import { Link } from "@/i18n/navigation";
import { getMetals } from "@/lib/content";
import { scrapPageKey, scrapPageOf, SCRAP_PAGES } from "@/lib/price-landing";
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
  const { sections, faq, compare, checklist } = t.raw(key) as {
    sections: Record<string, { h: string; text: string }>;
    faq: Record<string, { q: string; a: string }>;
    compare: { title: string; a: string; b: string; rows: Record<string, { label: string; a: string; b: string }> };
    checklist: { title: string; items: Record<string, string> };
  };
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
          <h2 className="text-lg font-bold">{compare.title}</h2>
          <table className="mt-3 w-full table-fixed border-collapse text-sm">
            <thead>
              <tr className="border-b border-border">
                <th className="w-1/4 py-2 text-start" />
                <th scope="col" className="px-2 py-2 text-start">{compare.a}</th>
                <th scope="col" className="px-2 py-2 text-start">{compare.b}</th>
              </tr>
            </thead>
            <tbody>
              {Object.values(compare.rows).map((r) => (
                <tr key={r.label} className="border-b border-border align-top">
                  <th scope="row" className="py-2 text-start font-bold">{r.label}</th>
                  <td className="px-2 py-2 leading-7 text-text-2">{r.a}</td>
                  <td className="px-2 py-2 leading-7 text-text-2">{r.b}</td>
                </tr>
              ))}
            </tbody>
          </table>
          <h2 className="mt-6 text-lg font-bold">{checklist.title}</h2>
          <ul className="mb-6 mt-2 list-disc space-y-1 ps-5 leading-8 text-text-2">
            {Object.values(checklist.items).map((x) => <li key={x}>{x}</li>)}
          </ul>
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
            {SCRAP_PAGES.filter((x) => x.metal === p.metal && x.type !== p.type).map((x) => (
              <Link key={x.type} href={`/prices/${x.metal}/scrap/${x.type}`} className="ms-4 font-bold text-gold-dark hover:text-gold">{t(`${scrapPageKey(x)}.h1`)}</Link>
            ))}
          </p>
        </div>
      </section>
    </>
  );
}
