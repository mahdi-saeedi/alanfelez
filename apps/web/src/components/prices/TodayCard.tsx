"use client";

import { useEffect, useState } from "react";
import { formatDate, formatTime, type Locale } from "@alanfelez/ui/format";

const TEHRAN = "Asia/Tehran";

/** The date in the calendar the page's language doesn't use: Gregorian on the Persian page, Jalali on the English one. */
function otherDate(ms: number, locale: Locale): string {
  return new Intl.DateTimeFormat(locale === "fa" ? "en-GB" : "en-u-ca-persian", {
    day: "numeric",
    month: locale === "fa" ? "short" : "long",
    year: "numeric",
    timeZone: TEHRAN,
  }).format(new Date(ms));
}

function weekday(ms: number, locale: Locale): string {
  return new Intl.DateTimeFormat(locale === "fa" ? "fa-IR" : "en-GB", { weekday: "long", timeZone: TEHRAN }).format(new Date(ms));
}

/** Today's dollar price, already formatted by the server (staff type it in admin once a day; no history). */
export type DollarLine = { label: string; price: string; updated: string; source: string };

/**
 * «امروز»: weekday, today's date in both calendars and the time (always Tehran time), and the dollar price. Nobody types the
 * date or time in: the server sends its own clock (`serverNow`), and the card keeps ticking from it. It is measured against the
 * server, not the visitor's device, so a wrong phone clock or time zone can't show a wrong date (the offset is taken once, on load).
 */
export function TodayCard({ serverNow, locale, title, zoneNote, dollar }: { serverNow: string; locale: Locale; title: string; zoneNote: string; dollar?: DollarLine }) {
  const start = Date.parse(serverNow);
  const [now, setNow] = useState(start);
  useEffect(() => {
    const offset = start - Date.now();
    const tick = () => setNow(Date.now() + offset);
    tick();
    const id = setInterval(tick, 15_000);
    return () => clearInterval(id);
  }, [start]);

  const iso = new Date(now).toISOString();
  return (
    <section className="rounded-card border border-border bg-surface p-4 shadow-soft" aria-label={title}>
      <div className="flex items-center justify-between gap-2 text-[11px] text-text-3">
        <h2 className="font-bold">
          {title} · {weekday(now, locale)}
        </h2>
        <span>{zoneNote}</span>
      </div>
      <div className="mt-2 flex items-center justify-between gap-3">
        <div>
          <p className="text-base font-extrabold">{formatDate(iso, locale)}</p>
          <p className="mt-0.5 text-xs text-text-2">
            <span dir="ltr">{otherDate(now, locale)}</span>
          </p>
        </div>
        <p className="rounded-lg bg-bg px-3 py-1.5 text-2xl font-extrabold tabular-nums tracking-wide">{formatTime(iso, locale)}</p>
      </div>
      {dollar && (
        <div className="mt-3 border-t border-border pt-3">
          <p className="text-[11px] text-text-3">{dollar.label}</p>
          <p className="mt-0.5 text-base font-extrabold tabular-nums">{dollar.price}</p>
          <p className="mt-1 text-[10px] leading-4 text-text-3">
            {dollar.source} · {dollar.updated}
          </p>
        </div>
      )}
    </section>
  );
}
