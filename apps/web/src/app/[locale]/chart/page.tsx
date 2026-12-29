import { CrumbsLd } from "@/components/CrumbsLd";
import type { Metadata } from "next";
import { seo } from "@/lib/seo";
import { getTranslations, setRequestLocale } from "next-intl/server";
import type { Schemas } from "@alanfelez/api-client";
import { displayAmount, formatBp, formatPriceValue, priceUnitLabel, type Locale, type PriceDisplay } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { getEntitlements, getHistory, getPrices, type PriceRow } from "@/lib/prices";
import { AreaChart } from "@/components/prices/AreaChart";
import { Sparkline } from "@/components/prices/Sparkline";
import { CompareChart, type CompareLine, type CompareUnit } from "@/components/prices/CompareChart";
import { COMPARE_COLORS } from "@/components/prices/compare-colors";
import { LivePrice, LiveUpdated } from "@/components/prices/LivePrice";
import { AutoSubmitSelect } from "@/components/AutoSubmitSelect";
import { SlotSelect } from "@/components/prices/SlotSelect";
import { CATS, KINDS, SOURCES, catOf, kindOf, sourceOf, type Cat } from "@/lib/chart-picker";
import { ProductPicker } from "@/components/prices/ProductPicker";
import { Locked, LockIcon } from "@/components/Locked";
import { InsightCard } from "@/components/content/InsightCard";
import { getArticles, getMetals } from "@/lib/content";
import { PhoneFold } from "@/components/PhoneFold";
import { LOOKS, NEUTRAL } from "@/components/prices/metal-colors";

export const dynamic = "force-dynamic";

type Range = Schemas["ChartRange"];
// No one-day chart (owner, 2026-12-13: prices come a few times a day at most, so it says nothing); an old ?range=1D link falls back to 1M.
const RANGES: Range[] = ["1W", "1M", "3M", "6M", "1Y", "3Y", "MAX"];
const RANGE_DAYS: Record<Range, number> = { "1D": 1, "1W": 7, "1M": 30, "3M": 90, "6M": 180, "1Y": 365, "3Y": 1095, MAX: 0 };
const UNITS = ["toman-kg", "toman-ton", "rial-kg", "rial-ton"] as const;
const BAR_UNITS = ["toman-bar", "rial-bar"] as const;
const METER_UNITS = ["toman-meter", "rial-meter"] as const; // per metre (cables): same idea // a series priced per bar (شاخه) has no kg / ton view
type UnitOpt = (typeof UNITS)[number] | (typeof BAR_UNITS)[number] | (typeof METER_UNITS)[number] | "usd-ton";

const SLOTS = ["c1", "c2", "c3", "c4"] as const; // the side panel compares up to 4 charts (client, 2026-10-25)
type Slot = (typeof SLOTS)[number];
type Params = { params: Promise<{ locale: Locale }>; searchParams: Promise<{ series?: string; metal?: string; cat?: string; src?: string; range?: string; unit?: string; view?: string } & Partial<Record<Slot, string>>> };

export async function generateMetadata({ params }: Params): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.chart" });
  return seo(locale, "/chart", { title: t("title"), description: t("description") });
}

