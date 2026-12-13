"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { formatBp, formatDate, formatTime, type Locale } from "@alanfelez/ui/format";
import { niceTicks, type ChartPoint } from "./AreaChart";

/** One line of the comparison: its name, color and points (values in the shown price unit). */
export type CompareLine = { key: string; name: string; color: string; points: ChartPoint[] };
/** Set when every line has the same unit (all dollars per ton, or all Toman per kg): then the real price can be drawn. */
export type CompareUnit = { label: string; usd: boolean };
export type CompareTexts = { price: string; pct: string; notePrice: string; notePct: string };

const DEFAULT_W = 800;
const NARROW = 520;

/**
 * Comparison chart (client, 2026-10-28): up to four series on one chart as the % change from the start of the range,
 * so a $9,800 copper and a $2,900 zinc read side by side; a higher line rose more. Owner 2026-12-13: when every line has the
 * same unit the chart draws the real PRICE by default, with a switch to the % change (different units can only be %). Same look and behaviour as
 * AreaChart: real pixel size, time left → right, a crosshair with every series' change and price under the pointer.
 */
export function CompareChart({ lines, locale, intraday, unit, texts }: { lines: CompareLine[]; locale: Locale; intraday: boolean; unit: CompareUnit | null; texts: CompareTexts }) {
  const box = useRef<HTMLDivElement>(null);
  const [w, setW] = useState(DEFAULT_W);
  const [hoverT, setHoverT] = useState<number | null>(null);
  const [mode, setMode] = useState<"price" | "pct">("price");
  const priceMode = unit !== null && mode === "price";

  useEffect(() => {
    const el = box.current;
    if (!el) return;
    const ro = new ResizeObserver(([e]) => e && setW(Math.max(240, Math.round(e.contentRect.width))));
    ro.observe(el);
    return () => ro.disconnect();
  }, []);

  const narrow = w < NARROW;
  const H = narrow ? Math.round(w * 0.8) : Math.round(Math.min(360, Math.max(280, w * 0.38)));
  const PAD = { top: 18, right: narrow ? 10 : 16, bottom: 28, left: priceMode ? (narrow ? 66 : 80) : narrow ? 44 : 56 };

  // Each line as % change (in basis points) from its first point.
  const pct = useMemo(
    () =>
      lines
        .filter((l) => l.points.length > 1 && l.points[0]!.v !== 0)
        .map((l) => ({ ...l, bps: l.points.map((p) => ({ t: Date.parse(p.t), bp: ((p.v - l.points[0]!.v) / l.points[0]!.v) * 10_000, v: p.v, y: priceMode ? p.v : ((p.v - l.points[0]!.v) / l.points[0]!.v) * 10_000 })) })),
    [lines, priceMode],
  );

  const geo = useMemo(() => {
    if (pct.length === 0) return null;
    const all = pct.flatMap((l) => l.bps);
    const t0 = Math.min(...all.map((p) => p.t));
    const t1 = Math.max(...all.map((p) => p.t));
    const ticks = priceMode
      ? niceTicks(Math.min(...all.map((p) => p.y)), Math.max(...all.map((p) => p.y)), narrow ? 4 : 6)
      : niceTicks(Math.min(0, ...all.map((p) => p.bp)), Math.max(0, ...all.map((p) => p.bp)), narrow ? 4 : 6);
    const lo = ticks[0]!;
    const hi = ticks[ticks.length - 1]!;
    const x = (t: number) => PAD.left + ((t - t0) / (t1 - t0 || 1)) * (w - PAD.left - PAD.right);
    const y = (v: number) => PAD.top + (1 - (v - lo) / (hi - lo || 1)) * (H - PAD.top - PAD.bottom);
    const paths = pct.map((l) => ({ ...l, d: l.bps.map((p, i) => `${i ? "L" : "M"}${x(p.t).toFixed(1)},${y(p.y).toFixed(1)}`).join(" ") }));
    return { x, y, ticks, t0, t1, paths };
  }, [pct, w, H, narrow, priceMode, PAD.left, PAD.right, PAD.top, PAD.bottom]);

  if (!geo) return null;
  // A Persian date is isolated as right-to-left inside the left → right chart, so the day stays before the month.
  const label = (t: number) => {
    const text = intraday ? formatTime(new Date(t).toISOString(), locale) : formatDate(new Date(t).toISOString(), locale);
    return locale === "fa" ? `⁧${text}⁩` : text;
  };
  const nf = new Intl.NumberFormat(locale === "fa" ? "fa-IR" : "en-US", { maximumFractionDigits: 0 });
  const axis = (v: number) => (priceMode ? `${unit!.usd ? "$" : ""}${nf.format(v)}` : `${v > 0 ? "+" : ""}${nf.format(v / 100)}%`);
  const money = (v: number) => `${unit?.usd ? "$" : ""}${nf.format(v)}`;

  function pick(clientX: number) {
    const r = box.current?.getBoundingClientRect();
    if (!r || !geo) return;
    const t = geo.t0 + ((clientX - r.left - PAD.left) / (w - PAD.left - PAD.right)) * (geo.t1 - geo.t0);
    setHoverT(Math.min(geo.t1, Math.max(geo.t0, t)));
  }
  // At the pointer: each line's nearest point.
  const at = hoverT === null ? null : geo.paths.map((l) => ({ l, p: l.bps.reduce((a, b) => (Math.abs(b.t - hoverT) < Math.abs(a.t - hoverT) ? b : a)) }));
  const hx = hoverT === null ? 0 : geo.x(hoverT);
  const tipLeft = hx < w / 2;

  return (
    <div>
      {unit && (
        <div className="mb-3 flex flex-wrap items-center gap-2" dir={locale === "fa" ? "rtl" : "ltr"}>
          {(["price", "pct"] as const).map((m) => (
            <button
              key={m}
              type="button"
              onClick={() => setMode(m)}
              aria-pressed={mode === m}
              className={`rounded-full border px-3 py-1 text-xs font-bold ${mode === m ? "border-graphite bg-graphite text-white" : "border-border bg-surface text-text-2 hover:border-gold"}`}
            >
              {m === "price" ? texts.price : texts.pct}
            </button>
          ))}
          {priceMode && <span className="text-xs text-text-3" dir="ltr">{unit.label}</span>}
        </div>
      )}
    <div ref={box} className="relative" dir="ltr">
      <svg
        viewBox={`0 0 ${w} ${H}`}
        className="block h-auto w-full touch-pan-y select-none"
        onPointerMove={(e) => pick(e.clientX)}
        onPointerDown={(e) => pick(e.clientX)}
        onPointerLeave={() => setHoverT(null)}
        role="img"
      >
        {geo.ticks.map((bp) => (
          <g key={bp}>
            <line x1={PAD.left} x2={w - PAD.right} y1={geo.y(bp)} y2={geo.y(bp)} className={!priceMode && bp === 0 ? "stroke-border-strong" : "stroke-border"} strokeDasharray={!priceMode && bp === 0 ? undefined : "3 4"} />
            <text x={PAD.left - 8} y={geo.y(bp) + 4} textAnchor="end" className="fill-text-3 text-[11px] tabular-nums sm:text-xs">{axis(bp)}</text>
          </g>
        ))}
        {(narrow ? [geo.t0, geo.t1] : [geo.t0, (geo.t0 + geo.t1) / 2, geo.t1]).map((t, k, arr) => (
          <text key={k} x={geo.x(t)} y={H - 8} textAnchor={k === 0 ? "start" : k === arr.length - 1 ? "end" : "middle"} className="fill-text-3 text-[11px] sm:text-xs">
            {label(t)}
          </text>
        ))}
        {geo.paths.map((l) => {
          const last = l.bps[l.bps.length - 1]!;
          return (
            <g key={l.key}>
              <path d={l.d} pathLength={2000} strokeDasharray="2000" className="animate-draw fill-none" stroke={l.color} strokeWidth="2.4" strokeLinejoin="round" strokeLinecap="round" />
              <circle cx={geo.x(last.t)} cy={geo.y(last.y)} r="4" fill={l.color} stroke="white" strokeWidth="2" />
            </g>
          );
        })}
        {at && (
          <g>
            <line x1={hx} x2={hx} y1={PAD.top} y2={H - PAD.bottom} className="stroke-border-strong" />
            {at.map(({ l, p }) => <circle key={l.key} cx={geo.x(p.t)} cy={geo.y(p.y)} r="4.5" fill={l.color} stroke="white" strokeWidth="2" />)}
          </g>
        )}
      </svg>
      {at && (
        <div
          className="pointer-events-none absolute top-1 min-w-40 rounded-lg bg-graphite px-3 py-2 text-xs text-white shadow-card"
          style={tipLeft ? { left: hx + 12 } : { right: w - hx + 12 }}
          dir={locale === "fa" ? "rtl" : "ltr"}
        >
          <div className="mb-1 text-silver-light">{formatDate(new Date(hoverT!).toISOString(), locale, intraday)}</div>
          {at.map(({ l, p }) => (
            <div key={l.key} className="flex items-center justify-between gap-3">
              <span className="flex items-center gap-1.5"><i className="inline-block h-2 w-2 rounded-full" style={{ background: l.color }} />{l.name}</span>
              <b className="tabular-nums" dir="ltr">{priceMode ? `${money(p.v)} (${formatBp(Math.round(p.bp), locale)})` : formatBp(Math.round(p.bp), locale)}</b>
            </div>
          ))}
        </div>
      )}
    </div>
    <p className="mt-3 text-xs text-text-3" dir={locale === "fa" ? "rtl" : "ltr"}>{priceMode ? texts.notePrice : texts.notePct}</p>
    </div>
  );
}
