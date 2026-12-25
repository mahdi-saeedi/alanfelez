import { getTranslations } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { JsonLd } from "@/components/JsonLd";
import { articleHref } from "@/lib/article-href";
import { getArticles } from "@/lib/content";

type Faq = { q: string; a: string };

/**
 * Text under a metal's price page (SEO/AEO, owner 2026-12-06): what the metal is, what moves its price, the usual questions
 * with a direct answer first, and links to its articles. Written for the seven metals (`metalInfo.metals.<slug>`); a metal
 * added later in the admin simply gets no block. No prices in the text: those are in the table above, with source and time.
 * The FAQPage data repeats exactly the questions shown.
 */
export async function MetalInfo({ locale, slug, name }: { locale: Locale; slug: string; name: string }) {
  const t = await getTranslations({ locale, namespace: "metalInfo" });
  if (!t.has(`metals.${slug}.intro`)) return null;
  const factors = t.raw(`metals.${slug}.factors`) as string[];
  const faq: Faq[] = [
    { q: t("todayQ", { metal: name }), a: t("todayA", { metal: name }) },
    ...(t.raw(`metals.${slug}.faq`) as Faq[]),
    { q: t("worldQ", { metal: name }), a: t("worldA", { metal: name }) },
    { q: t("vatQ", { metal: name }), a: t("vatA") },
  ];
  const related = (await getArticles(locale, { metal: slug, limit: 6 }))?.items ?? [];
  return (
    <section className="mx-auto max-w-6xl px-4 pb-12">
      <JsonLd
        data={{
          "@context": "https://schema.org",
          "@type": "FAQPage",
          mainEntity: faq.map((f) => ({ "@type": "Question", name: f.q, acceptedAnswer: { "@type": "Answer", text: f.a } })),
        }}
      />
      <div className="rounded-card border border-border bg-surface p-5 shadow-soft sm:p-8">
        <h2 className="text-xl font-extrabold">{t("title", { metal: name })}</h2>
        <p className="mt-3 leading-8 text-text-2">{t(`metals.${slug}.intro`)}</p>

        <h2 className="mt-8 text-lg font-extrabold">{t("factorsTitle", { metal: name })}</h2>
        <ul className="mt-3 list-disc space-y-1.5 ps-6 leading-8 text-text-2">
          {factors.map((f) => <li key={f}>{f}</li>)}
        </ul>

        <h2 className="mt-8 text-lg font-extrabold">{t("faqTitle", { metal: name })}</h2>
        <dl className="mt-3 space-y-5">
          {faq.map((f) => (
            <div key={f.q}>
              <dt className="font-bold">{f.q}</dt>
              <dd className="mt-1 leading-8 text-text-2">{f.a}</dd>
            </div>
          ))}
        </dl>

        {related.length > 0 && (
          <>
            <h2 className="mt-8 text-lg font-extrabold">{t("relatedTitle")}</h2>
            <ul className="mt-3 space-y-2">
              {related.map((a) => (
                <li key={a.slug}>
                  <Link href={articleHref(a)} className="font-bold text-gold-dark hover:text-gold">{a.title}</Link>
                </li>
              ))}
            </ul>
          </>
        )}
        <p className="mt-8 text-xs text-text-3">{t("note")}</p>
      </div>
    </section>
  );
}
