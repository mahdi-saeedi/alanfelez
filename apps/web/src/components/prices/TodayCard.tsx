"use client";

import { useEffect, useState } from "react";
import { formatDate, formatTime, type Locale } from "@alanfelez/ui/format";

const TEHRAN = "Asia/Tehran";

/** The date in the calendar the page's language doesn't use: Gregorian on the Persian page ("6 Dec 2026"), Jalali on the English one ("15 Azar 1405"). */
function otherDate(ms: number, locale: Locale): string {
  const parts = new Intl.DateTimeFormat(locale === "fa" ? "en-GB" : "en-u-ca-persian", {
    day: "numeric",
    month: locale === "fa" ? "short" : "long",
    year: "numeric",
    timeZone: TEHRAN,
  }).formatToParts(new Date(ms));
  const get = (type: string) => parts.find((p) => p.type === type)?.value ?? "";
  // Built by hand so the English Jalali date has no era suffix ("AP") and always reads day month year.
  return `${get("day")} ${get("month")} ${get("year")}`;
}

/**
 * «امروز»: today's date in both calendars and the time, always Tehran time. Nobody types these in: the server sends its own
 * clock (`serverNow`), and the card keeps ticking from it. It is measured against the server, not the visitor's device, so a wrong
 * phone clock or time zone can't show a wrong date (the offset is taken once, on load).
 */
export function TodayCard({ serverNow, locale, title, zoneNote }: { serverNow: string; locale: Locale; title: string; zoneNote: string }) {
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
      <h2 className="mb-2 text-xs font-bold text-text-3">{title}</h2>
      <p className="text-base font-extrabold">{formatDate(iso, locale)}</p>
      <p className="mt-0.5 text-sm text-text-2">
        <span dir="ltr">{otherDate(now, locale)}</span>
      </p>
      <p className="mt-2 text-sm font-bold tabular-nums">{formatTime(iso, locale)}</p>
      <p className="mt-0.5 text-[11px] text-text-3">{zoneNote}</p>
    </section>
  );
}