/** Price chart (SCOPE §5 #3, §14; design 08-price-chart). History depth is limited by the tier in the API. */
export default async function ChartPage({ params, searchParams }: Params) {
  const { locale } = await params;
  const q = await searchParams;
  setRequestLocale(locale);
  const t = await getTranslations("chart");
  const tl = await getTranslations("lock");

  const [prices, ent, metalList] = await Promise.all([getPrices(locale), getEntitlements(), getMetals(locale)]);
  const rows = prices?.items ?? [];
  if (!prices) {
    return <p className="mx-auto max-w-7xl px-4 py-16 text-down">{(await getTranslations())("error.apiDown")}</p>;
  }
  if (rows.length === 0) {
    // Before the first prices are entered: a calm note, not an error (2026-11-15).
    return (
      <div className="mx-auto max-w-7xl px-4 py-16">
        <h1 className="text-3xl font-extrabold">{t("title")}</h1>
        <p className="mt-6 rounded-card border border-border bg-surface p-6 text-center text-text-2 shadow-soft">{t("empty")}</p>
      </div>
    );
  }
  // The picker also lists the products the caller's plan doesn't include (names only, from lockedSeries), marked
  // «ویژه‌ی نقره‌ای»: picking one shows that product locked instead of quietly swapping in another (client, 2026-10-28).
  const lockedSlugs = new Set((prices?.lockedSeries ?? []).map((s) => s.slug));
  const all: PriceRow[] = [...rows, ...(prices?.lockedSeries ?? []).map((series) => ({ series }) as PriceRow)];
  const lockedPlanName = prices?.lockedFeature ? tl(`plan.${prices.lockedFeature.requiredPlan}`) : "";
  // The picker narrows step by step (client, 2026-10-25): metal → category (global price, intermediate, scrap, raw)
  // → product. Each select submits the form; a choice that no longer fits the earlier ones falls back to the first.
  const metals = uniqueBy(all.map((r) => r.series.metal), (m) => m.slug);
  // Every metal is listed (client, 2026-11-02); one without any price yet can't be charted, so it's shown disabled.
  const pickerMetals = metalList.length ? metalList.map((m) => ({ ...m, empty: !metals.some((x) => x.slug === m.slug) })) : metals.map((m) => ({ ...m, empty: false }));
  // Free plans chart world prices only (client, 2026-10-28), so their default is a world price.
  const chartsAll = ent?.features["chart.full"] === true;
  const fallback = chartsAll ? rows.find((r) => r.series.slug === "copper-red-free") : rows.find((r) => r.series.market.scope === "global");
  const asked = all.find((r) => r.series.slug === q.series) ?? fallback ?? rows[0]!;
  const metal = metals.find((m) => m.slug === q.metal)?.slug ?? asked.series.metal.slug;
  const inMetal = all.filter((r) => r.series.metal.slug === metal);
  // Two filters after the metal (client, 2026-12-12): the kind (raw minerals / products / scrap) and the price source (world /
  // exchange / market). Only the ones that exist for the choice before are listed; a stale choice falls back to the asked product's.
  const kinds = KINDS.filter((c) => inMetal.some((r) => kindOf(r) === c));
  const askedHere = asked.series.metal.slug === metal;
  const cat = kinds.find((c) => c === q.cat) ?? (askedHere && kinds.includes(kindOf(asked)) ? kindOf(asked) : kinds[0]!);
  const inKind = inMetal.filter((r) => kindOf(r) === cat);
  const sources = SOURCES.filter((x) => inKind.some((r) => sourceOf(r) === x));
  const src = sources.find((x) => x === q.src) ?? (askedHere && kindOf(asked) === cat && sources.includes(sourceOf(asked)) ? sourceOf(asked) : sources[0]!);
  const products = inKind.filter((r) => sourceOf(r) === src);
  const row = products.find((r) => r.series.slug === q.series) ?? products.find((r) => !lockedSlugs.has(r.series.slug)) ?? products[0]!;
  // The related articles only need the metal: they load while the history does.
  const relatedPromise = getArticles(locale, { type: ["analysis", "forecast"], metal: row.series.metal.slug, limit: 3 });
  const askedRange: Range = RANGES.includes(q.range as Range) ? (q.range as Range) : "1M";
  let range: Range = askedRange;
  const usd = row.series.currency === "USD";
  // A series priced per ton (raw materials, client 2026-11-20) opens per ton; the select can still switch.
  const meter = row.series.unit === "meter";
  const bar = row.series.unit === "bar";
  const unit: UnitOpt = usd ? "usd-ton" : meter ? (q.unit === "rial-meter" ? "rial-meter" : "toman-meter") : bar ? (q.unit === "rial-bar" ? "rial-bar" : "toman-bar") : UNITS.includes(q.unit as (typeof UNITS)[number]) ? (q.unit as UnitOpt) : row.series.unit === "ton" ? "toman-ton" : "toman-kg";
  const display: PriceDisplay = { rial: unit.startsWith("rial"), perTon: unit.endsWith("ton") };
  const limit = ent?.limits["chart.history_days"] ?? 30;
  const rangeAllowed = (r: Range) => limit === 0 || (RANGE_DAYS[r] > 0 && RANGE_DAYS[r] <= limit);

  // Compare panel: up to 4 charts of any series the caller may see, one under another. It starts empty: no product is picked for
  // the visitor (client, 2026-12-08). "" in a slot = empty.
  // Compare slots accept every product, the locked ones too: they show as 🔒 (client, 2026-10-28: comparing global and
  // IME prices is free, the rest needs a plan).
  const bySlug = new Map(all.map((r) => [r.series.slug, r]));
  const picked = SLOTS.map((k) => (q[k] && bySlug.has(q[k]!) ? q[k]! : ""));
  // The compare charts and the main chart load at the same time (they used to wait for each other). Compare uses the asked
  // range; in the rare case the main chart widens (an exchange series with no trade in it) they are read again for that range.
  const loadCompare = (rg: Range) => {
    const compareRange: Range = rangeAllowed(rg) ? rg : "1M";
    return Promise.all(
      picked.map(async (slug) => {
        const r = slug ? bySlug.get(slug) : undefined;
        if (!r) return null;
        const h = await getHistory(locale, slug, compareRange);
        const pts = "data" in h && h.data ? h.data.points.map((p) => ({ t: p.t, v: Number(p.amount) })) : [];
        return {
          row: r, values: pts.map((p) => p.v), points: pts,
          locked: "locked" in h && h.locked ? h.locked.plan : null,
          lockedHistory: "locked" in h && h.locked ? h.locked.feature === "chart.full" : false,
        };
      }),
    );
  };
  const comparePromise = loadCompare(askedRange);
  let history = await getHistory(locale, row.series.slug, range);
  // An exchange price trades now and then: when the asked range holds no trade, the next wider range that does is shown (and
  // said so) instead of «no history» (client, 2026-12-02: the aluminium oxide chart was empty on 1M though it has years of trades).
  const thin = (h: typeof history) => "data" in h && !!h.data && h.data.points.length < 2;
  if (row.series.market.slug === "ime" && thin(history)) {
    for (const wider of RANGES.slice(RANGES.indexOf(range) + 1)) {
      if (!rangeAllowed(wider)) continue;
      const h = await getHistory(locale, row.series.slug, wider);
      if ("data" in h && h.data && h.data.points.length > 1) {
        range = wider;
        history = h;
        break;
      }
    }
  }
  const widened = range !== askedRange;
  const compare = range === askedRange ? await comparePromise : await loadCompare(range);
  const compareRange: Range = rangeAllowed(range) ? range : "1M";
  const points =
    "data" in history && history.data
      ? history.data.points.map((p) => ({ t: p.t, v: Number(displayAmount({ amount: p.amount, currency: row.series.currency, unit: row.series.unit }, display)) }))
      : [];
  const stats = points.length ? statsOf(points.map((p) => p.v)) : null;
  const fmt = (v: number) => (usd ? "$" : "") + new Intl.NumberFormat(locale === "fa" ? "fa-IR" : "en-US", { maximumFractionDigits: 0 }).format(v);

  const catLabel = (c: Cat) => t(`categories.${c}`);
  // «ویژه‌ی نقره‌ای» on products whose price is locked, and (free plans) on market products: the history of world and IME prices is open to all (client, 2026-12-01).
  const chartLocked = (r: PriceRow) => lockedSlugs.has(r.series.slug) || (!chartsAll && r.series.market.scope !== "global" && r.series.market.slug !== "ime");
  const optionName = (r: PriceRow) =>
    `${r.series.product.name} — ${r.series.market.name}${chartLocked(r) ? ` (${t("lockedOption", { plan: lockedPlanName || tl("plan.silver") })})` : ""}`;
  const slotQuery = Object.fromEntries(SLOTS.map((k, i) => [k, picked[i]!]));
  // «مقایسه‌ی کالاها» (client, 2026-10-28): the side panel's products on one chart, as % change over the range.
  const compareView = q.view === "compare";
  const chartHref = (qq: Record<string, string>) => ({ pathname: "/chart", query: { series: row.series.slug, range, unit, ...slotQuery, ...(compareView ? { view: "compare" } : {}), ...qq } });
  // Real prices on the compare chart (owner, 2026-12-13): each line in its own natural unit; when all lines share one unit
  // (all $/ton, all Toman/kg …) the chart can draw the price itself, otherwise only the % change.
  const compareShown = compare.flatMap((c, i) => (c && !c.locked && c.points.length > 1 ? [{ c, i }] : []));
  const unitOf = (r: PriceRow) => priceUnitLabel(r.series, locale);
  const compareLines: CompareLine[] = compareShown.map(({ c, i }) => ({
    key: SLOTS[i]!,
    name: c.row.series.product.name,
    color: COMPARE_COLORS[i]!,
    points: c.points.map((p) => ({ t: p.t, v: Number(displayAmount({ amount: String(p.v), currency: c.row.series.currency, unit: c.row.series.unit }, {})) })),
  }));
  const compareUnits = new Set(compareShown.map(({ c }) => unitOf(c.row)));
  const compareUnit: CompareUnit | null =
    compareUnits.size === 1 && compareShown.length > 0 ? { label: [...compareUnits][0]!, usd: compareShown[0]!.c.row.series.currency === "USD" } : null;
  const firstEmpty = SLOTS.find((_, i) => !picked[i]);
  const openHref = (r: PriceRow) => chartHref({ series: r.series.slug, metal: r.series.metal.slug, cat: kindOf(r), src: sourceOf(r) });
  const lockedPlan = "locked" in history && history.locked ? history.locked.plan : null;
  // chart.full: the price is visible but its history is paid; prices.full: the price itself is.
  const lockedText = (plan: string, historyOnly: boolean) => t(historyOnly ? "lockedHistory" : "lockedSeries", { plan: tl(`plan.${plan}`) });
  const historyOnly = "locked" in history && history.locked ? history.locked.feature === "chart.full" : false;
  const related = (await relatedPromise)?.items ?? [];

  // High and low over the range: beside the price from sm up, under the chart on phones (the chart comes first).
  const rangeStats = stats && (
    <>
      <Stat label={t("high")} value={fmt(stats.high)} />
      <Stat label={t("low")} value={fmt(stats.low)} />
    </>
  );

  const rangeNav = (
    <nav className="flex gap-1 overflow-x-auto whitespace-nowrap px-5 pt-4 [scrollbar-width:none] sm:flex-wrap" aria-label="range">
      {RANGES.map((r) =>
        rangeAllowed(r) ? (
          <Link
            key={r}
            href={chartHref({ range: r })}
            aria-current={r === range ? "page" : undefined}
            className={`flex min-h-10 shrink-0 items-center rounded-md px-3.5 py-1 text-xs font-bold sm:min-h-0 sm:px-3 ${r === range ? "text-white" : "text-text-2 hover:bg-surface-2"}`}
            style={r === range ? { background: (LOOKS[row.series.metal.slug] ?? NEUTRAL).chart } : undefined}
          >
            {t(`ranges.${r}`)}
          </Link>
        ) : (
          <Link key={r} href="/plans" title={t("lockedRange", { plan: tl("plan.silver") })} className="flex min-h-10 shrink-0 items-center gap-1 rounded-md px-3.5 py-1 text-xs text-text-3 hover:bg-surface-2 sm:min-h-0 sm:px-3">
            <LockIcon className="h-3.5 w-3.5" />
            {t(`ranges.${r}`)}
          </Link>
        ),
      )}
    </nav>
  );

  return (
    <div className="mx-auto max-w-7xl px-4 py-6 sm:py-10">
      <CrumbsLd locale={locale} path="/chart" name={t("title")} />
      <header className="mb-4 sm:mb-6">
        <h1 className="text-2xl font-extrabold sm:text-3xl">{t("title")}</h1>
        <p className="mt-2 text-text-2">{t("subtitle")}</p>
      </header>

      <nav aria-label={t("viewLabel")} className="mb-4 flex gap-1">
        {([["", t("viewSingle")], ["compare", t("viewCompare")]] as const).map(([v, name]) => {
          const on = (v === "compare") === compareView;
          return (
            <Link key={v || "single"} href={v ? chartHref({ view: v }) : { pathname: "/chart", query: Object.fromEntries(Object.entries(chartHref({}).query).filter(([key]) => key !== "view")) }} aria-current={on ? "page" : undefined}
              className={`rounded-lg border px-4 py-1.5 text-sm ${on ? "border-graphite bg-graphite font-bold text-white" : "border-border bg-surface text-text-2 hover:border-gold"}`}>
              {name}
            </Link>
          );
        })}
      </nav>

      <div className="grid gap-6 lg:grid-cols-[1fr_300px]">
        <div className="min-w-0 space-y-4">
          {compareView ? (
            <section className="rounded-card border border-border bg-surface shadow-soft">
              <div className="flex flex-wrap items-center gap-2 border-b border-border p-4">
                <span className="text-sm text-text-2">{t("comparing")}</span>
                {SLOTS.map((k, i) => {
                  const c = compare[i];
                  if (!c) return null;
                  const pts = c.points;
                  const bp = pts.length > 1 && pts[0]!.v ? Math.trunc(((pts[pts.length - 1]!.v - pts[0]!.v) * 10_000) / pts[0]!.v) : null;
                  return (
                    <span key={k} className="inline-flex items-center gap-1.5 rounded-full border-2 bg-surface px-2.5 py-1 text-sm" style={{ borderColor: COMPARE_COLORS[i] }}>
                      <i className="inline-block h-2.5 w-2.5 rounded-full" style={{ background: COMPARE_COLORS[i] }} />
                      {c.row.series.product.name}
                      {c.locked ? (
                        <Link href="/plans" className="flex items-center gap-1 text-xs font-bold text-gold-dark hover:underline"><LockIcon className="h-3.5 w-3.5" />{tl(`plan.${c.locked}`)}</Link>
                      ) : bp !== null && (
                        <b className={`text-xs tabular-nums ${bp >= 0 ? "text-up" : "text-down"}`} dir="ltr">{formatBp(bp, locale)}</b>
                      )}
                      <Link href={chartHref({ [k]: "" })} aria-label={t("compareRemove", { name: c.row.series.product.name })} className="ms-0.5 px-1 text-text-3 hover:text-down">×</Link>
                    </span>
                  );
                })}
                {firstEmpty && (
                  <form action={locale === "en" ? "/en/chart" : "/chart"} className="flex w-full min-w-0 sm:inline-flex sm:w-auto">
                    {Object.entries(chartHref({}).query).filter(([key]) => key !== firstEmpty).map(([key, v]) => <input key={key} type="hidden" name={key} value={String(v)} />)}
                    <SlotSelect name={firstEmpty} value="" selectedLabel="" noneLabel={t("compareAdd")} label={t("compareAdd")} hideLabel searchLabel={t("productSearch")} emptyLabel={t("productNoMatch")} locale={locale} exclude={picked.filter(Boolean)} />
                    <noscript><button className="ms-2 rounded-control bg-graphite px-3 py-1 text-sm text-white">OK</button></noscript>
                  </form>
                )}
              </div>
              {rangeNav}
              <div className="p-5">
                {compareLines.length ? (
                  <CompareChart lines={compareLines} locale={locale} intraday={compareRange === "1D" || compareRange === "1W"} unit={compareUnit} texts={{ price: t("compareModePrice"), pct: t("compareModePct"), notePrice: t("compareNotePrice"), notePct: t("compareNote") }} />
                ) : (
                  <p className="py-16 text-center text-text-2">{t("compareEmpty")}</p>
                )}
                {lockedPlanName && (
                  <p className="mt-2 flex items-center gap-1.5 text-xs text-text-2">
                    <LockIcon className="h-4 w-4 shrink-0" />
                    {t("compareFree", { plan: lockedPlanName })}
                    <Link href="/plans" className="font-bold text-gold-dark hover:underline">{tl("upgrade", { plan: lockedPlanName })}</Link>
                  </p>
                )}
              </div>
            </section>
          ) : (
          <>
          <form action={locale === "en" ? "/en/chart" : "/chart"} className="grid grid-cols-2 items-end gap-3 rounded-card border border-border bg-surface p-4 shadow-soft sm:flex sm:flex-wrap [&>label:nth-of-type(n+3)]:col-span-2">
            <input type="hidden" name="range" value={range} />
            {SLOTS.map((k, i) => <input key={k} type="hidden" name={k} value={picked[i]} />)}
            <AutoSubmitSelect name="metal" value={metal} label={t("metal")}>
              {pickerMetals.map((m) => <option key={m.slug} value={m.slug} disabled={m.empty}>{m.empty ? t("metalNoData", { metal: m.name }) : m.name}</option>)}
            </AutoSubmitSelect>
            <AutoSubmitSelect name="cat" value={cat} label={t("category")}>
              {kinds.map((c) => <option key={c} value={c}>{t(`kinds.${c}`)}</option>)}
            </AutoSubmitSelect>
            <AutoSubmitSelect name="src" value={src} label={t("sourceFilter")}>
              {sources.map((x) => <option key={x} value={x}>{t(`sources.${x}`)}</option>)}
            </AutoSubmitSelect>
            {/* With a search (client, 2026-11-20: too many to scroll through), over the products of the chosen category
                only (client, 2026-12-01: «scrap» opens only the scrap products). */}
            <ProductPicker
              name="series"
              value={row.series.slug}
              label={t("product")}
              searchLabel={t("productSearch")}
              emptyLabel={t("productNoMatch")}
              options={products.map((r) => ({
                slug: r.series.slug,
                label: `${r.series.product.name} — ${r.series.market.name}${chartLocked(r) ? ` (${t("lockedOption", { plan: lockedPlanName || tl("plan.silver") })})` : ""}`,
                cat,
                src,
                catLabel: t(`kinds.${cat}`),
              }))}
            />
            {!usd && (
              <AutoSubmitSelect name="unit" value={unit} label={t("unit")}>
                {(meter ? METER_UNITS : bar ? BAR_UNITS : UNITS).map((u) => (
                  <option key={u} value={u}>{t(`unitOptions.${u}`)}</option>
                ))}
              </AutoSubmitSelect>
            )}
            <noscript>
              <button className="rounded-control bg-graphite px-4 py-2 text-sm text-white">OK</button>
            </noscript>
          </form>

          <section className="rounded-card border border-border bg-surface shadow-soft">
            <div className="flex flex-wrap items-end gap-x-8 gap-y-3 border-b border-border p-5">
              <div>
                <div className="text-xs text-text-2">{t("current")}</div>
                <div className="text-2xl font-extrabold tabular-nums">
                  {usd && "$"}
                  <LivePrice slug={row.series.slug} display={display} fallback={row.price ? formatPriceValue(row.price, locale, display) : "—"} />
                  <span className="ms-2 text-xs font-normal text-text-3" dir="ltr">{priceUnitLabel(row.series, locale, display)}</span>
                </div>
              </div>
              {stats && <Stat label={t("change", { range: t(`ranges.${range}`) })} value={formatBp(stats.changeBp, locale)} tone={stats.changeBp >= 0 ? "text-up" : "text-down"} ltr />}
              {stats && <div className="hidden sm:contents">{rangeStats}</div>}
            </div>

            {rangeNav}

            <div className="p-5">
              {lockedPlan ? (
                <Locked plan={lockedPlan} title={`${row.series.product.name} — ${row.series.market.name}`}>{lockedText(lockedPlan, historyOnly)}</Locked>
              ) : points.length > 1 ? (
                <AreaChart points={points} locale={locale} intraday={range === "1D" || range === "1W"} format={usd ? "usd" : "int"} metal={row.series.metal.slug} dash={row.series.market.slug === "ime" ? "8 6" : row.series.category.slug === "scrap" ? "1 6" : undefined} />
              ) : (
                <p className="py-16 text-center text-text-2">{t("noHistory")}</p>
              )}
              {widened && !lockedPlan && points.length > 1 && <p className="mt-3 text-xs text-text-2">{t("rangeWidened", { asked: t(`ranges.${askedRange}`), shown: t(`ranges.${range}`) })}</p>}
              <p className="mt-3 text-xs text-text-3">
                {t("source", { source: row.source ?? row.series.market.name, time: "" })}
                <LiveUpdated slug={row.series.slug} fallback={row.observedAt} />
              </p>
            </div>
            {stats && <div className="grid grid-cols-3 gap-3 border-t border-border p-5 sm:hidden">{rangeStats}</div>}
          </section>
          </>
          )}

          {/* The analyses about this metal (client, 2026-10-28): titles and summaries for everyone, the text stays Gold.
              Nothing when there are none; the full list lives under «پیش‌بینی و تحلیل». */}
          {related.length > 0 && (
            <section>
              <div className="mb-3 flex flex-wrap items-end justify-between gap-2">
                <h2 className="font-bold">{t("relatedTitle", { metal: row.series.metal.name })}</h2>
                <Link href={{ pathname: "/analysis", query: { metal: row.series.metal.slug } }} className="text-sm font-bold text-gold-dark hover:text-gold">
                  {t("relatedAll", { metal: row.series.metal.name })}
                </Link>
              </div>
              <ul className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
                {related.map((a) => (
                  <li key={a.slug} className="flex"><div className="flex w-full flex-col [&>article]:flex-1"><InsightCard a={a} locale={locale} /></div></li>
                ))}
              </ul>
            </section>
          )}
        </div>

        <aside className="min-w-0">
          <PhoneFold label={t("compareShow")} hideLabel={t("compareHide")}>
          <h2 className="mb-1 text-sm font-bold">{t("compareTitle")}</h2>
          <p className="mb-3 text-xs text-text-3">{t("compareHint")}</p>
          <form action={locale === "en" ? "/en/chart" : "/chart"} className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-1">
            <input type="hidden" name="series" value={row.series.slug} />
            <input type="hidden" name="metal" value={metal} />
            <input type="hidden" name="cat" value={cat} />
            <input type="hidden" name="src" value={src} />
            <input type="hidden" name="range" value={range} />
            <input type="hidden" name="unit" value={unit} />
            {compareView && <input type="hidden" name="view" value="compare" />}
            {SLOTS.map((k, i) => {
              const c = compare[i];
              return (
                <div key={k} className={`min-w-0 rounded-card border bg-surface p-3 shadow-soft ${c && c.row.series.slug === row.series.slug ? "border-gold" : "border-border"}`}>
                  <SlotSelect name={k} value={picked[i]!} selectedLabel={c ? optionName(c.row) : ""} noneLabel={t("compareNone")} label={t("compareSlot", { n: i + 1 })} searchLabel={t("productSearch")} emptyLabel={t("productNoMatch")} locale={locale} exclude={picked.filter((x) => x && x !== picked[i])} />
                  {c && (
                    <Link href={openHref(c.row)} className="mt-2 block rounded-md hover:bg-surface-2" aria-label={t("compareOpen", { name: c.row.series.product.name })}>
                      <div className="flex items-baseline justify-between gap-2 text-xs">
                        <span className="truncate font-bold">{c.row.series.metal.name} · {catLabel(catOf(c.row))}</span>
                        <span className="shrink-0 tabular-nums">
                          {c.row.price ? (c.row.series.currency === "USD" ? "$" : "") + formatPriceValue(c.row.price, locale) : "—"}
                        </span>
                      </div>
                      {c.locked ? <p className="mt-2 text-xs text-text-3">{lockedText(c.locked, c.lockedHistory)}</p> : <Sparkline values={c.values} className="mt-1 h-14 w-full" />}
                    </Link>
                  )}
                </div>
              );
            })}
            <noscript>
              <button className="rounded-control bg-graphite px-4 py-2 text-sm text-white">OK</button>
            </noscript>
          </form>
          </PhoneFold>
        </aside>
      </div>
    </div>
  );
}

function Stat({ label, value, tone = "", ltr = false }: { label: string; value: string; tone?: string; ltr?: boolean }) {
  return (
    <div>
      <div className="text-xs text-text-2">{label}</div>
      <div className={`font-bold tabular-nums ${tone}`} dir={ltr ? "ltr" : undefined}>{value}</div>
    </div>
  );
}

function statsOf(vs: number[]) {
  const first = vs[0] ?? 0;
  const last = vs[vs.length - 1] ?? 0;
  return {
    changeBp: first ? Math.trunc(((last - first) * 10_000) / first) : 0,
    high: Math.max(...vs),
    low: Math.min(...vs),
  };
}

function uniqueBy<T>(xs: T[], key: (x: T) => string): T[] {
  const seen = new Set<string>();
  return xs.filter((x) => (seen.has(key(x)) ? false : (seen.add(key(x)), true)));
}
