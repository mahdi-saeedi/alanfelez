"use client";

import { useLocale, useTranslations } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import { formatPriceValue, type Locale } from "@alanfelez/ui/format";
import { useLive, useLiveMap } from "./LivePrices";
import { ChangePill } from "./ChangePill";
import type { TickerEntry } from "@/lib/ticker";

type Price = Schemas["Price"];

function Item({ entry }: { entry: TickerEntry }) {
  const locale = useLocale() as Locale;
  const t = useTranslations("prices");
  const map = useLiveMap();
  const [first] = entry.members;
  const single = useLive(first![0]);
  let price: Price | undefined;
  let high: Price | undefined; // the top of a group's range
  let bp: number | undefined;
  if (entry.members.length === 1) {
    // The live value, else the server's (the provider starts from the same members, so this is only a safety net).
    price = single?.price ?? { amount: first![1], currency: entry.currency, unit: entry.unit } as Price;
    bp = single ? single.change?.bp : first![2] ?? undefined;
  } else {
    // A group shows the lowest–highest of its prices (all in the first one's currency and unit; owner 2026-12-19: no averages) and the mean of their changes.
    const live = entry.members.map(([slug, amount, mbp]) => map[slug] ?? { price: { amount, currency: entry.currency, unit: entry.unit } as Price, change: mbp === null ? undefined : { bp: mbp } });
    const amounts = live.map((v) => BigInt(v.price.amount));
    const lo = amounts.reduce((a, b) => (b < a ? b : a));
    const hi = amounts.reduce((a, b) => (b > a ? b : a));
    price = { amount: lo.toString(), currency: entry.currency, unit: entry.unit } as Price;
    if (hi !== lo) high = { amount: hi.toString(), currency: entry.currency, unit: entry.unit } as Price;
    const bps = live.flatMap((v) => (v.change ? [v.change.bp] : []));
    bp = bps.length ? Math.round(bps.reduce((a, b) => a + b, 0) / bps.length) : undefined;
  }
  // Which market and unit each number is (client, 2026-11-01): the same metal appears once for the IME and once world-wide.
  const unit = entry.currency === "USD" ? `$/${t(`units.${entry.unit}`)}` : `${t("unitLabel.toman")}/${t(`units.${entry.unit}`)}`;
  return (
    <li className="flex shrink-0 items-center gap-2 border-e border-graphite-3 px-5 text-xs">
      <span className="text-silver-light">{entry.label}</span>
      <span className={`rounded px-1.5 py-px text-[10px] ${entry.world ? "bg-info/25 text-info-bg" : "bg-gold/25 text-gold-light"}`}>
        {entry.world ? t("tickerWorld") : entry.marketSlug === "ime" ? t("tickerIme") : entry.marketName}
      </span>
      <span className="font-bold tabular-nums text-white">
        {price ? `${entry.currency === "USD" ? "$" : ""}${formatPriceValue(price, locale)}` : "—"}
        {price && high ? `–${formatPriceValue(high, locale)}` : ""}
      </span>
      <span className="text-[10px] text-silver-light">{unit}</span>
      <ChangePill bp={bp} locale={locale} size="sm" />
    </li>
  );
}

/** Seconds each entry takes to cross (client, 2026-11-18: slower), so the speed stays the same however many there are. */
const SECONDS_PER_ENTRY = 8;

/** The scrolling bar above the header: each metal's world price and IME prices (the base series), updated live. */
export function PriceTicker({ entries }: { entries: TickerEntry[] }) {
  if (entries.length === 0) return null;
  return (
    <div className="overflow-hidden border-b border-graphite-2 bg-graphite py-1.5" aria-label="ticker">
      {/* Two copies side by side scroll by half their width, so the loop is seamless. */}
      <ul className="flex w-max animate-ticker hover:[animation-play-state:paused]" style={{ animationDuration: `${Math.max(60, entries.length * SECONDS_PER_ENTRY)}s` }}>
        {[0, 1].map((copy) => entries.map((e) => <Item key={`${copy}-${e.key}`} entry={e} />))}
      </ul>
    </div>
  );
}
