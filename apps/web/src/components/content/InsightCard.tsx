import { getTranslations } from "next-intl/server";
import type { Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { articleHref } from "@/lib/article-href";
import { LockIcon } from "@/components/Locked";
import { KeywordChips, Meta } from "./parts";
import type { ArticleSummary } from "@/lib/content";

/** Gold analysis / forecast teaser. Locked: title + summary only, with the upgrade CTA (no body exists here). */
export async function InsightCard({ a, locale }: { a: ArticleSummary; locale: Locale }) {
  const t = await getTranslations("analysis");
  return (
    // The whole card opens the analysis (owner, 2026-12-08): the button's link is stretched over the card (`after:absolute after:inset-0`).
    <article className={`relative flex flex-col gap-2 rounded-card border bg-surface p-4 shadow-soft transition-shadow hover:shadow-card ${a.locked ? "border-gold/60" : "border-border"}`}>
      <div className="flex items-center justify-between gap-2">
        <span className="rounded-full bg-gold/15 px-2.5 py-0.5 text-xs font-bold text-gold-dark">{t(`type.${a.type}`)}</span>
        {a.locked && <LockIcon className="h-5 w-5" />}
      </div>
      <h3 className="font-bold leading-7">
        {/* Locked: the title leads to the public teaser page, so readers and search engines can reach it (owner, 2026-12-26). */}
        {a.locked ? <Link href={articleHref(a)} className="relative z-10 hover:text-gold-dark">{a.title}</Link> : a.title}
      </h3>
      {/* Written by the Alan Felez team (client, 2026-10-30); members' own analyses will carry their name instead. */}
      <p className="text-xs font-bold text-gold-dark">{t("byTeam")}</p>
      {/* Locked: the title only (client, 2026-10-30), so the teaser doesn't give the analysis away. */}
      {a.locked ? <div className="flex-1"><KeywordChips a={a} /></div> : <p className="line-clamp-2 flex-1 text-sm text-text-2">{a.summary}</p>}
      <div className="flex flex-wrap items-center justify-between gap-2">
        <Meta a={a.locked ? { ...a, outlook: undefined } : a} locale={locale} />
        {a.locked ? (
          <Link href="/plans" className="rounded-lg bg-gold px-3 py-2 text-xs font-bold text-graphite after:absolute after:inset-0 after:content-[''] hover:bg-gold-light">{t("readToUnlock")}</Link>
        ) : (
          <Link href={articleHref(a)} className="rounded-lg bg-graphite px-3 py-2 text-xs font-bold text-white after:absolute after:inset-0 after:content-[''] hover:bg-graphite-2">{t("read")}</Link>
        )}
      </div>
    </article>
  );
}
