"use client";

import { useLocale } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import { formatPriceValue, formatTime, priceUnitLabel, type Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { useLive } from "./LivePrices";
import { ChangePill } from "./ChangePill";
import { MetalCardTile } from "./MetalCardTile";
import { cardLook } from "./metal-colors";

const CARD = "relative block h-full overflow-hidden rounded-card bg-gradient-to-br from-graphite-2 to-[#141a26] p-3 pb-4 text-center shadow-soft";

/** The soft halo behind the tile and the bar under the card, in the metal's colour. */
function Halo({ slug }: { slug: string }) {
  return <span aria-hidden className="pointer-events-none absolute inset-x-4 top-1 h-28 rounded-full opacity-40 blur-2xl" style={{ background: cardLook(slug).glow }} />;
}

/** The 30-day line of the card (the hero chart's points), in the metal's colour with a soft fill; no axes. */
function Spark({ values, color }: { values: number[]; color: string }) {
  const w = 100;
  const h = 28;
  const min = Math.min(...values);
  const span = Math.max(...values) - min || 1;
  const pts = values.map((v, i) => `${((i / (values.length - 1)) * w).toFixed(1)},${(h - 2 - ((v - min) / span) * (h - 4)).toFixed(1)}`);
  return (
    <svg viewBox={`0 0 ${w} ${h}`} preserveAspectRatio="none" className="mt-3 h-7 w-full" aria-hidden>
      <polygon points={`${pts.join(" ")} ${w},${h} 0,${h}`} fill={color} opacity="0.16" />
      <polyline points={pts.join(" ")} fill="none" stroke={color} strokeWidth="2" vectorEffect="non-scaling-stroke" strokeLinejoin="round" strokeLinecap="round" />
    </svg>
  );
}

/**
 * Home-page card (design 02-home-live-prices; the dark metal card, client 2026-12-02): the metal's tile, live price,
 * unit, daily change, source and time of the last update.
 */
export function PriceCard({ row, spark }: { row: Schemas["PriceRow"]; spark?: number[] }) {
  const locale = useLocale() as Locale;
  const live = useLive(row.series.slug, row);
  const flash = live?.flash === "up" ? "animate-flash-up" : live?.flash === "down" ? "animate-flash-down" : "";
  const look = cardLook(row.series.metal.slug);
  return (
    <Link href={{ pathname: "/chart", query: { series: row.series.slug } }} className={`${CARD} ring-1 ring-black/10 transition hover:-translate-y-0.5 hover:ring-gold`}>
      <Halo slug={row.series.metal.slug} />
      <div className="relative">
        <MetalCardTile slug={row.series.metal.slug} name={row.series.metal.name} />
        <div key={live?.tick} className={`mt-3 rounded-md text-2xl font-extrabold tabular-nums text-white ${flash}`}>
          {live ? formatPriceValue(live.price, locale) : "—"}
        </div>
        <div className="mt-0.5 text-xs text-slate-400" dir="ltr">{priceUnitLabel(row.series, locale)}</div>
        <div className="mt-2"><ChangePill bp={live?.change?.bp} locale={locale} dark /></div>
        {spark && spark.length > 1 && <Spark values={spark} color={look.glow} />}
        <div className="mt-2 text-[11px] leading-5 text-slate-400">
          {row.source ?? row.series.market.name}
          <span className="tabular-nums"> · {live ? formatTime(live.observedAt, locale) : ""}</span>
        </div>
        <span aria-hidden className="mx-auto mt-3 block h-1 w-3/4 rounded-full" style={{ background: look.glow }} />
      </div>
    </Link>
  );
}

/** The same card for a metal with no world price yet (the «به‌زودی» card): dimmed, no price. */
export function PriceCardSoon({ slug, name, label }: { slug: string; name: string; label: string }) {
  return (
    <div className={`${CARD} opacity-70`}>
      <div className="relative">
        <MetalCardTile slug={slug} name={name} />
        <div className="mt-3 text-2xl font-extrabold text-slate-500">—</div>
        <div className="mt-2 text-xs text-slate-400">{label}</div>
      </div>
    </div>
  );
}
