import { CrumbsLd } from "@/components/CrumbsLd";
import type { Metadata } from "next";
import { seo } from "@/lib/seo";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { formatNumber, type Locale } from "@alanfelez/ui/format";
import { jalaliToGregorian } from "@alanfelez/ui/jalali";
import type { Schemas } from "@alanfelez/api-client";
import { Link } from "@/i18n/navigation";
import { getAuctions } from "@/lib/gold";
import { getMetals } from "@/lib/content";
import { LockIcon } from "@/components/Locked";
import { AuctionCard } from "@/components/auctions/AuctionCard";

export const dynamic = "force-dynamic";

const CATEGORIES = ["intermediate", "scrap", "raw"] as const satisfies readonly Schemas["AuctionCategory"][];
const STATUSES = ["open", "paused", "closed"] as const satisfies readonly Schemas["AuctionStatus"][];
const PAGE = 24;

/** The page numbers to show: 1, the last, and two on each side of the current page; null is a gap («…»). */
function pageNumbers(current: number, last: number): (number | null)[] {
  const keep = new Set([1, last, ...[-2, -1, 0, 1, 2].map((d) => current + d)].filter((n) => n >= 1 && n <= last));
  const out: (number | null)[] = [];
  let prev = 0;
  for (const n of [...keep].sort((x, y) => x - y)) {
    if (n - prev > 1) out.push(null);
    out.push(n);
    prev = n;
  }
  return out;
}

/**
 * The day a visitor typed («۱۴۰۵/۰۹/۱۶» or «2026-12-07», any digits, «/», «-» or «.» between the parts) as an ISO day for the API.
 * A year under 1700 is Jalali, otherwise Gregorian. Undefined when it isn't a real date.
 */
function typedDay(text: string | undefined): string | undefined {
  if (!text) return undefined;
  const ascii = text.replace(/[۰-۹]/g, (c) => String(c.charCodeAt(0) - 0x06f0)).replace(/[٠-٩]/g, (c) => String(c.charCodeAt(0) - 0x0660));
  const m = /^\s*(\d{4})\s*[/.-]\s*(\d{1,2})\s*[/.-]\s*(\d{1,2})\s*$/.exec(ascii);
  if (!m) return undefined;
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const g = y < 1700 ? jalaliToGregorian(y, mo, d) : { year: y, month: mo, day: d };
  const iso = `${String(g.year).padStart(4, "0")}-${String(g.month).padStart(2, "0")}-${String(g.day).padStart(2, "0")}`;
  const back = new Date(`${iso}T00:00:00Z`);
  return Number.isNaN(back.getTime()) || back.toISOString().slice(0, 10) !== iso ? undefined : iso;
}

type Query = { metal?: string; category?: string; status?: string; q?: string; d?: string; page?: string };
type Params = { params: Promise<{ locale: Locale }>; searchParams: Promise<Query> };

export async function generateMetadata({ params }: Params): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.auctions" });
  return seo(locale, "/auctions", { title: t("title"), description: t("description") });
}

/**
 * Metal auctions («مزایدات», client 2026-10-26): ingots and intermediate products, scrap, raw materials. Everyone sees
 * each auction's title, metal, category, quantity and status; the deadline, place, organiser, details and PDF are
 * Gold. The API leaves the locked fields out, so there's nothing hidden in the page to reveal.
 */
