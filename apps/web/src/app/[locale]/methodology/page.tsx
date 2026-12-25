import { CrumbsLd } from "@/components/CrumbsLd";
import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { seo } from "@/lib/seo";

export const dynamic = "force-dynamic";

type Params = { params: Promise<{ locale: Locale }> };

export async function generateMetadata({ params }: Params): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "methodology" });
  return seo(locale, "/methodology", { title: t("title"), description: t("description") });
}

/**
 * «روش و منبع قیمت‌ها» (owner, 2026-12-19): where each kind of price comes from and how often it is updated, in words only
 * (no prices here). The facts are the owner's own answers; text lives in messages (`methodology`), so a change is an edit there.
 */
export default async function MethodologyPage({ params }: Params) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("methodology");
  const sections = t.raw("sections") as { h: string; p: string }[];
  return (
    <div className="mx-auto max-w-3xl px-4 py-10">
      <CrumbsLd locale={locale} path="/methodology" name={t("title")} />
      <header className="mb-8">
        <h1 className="text-2xl font-extrabold leading-10 sm:text-3xl">{t("title")}</h1>
        <p className="mt-3 leading-8 text-text-2">{t("intro")}</p>
      </header>
      <div className="rounded-card border border-border bg-surface p-5 shadow-soft sm:p-8">
        {sections.map((s, i) => (
          <section key={s.h} className={i ? "mt-8" : ""}>
            <h2 className="text-lg font-extrabold">{s.h}</h2>
            <p className="mt-2 leading-8 text-text-2">{s.p}</p>
          </section>
        ))}
        <p className="mt-8 text-sm">
          <Link href="/contact" className="font-bold text-gold-dark hover:text-gold">{t("contact")}</Link>
        </p>
      </div>
    </div>
  );
}
