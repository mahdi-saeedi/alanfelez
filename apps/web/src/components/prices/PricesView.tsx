import { getTranslations } from "next-intl/server";
import { formatDate, formatNumber, formatTime, formatToman, type Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { api } from "@/lib/api";
import { filterPrices, getEntitlements, getMovers, getPriceSummary, getPrices, type PriceList } from "@/lib/prices";
import { getDollarRate, getMetals } from "@/lib/content";
import { PriceTable } from "@/components/prices/PriceTable";
import { MonthlyAverages } from "@/components/prices/MonthlyAverages";
import { Movers } from "@/components/prices/Movers";
import { TodayCard } from "@/components/prices/TodayCard";
import { LiveDot } from "@/components/prices/LiveDot";
import { LockIcon } from "@/components/Locked";
import { MetalIcon } from "@/components/prices/MetalIcon";
import { formMatcher, formsOf, formKey, PRICE_FORMS, type PriceForm, type ProductForm } from "@/lib/price-landing";
import { METAL_GUIDES, RELATED_GUIDES } from "@/lib/related-guides";

/**
 * Metal prices (SCOPE §5 #2, design 07-metal-prices): /prices (every metal) and /prices/<metal> (one metal, its own
 * address and title for search engines, client 2026-10-27; same look). Filters are links, so it works without JS:
 * metal (path), category and market, one under the other and numbered so the path from metal to price is clear
 * (client, 2026-11-01). Each row shows its own unit, so there is no Toman/Rial or kg/ton switch any more.
 */
export type PricesQuery = { category?: string; market?: string };

const INGOT_FORMS = PRICE_FORMS.filter((f) => f.slug === "ingot" || (f.metal === "iron" && f.slug === "billet"));

// The 🔒 rows shown at most; the line under the table counts all of them.
const LOCKED_ROWS = 10;

export async function PricesView({ locale, metal, query, title, subtitle, form }: { locale: Locale; metal?: string; query: PricesQuery; title: string; subtitle: string; form?: PriceForm | ProductForm }) {
  const { category, market } = query;
  const t = await getTranslations("prices");
  const tl = await getTranslations("lock");
  const tf = await getTranslations({ locale, namespace: "seo.forms" });

  const lang = { params: { header: { "Accept-Language": locale } }, next: { revalidate: 300 } } as const;
  // The plain /prices (no filter chosen) is a summary: one card per metal with its categories, so the page stays light
  // (owner, 2026-12-19: ~870 rows took 2-3 s). Every metal's prices are on its own page; a chosen filter lists rows as before.
  // It reads only the counts (owner, 2026-12-30: the full list is 1 MB).
  const summary = !metal && !category && !market && !form;
  const noRows: PriceList = { items: [], lockedSeries: [], lockedCount: 0 };
  const [all, counts, movers, markets, cats, metalList, dollarRate] = await Promise.all([
    summary ? noRows : getPrices(locale),
    summary ? getPriceSummary() : null,
    // One metal chosen: the movers are that metal's, whatever the category or market (client, 2026-12-02).
    getMovers(locale, metal),
    api.GET("/v1/markets", lang),
    api.GET("/v1/categories", lang),
    getMetals(locale),
    getDollarRate(),
  ]);
  if (!all || (summary && !counts)) {
    return <p className="mx-auto max-w-7xl px-4 py-16 text-down">{(await getTranslations())("error.apiDown")}</p>;
  }

  // The filtered list is cut from the full one (a second request for the same data cost a second parse of 1 MB).
  const byMetal = filterPrices(all, { metal, category, market });
  // A product type (/prices/aluminum/ingot): only the series of that type, by their product code.
  const isForm = form ? formMatcher(form) : undefined;
  const lockedOfForm = (byMetal.lockedSeries ?? []).filter((s) => !isForm || isForm(s));
  const filtered = isForm
    ? { ...byMetal, items: byMetal.items.filter((r) => isForm(r.series)), lockedSeries: lockedOfForm, lockedCount: lockedOfForm.length, lockedFeature: lockedOfForm.length ? byMetal.lockedFeature : undefined }
    : byMetal;
  // Tabs from what the caller can see (names come localized from the API).
  // All seven metals in the client's order (2026-11-02), also those with no price yet (their table is empty until then).
  const metals: Tab[] = metalList.length ? metalList.map((m) => ({ slug: m.slug, name: m.name })) : unique(all.items.map((r) => r.series.metal));
  const allCategories: Tab[] = cats.data?.items ?? unique(all.items.map((r) => r.series.category));
  // On a metal's page, only the categories that metal has products in (zinc scrap is hidden, so zinc has no «ضایعات» tab).
  // Locked series count too (a free visitor still sees them as 🔒 rows). The chosen category stays so its link never vanishes.
  const metalCategories = new Set(
    [...all.items.map((r) => r.series), ...(all.lockedSeries ?? [])].filter((s) => s.metal.slug === metal).map((s) => s.category.slug),
  );
  const categories: Tab[] =
    metal && metalCategories.size ? allCategories.filter((c) => (c.slug !== undefined && metalCategories.has(c.slug)) || c.slug === category) : allCategories;
  const rows = filtered.items;
  const alloyNoMinerals = (metal === "brass" || metal === "cast-iron") && category === "raw";
  const latest = rows.map((r) => r.observedAt).filter(Boolean).sort().at(-1);
  const marketTabs: Tab[] = (markets.data?.items ?? []).map((m) => ({ slug: m.slug, name: m.name }));
  // ?? []: during a rollout the website can be newer than the API.
  const lockedSeries = filtered.lockedSeries ?? [];
  const averages = Object.fromEntries((filtered.lockedAverages ?? []).map((a) => [a.series, a.amount]));
  // The download buttons sit in the boxes of a metal's page; only there is the member's plan asked (owner, 2026-12-19: Silver and Gold).
  const exportAllowed = metal || market === "global" ? !!(await getEntitlements())?.features["prices.export"] : false;
  const plan = filtered.lockedFeature ? tl(`plan.${filtered.lockedFeature.requiredPlan}`) : "";
  // A metal is part of the path (/prices/copper); the rest stay query parameters.
  const href = (q: { metal?: string } & PricesQuery) => {
    const m = "metal" in q ? q.metal : metal;
    return { pathname: m ? `/prices/${m}` : "/prices", query: clean({ category, market, ...q, metal: undefined }) };
  };
  // Guides under the table: a product page lists its own; a metal's page lists all of that metal's (internal links, owner 2026-12-31).
  const guides = form
    ? (RELATED_GUIDES[formKey(form)] ?? [])
    : metal && !category && !market
      ? [...new Set([...formsOf(metal).flatMap((f) => RELATED_GUIDES[formKey(f)] ?? []), ...(METAL_GUIDES[metal] ?? [])])]
      : [];
  // The world prices sit in no product group, so they have their own download (owner, 2026-12-31).
  const hasWorld = !summary && rows.some((r) => r.series.market.slug === "global");
  const te = await getTranslations("export");
  const worldFile = (format: string) => `/api/prices-export?market=global${metal ? `&metal=${metal}` : ""}&format=${format}&locale=${locale}`;
  const summaryCards = metals.flatMap((tab) => {
    const c = counts?.metals.find((m) => m.slug === tab.slug);
    if (!c) return [];
    const perCategory = allCategories.flatMap((cat) => {
      const n = c.categories.find((x) => x.slug === cat.slug)?.count;
      return n && cat.slug ? [{ slug: cat.slug, name: cat.name, n }] : [];
    });
    return [{ slug: c.slug, name: tab.name, count: c.count, perCategory, newest: c.newest }];
  });
  const steps = [
    { key: "metal", items: [{ slug: undefined, name: t("all") }, ...metals], active: metal, link: (slug?: string) => href({ metal: slug }) },
    { key: "category", items: [{ slug: undefined, name: t("all") }, ...categories], active: category, link: (slug?: string) => href({ category: slug }) },
    { key: "market", items: [{ slug: undefined, name: t("allMarkets") }, ...marketTabs], active: market, link: (slug?: string) => href({ market: slug }) },
  ] as const;

  return (
    <div className="mx-auto max-w-7xl px-4 py-6 sm:py-10">
      <header className="mb-4 sm:mb-6">
        <div className="flex items-center gap-3">
          <h1 className="text-2xl font-extrabold sm:text-3xl">{title}</h1>
          <LiveDot withLabel />
        </div>
        <p className="mt-2 text-sm text-text-2 sm:text-base">{subtitle}</p>
      </header>

      <div className="grid gap-6 lg:grid-cols-[1fr_280px]">
        <div className="min-w-0 space-y-4">
          {/* Three numbered steps, one under the other: metal → category → market (client, 2026-11-01). On phones each
              list scrolls sideways on its own line, so the prices still start near the top. */}
          <ol className="space-y-2" aria-label={t("filters")}>
            {steps.map((st, i) => (
              <li key={st.key} className="flex items-center gap-2 sm:gap-3">
                <span aria-hidden className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-graphite text-xs font-extrabold text-white">{formatNumber(i + 1, locale)}</span>
                <span className="w-10 shrink-0 text-sm font-bold text-text-2 sm:w-14">{t(`step.${st.key}`)}</span>
                <div className="min-w-0 flex-1">
                  <Tabs label={t(`step.${st.key}`)} items={[...st.items]} active={st.active} link={st.link} />
                </div>
              </li>
            ))}
          </ol>

          {/* «قیمت شمش»: the intermediate products page links to each metal's ingot page (SEO, owner 2026-12-27). */}
          {!metal && category === "intermediate" && !market && (
            <nav aria-label={t("forms")} className="flex flex-wrap items-center gap-2 text-sm">
              {INGOT_FORMS.map((f) => (
                <Link key={formKey(f)} href={`/prices/${f.metal}/${f.slug}`} className="rounded-full border border-border bg-surface px-3 py-1 hover:border-gold">{tf(`${formKey(f)}.h1`)}</Link>
              ))}
            </nav>
          )}

          {metal && (formsOf(metal).length > 0 || form) && (
            <nav aria-label={t("forms")} className="flex flex-wrap items-center gap-2 text-sm">
              <span className="font-bold text-text-2">{t("forms")}</span>
              {form && <Link href={`/prices/${metal}`} className="rounded-full border border-border bg-surface px-3 py-1 hover:border-gold">{t("allOfMetal")}</Link>}
              {formsOf(metal).map((f) => (
                <Link
                  key={f.slug}
                  href={`/prices/${metal}/${f.slug}`}
                  aria-current={form?.slug === f.slug ? "page" : undefined}
                  className={`rounded-full border px-3 py-1 ${form?.slug === f.slug ? "border-gold bg-gold/10 font-bold" : "border-border bg-surface hover:border-gold"}`}
                >
                  {tf(`${formKey(f)}.h1`)}
                </Link>
              ))}
            </nav>
          )}

          {summary ? (
            <div>
              <p className="mb-3 text-sm text-text-2">{t("summaryHint")}</p>
              <ul className="grid gap-3 sm:grid-cols-2">
                {summaryCards.map((m) => (
                  <li key={m.slug} className="rounded-card border border-border bg-surface p-4 shadow-soft">
                    <Link href={`/prices/${m.slug}`} className="flex items-center gap-3 hover:text-gold-dark">
                      <MetalIcon slug={m.slug} className="h-10 w-10" />
                      <span className="flex-1">
                        <span className="block text-lg font-extrabold">{t("summaryOpen", { metal: m.name })}</span>
                        <span className="block text-xs text-text-3">
                          {t("summaryProducts", { count: m.count })}
                          {m.newest ? ` · ${t("lastUpdate", { time: formatDate(m.newest, locale, true) })}` : ""}
                        </span>
                      </span>
                    </Link>
                    {m.perCategory.length > 0 && (
                      <ul className="mt-3 flex flex-wrap gap-2 text-xs">
                        {m.perCategory.map((c) => (
                          <li key={c.slug}>
                            <Link href={`/prices/${m.slug}?category=${c.slug}`} className="rounded-full border border-border bg-surface-2 px-3 py-1 hover:border-gold">
                              {c.name} <span className="text-text-3">({formatNumber(c.n, locale)})</span>
                            </Link>
                          </li>
                        ))}
                      </ul>
                    )}
                  </li>
                ))}
              </ul>
            </div>
          ) : (
          <div className="overflow-hidden rounded-card border border-border bg-surface shadow-soft">
            {rows.length || lockedSeries.length ? (
              <PriceTable rows={rows} locked={metal ? lockedSeries : lockedSeries.slice(0, LOCKED_ROWS)} averages={averages} plan={plan} grouped={!!metal} exportAllowed={exportAllowed} exportPlan={tl("plan.silver")} />
            ) : (
              /* Brass is an alloy: nothing of it is offered on the IME (client, 2026-12-01), so choosing that market says so.
                 Brass and cast iron are alloys with no mineral raw materials (client, 2026-12-04): their «مواد اولیه» says so. */
              <EmptyNote>
                {metal === "brass" && market === "ime"
                  ? t("brassNoIme")
                  : alloyNoMinerals
                    ? t("alloyNoMinerals", { metal: metals.find((m) => m.slug === metal)?.name ?? "" })
                    : t("empty")}
              </EmptyNote>
            )}
            {filtered.lockedCount > 0 && filtered.lockedFeature && (
              <Link href="/plans" className="flex items-center gap-3 border-t border-border bg-gold/5 px-4 py-3 text-sm hover:bg-gold/10">
                <LockIcon className="h-5 w-5 shrink-0" />
                <span className="flex-1">
                  {t("lockedRows", { count: filtered.lockedCount, plan: tl(`plan.${filtered.lockedFeature.requiredPlan}`) })}
                </span>
                <span className="font-bold text-gold-dark">{tl("upgrade", { plan: tl(`plan.${filtered.lockedFeature.requiredPlan}`) })}</span>
              </Link>
            )}
            <div className="flex flex-wrap justify-between gap-2 border-t border-border px-4 py-3 text-xs text-text-3">
              <span>{t("showing", { shown: formatNumber(rows.length, locale), total: formatNumber(rows.length + filtered.lockedCount, locale) })}</span>
              {latest && <span>{t("lastUpdate", { time: formatDate(latest, locale, true) })}</span>}
            </div>
          </div>
          )}
          <p className="text-xs text-text-3">{t("info")}</p>
          {metal && (
            <MonthlyAverages locale={locale} metal={metals.find((m) => m.slug === metal)?.name ?? ""} series={lockedSeries} averages={averages} />
          )}
          {hasWorld && (
            <div className="flex flex-wrap items-center gap-2 text-xs font-bold">
              <span className="text-text-2">{te("world")}</span>
              {exportAllowed ? (
                <>
                  <a href={worldFile("pdf")} download className="rounded-full border border-border-strong bg-surface px-3 py-1 hover:border-gold">{te("pdf")}</a>
                  <a href={worldFile("xlsx")} download className="rounded-full border border-border-strong bg-surface px-3 py-1 hover:border-gold">{te("xlsx")}</a>
                </>
              ) : (
                <Link href="/plans" className="inline-flex items-center gap-1.5 text-gold-dark"><LockIcon className="h-4 w-4" />{te("locked", { plan: tl("plan.silver") })}</Link>
              )}
            </div>
          )}
          {guides.length > 0 && (
            <nav aria-label={t("guides")} className="rounded-card border border-border bg-surface p-4 shadow-soft">
              <h2 className="mb-2 text-sm font-bold">{t("guides")}</h2>
              <ul className="space-y-1.5 text-sm">
                {guides.map((g) => (
                  <li key={g}><Link href={`/articles/${g}`} className="text-info hover:underline">{t(`guideTitles.${g}`)}</Link></li>
                ))}
              </ul>
            </nav>
          )}

          <div className="flex flex-wrap items-center justify-between gap-4 rounded-card border border-border bg-surface p-5 shadow-soft">
            <div>
              <h2 className="font-bold">{t("historyTitle")}</h2>
              <p className="mt-1 text-sm text-text-2">{t("historySub")}</p>
            </div>
            <Link href="/chart" className="rounded-lg bg-graphite px-5 py-2.5 text-sm font-bold text-white hover:bg-graphite-2">
              {t("historyCta")}
            </Link>
          </div>
        </div>

        <aside className="min-w-0 space-y-4">
          {/* Today's date (both calendars) and time from the server's clock, Tehran time (owner, 2026-12-06). */}
          <TodayCard
            serverNow={new Date().toISOString()}
            locale={locale}
            title={t("today.title")}
            zoneNote={t("today.zone")}
            dollar={dollarRate ? { label: t("today.dollar"), price: formatToman(String(dollarRate.rial), locale), updated: `${t("today.updated")} ${formatDate(dollarRate.updatedAt, locale)}، ${formatTime(dollarRate.updatedAt, locale)}`, source: t("today.source") } : undefined}
          />
          {movers && <Movers movers={movers} locale={locale} />}
          <section className="rounded-card border border-border bg-surface p-4 shadow-soft">
            <h2 className="mb-2 text-sm font-bold">{t("sources")}</h2>
            <ul className="space-y-1.5 text-sm text-text-2">
              {/* The three sources (client, 2026-10-28): «بورس کالای ایران», «بازار», «قیمت جهانی». */}
              {markets.data?.items
                .map((m) => (
                  <li key={m.slug} className="flex items-center gap-2">
                    <span className="h-1.5 w-1.5 rounded-full bg-up" aria-hidden />
                    {m.name}
                  </li>
                ))}
            </ul>
            <Link href="/methodology" className="mt-3 block text-sm font-bold text-info hover:underline">{t("methodologyLink")}</Link>
          </section>
        </aside>
      </div>
    </div>
  );
}

type Tab = { slug?: string; name: string };

/** The note that takes the table's place when there is nothing to list: a soft gold box with an info mark. */
function EmptyNote({ children }: { children: React.ReactNode }) {
  return (
    <div className="p-4 sm:p-8">
      <div className="mx-auto flex max-w-xl items-center gap-4 rounded-card border border-gold/40 bg-gold/5 p-4 sm:p-5">
        <span aria-hidden className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-gold/15 text-gold-dark">
          <svg viewBox="0 0 24 24" className="h-6 w-6" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <circle cx="12" cy="12" r="9" />
            <path d="M12 11v5" />
            <path d="M12 8h.01" />
          </svg>
        </span>
        <p className="text-sm font-medium leading-7 text-text sm:text-base">{children}</p>
      </div>
    </div>
  );
}

function Tabs({ items, active, link, label, small = false }: { items: Tab[]; active?: string; link: (slug?: string) => { pathname: string; query: Record<string, string> }; label?: string; small?: boolean }) {
  return (
    // As wide as its options, not the whole row (client, 2026-11-02); on phones it still scrolls sideways when longer.
    <nav aria-label={label} className={`flex w-fit max-w-full gap-1 rounded-control border border-border bg-surface ${small ? "shrink-0 p-1" : "overflow-x-auto whitespace-nowrap p-0.5 [scrollbar-width:none] sm:flex-wrap sm:overflow-visible sm:p-1"}`}>
      {items.map((it) => {
        const on = it.slug === active;
        return (
          <Link
            key={it.slug ?? "all"}
            href={link(it.slug)}
            aria-current={on ? "page" : undefined}
            className={`shrink-0 rounded-lg ${small ? "px-2.5 py-1 text-xs" : "px-3 py-1 text-sm sm:py-1.5"} ${on ? "bg-graphite font-bold text-white" : "text-text-2 hover:bg-surface-2"}`}
          >
            {it.name}
          </Link>
        );
      })}
    </nav>
  );
}

function unique(list: { slug: string; name: string }[]): Tab[] {
  const seen = new Map<string, Tab>();
  for (const x of list) if (!seen.has(x.slug)) seen.set(x.slug, { slug: x.slug, name: x.name });
  return [...seen.values()];
}

function clean(q: Record<string, string | undefined>): Record<string, string> {
  return Object.fromEntries(Object.entries(q).filter((e): e is [string, string] => !!e[1]));
}