export default async function AuctionsPage({ params, searchParams }: Params) {
  const { locale } = await params;
  const sp = await searchParams;
  setRequestLocale(locale);
  const t = await getTranslations("auctions");
  const tl = await getTranslations("lock");
  const category = CATEGORIES.find((c) => c === sp.category);
  const status = STATUSES.find((s) => s === sp.status);
  const q = sp.q?.trim().slice(0, 100) || undefined;
  const typed = sp.d?.trim().slice(0, 20) || undefined;
  const date = typedDay(typed);
  const page = Math.max(1, Math.min(1000, Number.parseInt(sp.page ?? "1", 10) || 1));
  const [list, all, metals] = await Promise.all([
    getAuctions(locale, { metal: sp.metal, category, status, q, date, limit: PAGE, offset: (page - 1) * PAGE }),
    // Every auction (titles only): how many there are of each status. All seven metals are offered (client, 2026-11-02).
    getAuctions(locale, { limit: 100 }),
    getMetals(locale),
  ]);
  if (!list) return <p className="mx-auto max-w-7xl px-4 py-16 text-down">{(await getTranslations())("error.apiDown")}</p>;
  const plan = list.requiredPlan ?? "gold";
  const count = (s: string) => (all?.items ?? []).filter((a) => a.status === s).length;
  const current = { metal: sp.metal, category, status, q, d: typed };
  const href = (patch: Partial<typeof current> & { page?: number }) => ({
    pathname: "/auctions" as const,
    query: Object.fromEntries(
      Object.entries({ ...current, ...patch, page: patch.page && patch.page > 1 ? String(patch.page) : undefined }).filter((e): e is [string, string] => !!e[1]),
    ),
  });
  const chip = (on: boolean) =>
    `rounded-full border px-4 py-1.5 text-sm ${on ? "border-graphite bg-graphite font-bold text-white" : "border-border bg-surface text-text-2 hover:border-gold"}`;
  const filters = [
    { label: t("filter.metal"), items: [{ v: undefined, name: t("all") }, ...metals.map((m) => ({ v: m.slug, name: m.name }))], key: "metal" as const },
    { label: t("filter.category"), items: [{ v: undefined, name: t("all") }, ...CATEGORIES.map((c) => ({ v: c, name: t(`category.${c}`) }))], key: "category" as const },
    { label: t("filter.status"), items: [{ v: undefined, name: t("all") }, ...STATUSES.map((s) => ({ v: s, name: `${t(`status.${s}`)} (${formatNumber(count(s), locale)})` }))], key: "status" as const },
  ];

  return (
    <div className="mx-auto max-w-7xl px-4 py-6 sm:py-10">
      <CrumbsLd locale={locale} path="/auctions" name={t("title")} />
      <header className="mb-6">
        <h1 className="text-2xl font-extrabold sm:text-3xl">{t("title")}</h1>
        <p className="mt-2 max-w-3xl text-text-2">{t("subtitle")}</p>
      </header>

      {/* Search by words of the title (Gold also looks into the place and details); the filters below stay. */}
      <form action="" method="get" role="search" className="mb-4 flex max-w-3xl flex-wrap items-center gap-2">
        {Object.entries({ metal: sp.metal, category, status }).map(([k, v]) => (v ? <input key={k} type="hidden" name={k} value={v} /> : null))}
        <input type="search" name="q" defaultValue={q} maxLength={100} placeholder={t("search.placeholder")} aria-label={t("search.label")} className="min-w-0 flex-1 basis-56 rounded-lg border border-border bg-surface px-4 py-2 text-sm" />
        {/* The day the notice was published on the site, typed by the visitor (Jalali in Persian, any digits). */}
        <input type="text" name="d" defaultValue={typed} inputMode="numeric" maxLength={20} dir="ltr" placeholder={t("search.datePlaceholder")} aria-label={t("search.dateLabel")} aria-invalid={typed && !date ? true : undefined} className="w-44 rounded-lg border border-border bg-surface px-4 py-2 text-center text-sm" />
        <button type="submit" className="shrink-0 rounded-lg bg-graphite px-4 py-2 text-sm font-bold text-white">{t("search.button")}</button>
        {(q || typed) && <Link href={href({ q: undefined, d: undefined, page: 1 })} className="shrink-0 text-sm text-text-2 underline">{t("search.clear")}</Link>}
        {typed && !date && <p className="basis-full text-sm text-down">{t("search.dateInvalid")}</p>}
      </form>

      <div className="mb-6 space-y-3">
        {filters.map((f) => (
          // One sideways-scrolling line per filter on phones (they took six lines), wrapped from sm up.
          <nav key={f.key} aria-label={f.label} className="-mx-4 flex items-center gap-2 overflow-x-auto whitespace-nowrap px-4 [scrollbar-width:none] sm:mx-0 sm:flex-wrap sm:px-0">
            <span className="me-1 shrink-0 text-sm font-bold text-text-2">{f.label}:</span>
            {f.items.map((it) => (
              <Link key={it.v ?? "all"} href={href({ [f.key]: it.v, page: 1 })} aria-current={current[f.key] === it.v ? "page" : undefined} className={`shrink-0 ${chip(current[f.key] === it.v)}`}>
                {it.name}
              </Link>
            ))}
          </nav>
        ))}
      </div>

      {/* One short line instead of a big box: the cards already say what's locked (client, 2026-10-31). */}
      {list.locked && (
        <Link href="/plans" className="mb-6 flex items-center gap-3 rounded-card border border-gold/50 bg-gold/10 p-3 text-sm hover:border-gold">
          <LockIcon className="h-5 w-5 shrink-0 text-gold-dark" />
          <span className="flex-1">{t("lockedBanner", { plan: tl(`plan.${plan}`) })}</span>
          <span className="shrink-0 rounded-lg bg-gold px-3 py-2 text-xs font-bold text-graphite">{t("lockedCta", { plan: tl(`plan.${plan}`) })}</span>
        </Link>
      )}

      {list.items.length === 0 ? (
        <p className="rounded-card border border-border bg-surface p-8 text-center text-text-2">{t("empty")}</p>
      ) : (
        <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {list.items.map((a) => (
            <li key={a.id}><AuctionCard a={a} locale={locale} locked={list.locked} /></li>
          ))}
        </ul>
      )}

      {list.total > PAGE && (
        // Numbered pages (owner): the first, the last and two on each side of the current one, «…» for the gaps.
        <nav aria-label={t("pages")} className="mt-6 flex flex-wrap items-center justify-center gap-2 text-sm">
          {page > 1 && <Link href={href({ page: page - 1 })} rel="prev" className={chip(false)}>{t("prev")}</Link>}
          {pageNumbers(page, Math.ceil(list.total / PAGE)).map((n, i) =>
            n === null ? (
              <span key={`gap${i}`} aria-hidden className="px-1 text-text-3">…</span>
            ) : (
              <Link key={n} href={href({ page: n })} aria-current={n === page ? "page" : undefined} className={`min-w-10 text-center ${chip(n === page)}`}>
                {formatNumber(n, locale)}
              </Link>
            ),
          )}
          {page * PAGE < list.total && <Link href={href({ page: page + 1 })} rel="next" className={chip(false)}>{t("next")}</Link>}
        </nav>
      )}
      <p className="mt-6 text-xs text-text-3">{t("info")}</p>
    </div>
  );
}
