import { JsonLd } from "@/components/JsonLd";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { seo } from "@/lib/seo";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { getMetals } from "@/lib/content";
import { SITE_URL } from "@/lib/site";
import { formKey, formOf } from "@/lib/price-landing";
import { PricesView } from "@/components/prices/PricesView";
import { ScrapGuide } from "@/components/prices/ScrapGuide";
import { Link } from "@/i18n/navigation";

export const dynamic = "force-dynamic";

type Params = { params: Promise<{ locale: Locale; metal: string; form: string }> };

/**
 * One product type of one metal at its own address (`/prices/aluminum/ingot` = «قیمت شمش آلومینیوم», `/prices/aluminum/billet`):
 * the metal's price table cut to that type, with its own title, heading and a short explanation. Only the types listed
 * in `PRICE_FORMS` exist (anything else is a 404), so no endless URL family. The prices come from the same table as the
 * metal page, with source and time.
 */
export async function generateMetadata({ params }: Params): Promise<Metadata> {
  const { locale, metal, form } = await params;
  const f = formOf(metal, form);
  if (!f) return {};
  const t = await getTranslations({ locale, namespace: "seo.forms" });
  return seo(locale, `/prices/${f.metal}/${f.slug}`, { title: t(`${formKey(f)}.title`), description: t(`${formKey(f)}.description`) });
}

export default async function PriceFormPage({ params }: Params) {
  const { locale, metal, form } = await params;
  const f = formOf(metal, form);
  if (!f) notFound();
  setRequestLocale(locale);
  const m = (await getMetals(locale)).find((x) => x.slug === f.metal);
  if (!m) notFound();
  const t = await getTranslations({ locale, namespace: "seo.forms" });
  const tn = await getTranslations("nav");
  const tp = await getTranslations("prices");
  const base = `${SITE_URL}${locale === "en" ? "/en" : ""}`;
  const key = formKey(f);
  const crumbs = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: [
      { "@type": "ListItem", position: 1, name: tn("home"), item: `${base}/` },
      { "@type": "ListItem", position: 2, name: tn("prices"), item: `${base}/prices` },
      { "@type": "ListItem", position: 3, name: m.name, item: `${base}/prices/${m.slug}` },
      { "@type": "ListItem", position: 4, name: t(`${key}.h1`), item: `${base}/prices/${m.slug}/${f.slug}` },
    ],
  };
  return (
    <>
      <JsonLd data={crumbs} />
      <PricesView locale={locale} metal={m.slug} form={f} query={{}} title={t(`${key}.h1`)} subtitle={t(`${key}.subtitle`)} />
      <section className="mx-auto max-w-7xl px-4 pb-12">
        <div className="rounded-card border border-border bg-surface p-5 shadow-soft sm:p-8">
          <p className="leading-8 text-text-2">{t(`${key}.intro`)}</p>
          <p className="mt-4 text-sm">
            <Link href={`/prices/${m.slug}`} className="font-bold text-gold-dark hover:text-gold">{tp("metalTitle", { metal: m.name })}</Link>
          </p>
          <p className="mt-6 text-xs text-text-3">{tp("info")}</p>
        </div>
        {f.slug === "scrap" && <ScrapGuide locale={locale} formKey={key} />}
      </section>
    </>
  );
}
