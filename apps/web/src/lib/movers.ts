import type { Schemas } from "@alanfelez/api-client";

type Row = Schemas["PriceRow"];

const MAX_GAP_DAYS = 7;

// Calendar days in Iran between the two prices (Tehran has no daylight saving, so days are all 24 h).
function recent(r: Row) {
  if (!r.observedAt || !r.previousAt) return true; // an older API during a rollout sends no previousAt
  const tehranDay = (iso: string) => Math.floor((Date.parse(iso) + 3.5 * 3_600_000) / 86_400_000);
  return tehranDay(r.observedAt) - tehranDay(r.previousAt) <= MAX_GAP_DAYS;
}

/**
 * The biggest gainers and losers of the day. «Of the day» (owner, 2026-12-06): per market, only the rows priced on that
 * market's latest day that has prices (Tehran time). Until staff enter new prices that stays yesterday's (or older) list,
 * however many days pass. Per market, so that the world prices, which come every day, do not push out the domestic ones
 * the owner enters by hand. A product traded once a week (IME) joins the list on its trading day only, and its change since
 * the week before does not pose as a daily move.
 *
 * And only against a recent price (owner, 2026-12-26): when the earlier price is more than 7 days older than the new one,
 * the percentage is not news of the day, so the product stays off these lists (it keeps its % in the table).
 */
export function pickMovers(rows: Row[], count = 3): { gainers: Row[]; losers: Row[] } {
  const day = (r: Row) => (r.observedAt ? new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Tehran" }).format(new Date(r.observedAt)) : "");
  const latestDay = new Map<string, string>();
  for (const r of rows) {
    if (r.change && day(r) > (latestDay.get(r.series.market.slug) ?? "")) latestDay.set(r.series.market.slug, day(r));
  }
  const withChange = rows.filter((r) => r.change && day(r) === latestDay.get(r.series.market.slug) && recent(r));
  const byBp = [...withChange].sort((a, b) => (b.change?.bp ?? 0) - (a.change?.bp ?? 0));
  return {
    gainers: byBp.filter((r) => (r.change?.bp ?? 0) > 0).slice(0, count),
    losers: byBp.filter((r) => (r.change?.bp ?? 0) < 0).reverse().slice(0, count),
  };
}

/** Only the rows the movers blocks will show, so the page does not carry every price into a client component. */
export function moverRows(rows: Row[], count = 3): Row[] {
  const { gainers, losers } = pickMovers(rows, count);
  return [...gainers, ...losers];
}
