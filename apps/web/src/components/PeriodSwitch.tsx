"use client";

import { useState, type ReactNode } from "react";

type Period = "month" | "quarter" | "year";

/**
 * The plans page's 1/3/12-month tabs for the home page (client, 2026-11-04): the three card sets are rendered on the
 * server and this only shows one, so switching needs no reload and doesn't jump the page to the top.
 */
export function PeriodSwitch({ tabs, panes }: { tabs: { period: Period; label: string; save?: string }[]; panes: Record<Period, ReactNode> }) {
  const [period, setPeriod] = useState<Period>("month");
  return (
    <>
      <div role="tablist" aria-label="period" className="mx-auto mt-8 flex w-full max-w-md gap-1 rounded-control border border-border bg-surface p-1 sm:w-fit sm:max-w-none">
        {tabs.map((x) => (
          <button
            key={x.period}
            type="button"
            role="tab"
            aria-selected={x.period === period}
            onClick={() => setPeriod(x.period)}
            className={`relative flex flex-1 flex-col items-center justify-center rounded-lg px-2 py-1.5 text-sm sm:flex-none sm:flex-row sm:px-4 ${x.period === period ? "bg-graphite font-bold text-white" : "text-text-2 hover:bg-surface-2"}`}
          >
            {x.label}
            {x.save && <span className="mt-0.5 whitespace-nowrap rounded-full bg-gold-light/40 px-1.5 text-[10px] font-bold text-gold-dark sm:ms-2 sm:mt-0">{x.save}</span>}
          </button>
        ))}
      </div>
      {tabs.map((x) => (
        <div key={x.period} role="tabpanel" hidden={x.period !== period}>
          {panes[x.period]}
        </div>
      ))}
    </>
  );
}
