import { getTranslations } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { JsonLd } from "@/components/JsonLd";
import { Link } from "@/i18n/navigation";
import { SCRAP_PAGES } from "@/lib/price-landing";

/**
 * What each kind of scrap on a metal's scrap price page is, and the common questions about it (SEO/AEO, owner 2026-12-30).
 * Text only, never a price: the numbers stay in the table above, behind its plan rules. The content lives in the
 * `scrapGuide` messages (left out of the browser bundle in the layout); a new type or question there shows up here.
 */
export async function ScrapGuide({ locale, formKey }: { locale: Locale; formKey: string }) {
  const t = await getTranslations({ locale, namespace: "scrapGuide" });
  if (!t.has(formKey)) return null;
  const { types, faq } = t.raw(formKey) as { types: Record<string, { name: string; text: string }>; faq: Record<string, { q: string; a: string }> };
  const questions = Object.values(faq);
  const faqLd = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: questions.map((x) => ({ "@type": "Question", name: x.q, acceptedAnswer: { "@type": "Answer", text: x.a } })),
  };
  return (
    <div className="mt-5 rounded-card border border-border bg-surface p-5 shadow-soft sm:p-8">
      <JsonLd data={faqLd} />
      <h2 className="text-xl font-bold">{t("typesHeading", { metal: t(`metals.${formKey}`) })}</h2>
      <ul className="mt-3 flex flex-wrap gap-2">
        {Object.entries(types).map(([slug, x]) => (
          <li key={slug}>
            <a href={`#${slug}`} className="inline-block rounded-full border border-border px-3 py-1 text-sm text-text-2 hover:border-gold hover:text-gold-dark">{x.name}</a>
          </li>
        ))}
      </ul>
      <div className="mt-6 grid gap-x-8 gap-y-5 md:grid-cols-2">
        {Object.entries(types).map(([slug, x]) => (
          <div key={slug} id={slug} className="scroll-mt-44 lg:scroll-mt-32">
            <h3 className="font-bold">{x.name}</h3>
            <p className="mt-1 leading-8 text-text-2">{x.text}</p>
            {SCRAP_PAGES.filter((p) => p.product === slug).map((p) => (
              <Link key={p.type} href={`/prices/${p.metal}/scrap/${p.type}`} className="text-sm font-bold text-gold-dark underline underline-offset-4 hover:text-gold">{t("more")}: {x.name}</Link>
            ))}
          </div>
        ))}
      </div>
      <h2 className="mt-8 text-xl font-bold">{t("faqHeading")}</h2>
      <div className="mt-3 space-y-4">
        {questions.map((x) => (
          <div key={x.q}>
            <h3 className="font-bold">{x.q}</h3>
            <p className="mt-1 leading-8 text-text-2">{x.a}</p>
          </div>
        ))}
      </div>
    </div>
  );
}
