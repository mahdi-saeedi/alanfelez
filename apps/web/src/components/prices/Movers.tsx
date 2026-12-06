"use client";


import { useLocale, useTranslations } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import type { Locale } from "@alanfelez/ui/format";
import { ChangePill } from "./ChangePill";
import { useLive } from "./LivePrices";

type Row = Schemas["PriceRow"];

function MoverItem({ row }: { row: Row }) {
  const locale = useLocale() as Locale;
  const live = useLive(row.series.slug, row);
  return (
    <li className="flex items-center justify-between gap-2 py-1.5 text-sm">
      <span className="truncate">{row.series.product.name}</span>
      <ChangePill bp={live?.change?.bp} locale={locale} size="sm" />
    </li>
  );
}

/**
 * «بیشترین رشد» / «بیشترین کاهش» sidebar blocks. Ranked by the server-rendered change; the values inside update
 * live (re-ranking on every tick would make the list jump around).
 */
export function Movers({ rows, count = 3 }: { rows: Row[]; count?: number }) {
  const t = useTranslations("prices");
  // «Of the day» (owner, 2026-12-06): per market, only the rows priced on that market's latest day that has prices (Tehran
  // time). Until staff enter new prices that stays yesterday's (or older) list, however many days pass; as soon as they
  // enter new ones it is those. Per market, so that the world prices, which come every day, do not push out the
  // domestic ones the owner enters by hand. A product traded once a week (IME) therefore joins the list on its trading
  // day only, and its change since the week before does not pose as a daily move.
  const day = (r: Row) => (r.observedAt ? new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Tehran" }).format(new Date(r.observedAt)) : "");
  const latestDay = new Map<string, string>();
  for (const r of rows) {
    if (r.change && day(r) > (latestDay.get(r.series.market.slug) ?? "")) latestDay.set(r.series.market.slug, day(r));
  }
  const withChange = rows.filter((r) => r.change && day(r) === latestDay.get(r.series.market.slug));
  const byBp = [...withChange].sort((a, b) => (b.change?.bp ?? 0) - (a.change?.bp ?? 0));
  const gainers = byBp.filter((r) => (r.change?.bp ?? 0) > 0).slice(0, count);
  const losers = byBp.filter((r) => (r.change?.bp ?? 0) < 0).reverse().slice(0, count);
  return (
    <>
      <section className="rounded-card border border-border bg-surface p-4 shadow-soft">
        <h2 className="mb-2 text-sm font-bold text-up">{t("gainers")}</h2>
        {gainers.length ? <ul>{gainers.map((r) => <MoverItem key={r.series.slug} row={r} />)}</ul> : <p className="text-xs text-text-3">{t("moversNone")}</p>}
      </section>
      <section className="rounded-card border border-border bg-surface p-4 shadow-soft">
        <h2 className="mb-2 text-sm font-bold text-down">{t("losers")}</h2>
        {losers.length ? <ul>{losers.map((r) => <MoverItem key={r.series.slug} row={r} />)}</ul> : <p className="text-xs text-text-3">{t("moversNone")}</p>}
      </section>
    </>
  );
}

