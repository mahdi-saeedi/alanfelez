"use client";


import { useLocale, useTranslations } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import type { Locale } from "@alanfelez/ui/format";
import { ChangePill } from "./ChangePill";
import { useLive, useLiveMap } from "./LivePrices";
import { pickMovers } from "@/lib/movers";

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
 * «بیشترین رشد» / «بیشترین کاهش» sidebar blocks. Ranked by the same live change the pills show: ranked by the
 * server-rendered one, a price entered after the page was rendered stood red under «بیشترین رشد» (owner, 2026-12-28).
 * Only the rows the server picked are here, so a new big mover joins on the next page load.
 */
export function Movers({ rows, count = 3 }: { rows: Row[]; count?: number }) {
  const t = useTranslations("prices");
  const live = useLiveMap();
  const now = rows.map((r) => {
    const l = live[r.series.slug];
    return l ? { ...r, change: l.change } : r;
  });
  const { gainers, losers } = pickMovers(now, count);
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

