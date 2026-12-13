import { getTranslations } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { getArticles } from "@/lib/content";
import { InsightCard } from "./InsightCard";

/**
 * Home: «تازه‌ترین تحلیل‌ها» (client, 2026-10-27), the three newest analyses and forecasts as on /analysis: title and
 * summary for everyone, the body stays Gold. Nothing when none is published. White like the auctions above it, with a
 * line between the two.
 */
export async function LatestInsights({ locale }: { locale: Locale }) {
  const list = await getArticles(locale, { type: ["analysis", "forecast"], limit: 3 });
  if (!list?.items.length) return null;
  const t = await getTranslations("analysis");
  return (
    <section className="border-t border-border bg-surface py-12">
      <div className="mx-auto max-w-6xl px-4">
        <div className="flex flex-wrap items-end justify-between gap-3">
          <h2 className="text-2xl font-extrabold sm:text-3xl">{t("latestTitle")}</h2>
          <Link href="/analysis" className="text-sm font-bold text-gold-dark hover:text-gold">{t("latestAll")}</Link>
        </div>
        {/* Sideways on phones (owner, 2026-12-13). */}
        <ul className="mt-6 -mx-4 flex snap-x snap-mandatory gap-3 overflow-x-auto px-4 pb-3 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden sm:mx-0 sm:grid sm:grid-cols-2 sm:gap-4 sm:overflow-visible sm:px-0 sm:pb-0 lg:grid-cols-3">
          {list.items.map((a) => (
            <li key={a.slug} className="flex w-[85%] shrink-0 snap-center sm:w-auto"><div className="flex w-full flex-col [&>article]:flex-1"><InsightCard a={a} locale={locale} /></div></li>
          ))}
        </ul>
      </div>
    </section>
  );
}
