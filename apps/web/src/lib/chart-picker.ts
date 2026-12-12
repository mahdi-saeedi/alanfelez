import "server-only";
import { getTranslations } from "next-intl/server";
import { getEntitlements, getPrices, type Locale, type PriceRow } from "./prices";

/** Picker categories, in this order: a global price is its own category whatever its product, and so are the Iran
 *  Mercantile Exchange rows (client, 2026-12-02: «the exchange is missing from the categories of the chart»). */
export const CATS = ["global", "ime", "intermediate", "scrap", "raw"] as const;
export type Cat = (typeof CATS)[number];
export function catOf(r: PriceRow): Cat {
  if (r.series.market.scope === "global") return "global";
  if (r.series.market.slug === "ime") return "ime";
  const c = r.series.category.slug;
  return c === "intermediate" || c === "scrap" ? c : "raw";
}

/**
 * The chart page's two filters (client, 2026-12-12): the product kind (raw minerals, products, scrap) and, next to it, the
 * price source (world, Iran Mercantile Exchange, domestic market). Any product has one of each.
 */
export const KINDS = ["raw", "intermediate", "scrap"] as const;
export type Kind = (typeof KINDS)[number];
export const SOURCES = ["global", "ime", "market"] as const;
export type Source = (typeof SOURCES)[number];
export function kindOf(r: PriceRow): Kind {
  const c = r.series.category.slug;
  return c === "intermediate" || c === "scrap" ? c : "raw";
}
export function sourceOf(r: PriceRow): Source {
  if (r.series.market.scope === "global") return "global";
  return r.series.market.slug === "ime" ? "ime" : "market";
}

/** Option groups "metal · category" (e.g. «مس · ضایعات», «مس · قیمت جهانی»), in the API's order. */
export function groupByMetalAndCategory(rows: PriceRow[], label: (c: Cat) => string): [string, PriceRow[]][] {
  const m = new Map<string, PriceRow[]>();
  for (const r of rows) {
    const key = `${r.series.metal.name} · ${label(catOf(r))}`;
    m.set(key, [...(m.get(key) ?? []), r]);
  }
  return [...m];
}

export type SlotGroup = { group: string; options: { slug: string; label: string }[] };

/**
 * Every product the compare slots may pick, by group, as plain {slug, label}. The chart page does NOT put these in its HTML (four slots × every
 * product was 3 MB): the slots load them from /api/chart-options once the page is up (client, 2026-12-04: the site must stay light).
 * Same labels as the page's own `optionName`: a product the plan doesn't include is marked.
 */
export async function slotGroups(locale: Locale): Promise<SlotGroup[]> {
  const [prices, ent, t, tl] = await Promise.all([
    getPrices(locale),
    getEntitlements(),
    getTranslations({ locale, namespace: "chart" }),
    getTranslations({ locale, namespace: "lock" }),
  ]);
  if (!prices) return [];
  const lockedSlugs = new Set((prices.lockedSeries ?? []).map((s) => s.slug));
  const all: PriceRow[] = [...prices.items, ...(prices.lockedSeries ?? []).map((series) => ({ series }) as PriceRow)];
  const lockedPlanName = prices.lockedFeature ? tl(`plan.${prices.lockedFeature.requiredPlan}`) : "";
  const chartsAll = ent?.features["chart.full"] === true;
  const chartLocked = (r: PriceRow) => lockedSlugs.has(r.series.slug) || (!chartsAll && r.series.market.scope !== "global" && r.series.market.slug !== "ime");
  const optionName = (r: PriceRow) =>
    `${r.series.product.name} — ${r.series.market.name}${chartLocked(r) ? ` (${t("lockedOption", { plan: lockedPlanName || tl("plan.silver") })})` : ""}`;
  return groupByMetalAndCategory(all, (c) => t(`categories.${c}`)).map(([group, list]) => ({
    group,
    options: list.map((r) => ({ slug: r.series.slug, label: optionName(r) })),
  }));
}
