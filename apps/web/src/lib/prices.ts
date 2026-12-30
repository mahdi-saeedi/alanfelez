import "server-only";
import { cache } from "react";
import type { Schemas } from "@alanfelez/api-client";
import { api, callerApi } from "./api";

export type PriceRow = Schemas["PriceRow"];
export type PriceList = Schemas["PriceList"];
export type Entitlements = Schemas["Entitlements"];
export type Locale = "fa" | "en";

/**
 * Latest prices the caller may see (deduplicated per request). Anonymous responses are cached for 5 s.
 * Only pages that show the full table ask for it: fetching paid rows counts as using a paid feature (refund rule).
 */
export const getPrices = cache(async (locale: Locale, metal?: string, category?: string, market?: string): Promise<PriceList | null> => {
  return fetchPrices(locale, { metal, category, market });
});

/**
 * The same list the API gives for `?metal=&category=&market=`, cut from the full list the page already has: one request
 * (and one 1 MB parse) instead of two. Locked series are counted per filter, as the API does.
 */
export function filterPrices(all: PriceList, f: { metal?: string; category?: string; market?: string }): PriceList {
  // A world price (LME and the like) is filed under a category in the data (aluminium and iron under «محصولات میانی», brass and cast iron
  // under «مواد اولیه»), but it belongs to none of the three: it shows only under «همه» (client, 2026-12-04 for raw, 2026-12-08 for all).
  const keep = (r: PriceRow["series"]) =>
    (!f.metal || r.metal.slug === f.metal) &&
    (!f.category || (r.category.slug === f.category && r.market.scope !== "global")) &&
    (!f.market || r.market.slug === f.market);
  const items = all.items.filter((r) => keep(r.series));
  const lockedSeries = (all.lockedSeries ?? []).filter(keep);
  return {
    ...all,
    items,
    lockedSeries,
    lockedCount: lockedSeries.length,
    lockedFeature: lockedSeries.length ? all.lockedFeature : undefined,
  };
}

/** Base series only (ticker, home cards): the same for every tier, never counts as paid use. */
export const getBasePrices = cache(async (locale: Locale): Promise<PriceList | null> => fetchPrices(locale, { base: true }));

async function fetchPrices(locale: Locale, query: { metal?: string; category?: string; market?: string; base?: boolean }): Promise<PriceList | null> {
  const { client, personal } = await callerApi();
  const res = await client.GET("/v1/prices", {
    params: { header: { "Accept-Language": locale }, query },
    ...(personal ? { cache: "no-store" as const } : { next: { revalidate: 5 } }),
  });
  return res.data ?? null;
}

/** Product counts per metal for the /prices overview (no prices, so the page stays light). */
export async function getPriceSummary(): Promise<Schemas["PriceSummary"] | null> {
  const { client, personal } = await callerApi();
  const res = await client.GET("/v1/prices/summary", personal ? { cache: "no-store" } : { next: { revalidate: 5 } });
  return res.data ?? null;
}

/** The day's biggest gainers and losers: names and percentages, the same for everyone. */
export async function getMovers(locale: Locale, metal?: string): Promise<Schemas["PriceMovers"] | null> {
  const res = await api.GET("/v1/prices/movers", { params: { header: { "Accept-Language": locale }, query: { metal } }, next: { revalidate: 5 } });
  return res.data ?? null;
}

/** The caller's tier and features (never cached across users). */
export const getEntitlements = cache(async (): Promise<Entitlements | null> => {
  const { client } = await callerApi();
  const res = await client.GET("/v1/me/entitlements", { cache: "no-store" });
  return res.data ?? null;
});

/** History of one series. A 403 comes back as `locked` with the plan that unlocks it. */
export const getHistory = cache(async (locale: Locale, slug: string, range: Schemas["ChartRange"]) => {
  const { client, personal } = await callerApi();
  const res = await client.GET("/v1/series/{slug}/points", {
    params: { header: { "Accept-Language": locale }, path: { slug }, query: { range } },
    ...(personal ? { cache: "no-store" as const } : { next: { revalidate: 30 } }),
  });
  if (res.data) return { data: res.data } as const;
  const err = res.error as Schemas["Problem"] | undefined;
  if (res.response.status === 403 && err?.code === "FEATURE_LOCKED") {
    return { locked: { feature: err.feature ?? "", plan: err.requiredPlan ?? "silver" } } as const;
  }
  return { error: res.response.status } as const;
});
