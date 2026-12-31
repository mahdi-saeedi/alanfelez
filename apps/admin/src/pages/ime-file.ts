/**
 * The exchange's own offer file (tableExport.csv from the IME site), uploaded as it is (owner, 2026-12-31). Each row of
 * the site is found by the file's symbol («نماد»): the series of a symbol is named <metal>-ime-<symbol>-ime.
 * The price of a symbol and day is the weighted average of its contracts (value of the trades / volume, Rial per kg);
 * when a symbol traded both at and above its base price, only the trades above it count (owner, 2026-12-21).
 * Plain helpers (no React).
 */
import type { Schemas } from "@alanfelez/api-client";
import { jalaliToGregorian } from "@alanfelez/ui/jalali";
import { normalizeDigits } from "../amount";

type Series = Schemas["AdminSeries"];

const COLUMNS = { name: "نام کالا", symbol: "نماد", producer: "تولید کننده", value: "ارزش معامله (هزارریال)", base: "قیمت پایه عرضه", volume: "حجم قرارداد", unit: "واحد", date: "تاریخ معامله" };
const title = (s: string) => s.replace(/^﻿/, "").replace(/‌/g, " ").replace(/\s+/g, " ").trim();
const columnsOf = (head: string[]) => {
  const titles = head.map(title);
  return Object.fromEntries(Object.entries(COLUMNS).map(([k, v]) => [k, titles.indexOf(title(v))])) as Record<keyof typeof COLUMNS, number>;
};

/** Is this the exchange's file (and not the daily price file)? */
export const isImeFile = (rows: string[][]) => Object.values(columnsOf(rows[0] ?? [])).every((i) => i >= 0);

const number = (v: string | undefined) => Number(normalizeDigits(v ?? "").replace(/[,٬]/g, "")) || 0;
const symbolKey = (symbol: string) => symbol.trim().toLowerCase().replace(/[^a-z0-9-]/g, "-");

export type ImePlanned = { series: string; amount: string; observedAt: string; unchanged: boolean; row: number };
export type ImeSkipped = { series: string; reason: "imeUnknown" | "imeUnit" | "imeDate" | "imeSame"; text: string };

export function planImeFile(rows: string[][], bySlug: Map<string, Series>, now = new Date()): { planned: ImePlanned[]; skipped: ImeSkipped[] } {
  const c = columnsOf(rows[0] ?? []);
  const bySymbol = new Map<string, Series>();
  for (const s of bySlug.values()) {
    const m = /-ime-(.+)-ime$/.exec(s.slug);
    if (s.market === "ime" && m) bySymbol.set(m[1]!, s);
  }
  type Trade = { value: number; volume: number; aboveBase: boolean };
  const days = new Map<string, { symbol: string; label: string; date: string; unit: string; row: number; trades: Trade[] }>();
  for (const [at, r] of rows.slice(1).entries()) {
    const symbol = (r[c.symbol] ?? "").trim();
    const value = number(r[c.value]);
    const volume = number(r[c.volume]);
    // Offers that found no buyer have no price.
    if (!symbol || value <= 0 || volume <= 0) continue;
    const date = normalizeDigits(r[c.date] ?? "").trim();
    const unit = (r[c.unit] ?? "").trim();
    const key = `${symbol}|${date}`;
    const day = days.get(key) ?? { symbol, date, unit, row: at + 2, label: `${(r[c.name] ?? "").trim()}، ${(r[c.producer] ?? "").trim()} (${symbol})`, trades: [] };
    const base = number(r[c.base]);
    // Value is in thousand Rial and volume in tons, so their ratio is Rial per kg.
    day.trades.push({ value, volume, aboveBase: base > 0 && value / volume > base * 1.00001 });
    days.set(key, day);
  }

  const planned: ImePlanned[] = [];
  const skipped: ImeSkipped[] = [];
  // Oldest day first, so that the newest ends up as the latest price.
  for (const d of [...days.values()].sort((a, b) => a.date.localeCompare(b.date))) {
    const key = symbolKey(d.symbol);
    const s = bySymbol.get(key) ?? bySymbol.get(key.replace(/-00$/, ""));
    if (!s) { skipped.push({ series: d.symbol, reason: "imeUnknown", text: d.label }); continue; }
    if (d.unit !== "تن" || (s.unit !== "kg" && s.unit !== "ton") || s.currency !== "IRR") { skipped.push({ series: s.slug, reason: "imeUnit", text: d.label }); continue; }
    const jalali = /^(1[34]\d\d)\/(\d{1,2})\/(\d{1,2})$/.exec(d.date);
    if (!jalali) { skipped.push({ series: s.slug, reason: "imeDate", text: d.label }); continue; }
    const g = jalaliToGregorian(Number(jalali[1]), Number(jalali[2]), Number(jalali[3]));
    const day = `${g.year}-${String(g.month).padStart(2, "0")}-${String(g.day).padStart(2, "0")}`;

    const above = d.trades.filter((t) => t.aboveBase);
    const used = above.length > 0 ? above : d.trades;
    const perKg = used.reduce((n, t) => n + t.value, 0) / used.reduce((n, t) => n + t.volume, 0);
    const amount = String(Math.round(s.unit === "ton" ? perKg * 1000 : perKg));

    // Dated at noon of the trade day, never in the future and after what that day already has.
    let time = new Date(`${day}T12:00:00+03:30`).getTime();
    const latest = s.latestAt ? new Date(s.latestAt).getTime() : 0;
    const latestDay = latest ? new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Tehran" }).format(latest) : "";
    if (latestDay === day) {
      if (s.latestAmount === amount) { skipped.push({ series: s.slug, reason: "imeSame", text: d.label }); continue; }
      time = Math.max(time, latest + 1000);
    }
    planned.push({ series: s.slug, amount, observedAt: new Date(Math.min(time, now.getTime())).toISOString(), unchanged: amount === s.latestAmount, row: d.row });
  }
  return { planned, skipped };
}
