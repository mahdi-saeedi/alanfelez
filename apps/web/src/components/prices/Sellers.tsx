"use client";

import { useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import { formatPriceValue, withVat, type Locale, type PriceDisplay } from "@alanfelez/ui/format";

type Row = Schemas["PriceRow"];

/** Market («بازار») rows open their sellers when clicked, and reach the chart by its own button (owner, 2026-12-27). */
// A base series is also shown to the free plan, which gets no sellers: there the row only has a list when one was sent.
export const hasSellerList = (row: Row) => row.series.market.slug === "free" && (!row.series.isBase || !!row.offers?.length);

/** The open/closed state of one row's seller list. */
export function useSellersOpen() {
  const [open, setOpen] = useState(false);
  return { open, toggle: () => setOpen((v) => !v) };
}

/** Who the price is from: the first seller's name, else the market as before. */
export const sourceOf = (row: Row) => row.offers?.[0]?.name ?? row.source ?? row.series.market.name;

const phoneDigits = (phone: string, locale: Locale) => (locale === "fa" ? phone.replace(/\d/g, (d) => "۰۱۲۳۴۵۶۷۸۹"[Number(d)]!) : phone);

/**
 * Up to five sellers of a market price, best first as the API sends them: name, phone (tap to call) and price. The API
 * only sends them with a price the reader's plan includes.
 */
export function SellerList({ row, vat, display }: { row: Row; vat: boolean; display: PriceDisplay }) {
  const locale = useLocale() as Locale;
  const t = useTranslations("prices.sellers");
  const offers = row.offers ?? [];
  if (offers.length === 0) return <p className="px-4 py-3 text-xs text-text-3">{t("none")}</p>;
  return (
    <div className="bg-gold/5 px-3 py-2 sm:px-4">
      <p className="mb-1 text-xs font-bold text-text-2">{t("title")}</p>
      <ol className="divide-y divide-border rounded-lg border border-gold/40 bg-surface">
        {offers.map((o, i) => (
          <li key={`${o.name}-${o.phone}-${i}`} className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 px-3 py-2 text-sm">
            <span className="flex min-w-0 items-center gap-2 font-semibold">
              <span aria-hidden className="grid h-5 w-5 shrink-0 place-items-center rounded-full bg-gold/20 text-[11px] font-bold">{(i + 1).toLocaleString(locale === "fa" ? "fa-IR" : "en-US")}</span>
              <span className="min-w-0 break-words">{o.name}</span>
            </span>
            <a href={`tel:${o.phone}`} className="font-bold text-info hover:underline" aria-label={t("call", { name: o.name })}>
              <bdi dir="ltr">{phoneDigits(o.phone, locale)}</bdi>
            </a>
            <span className="font-extrabold tabular-nums">
              {formatPriceValue({ amount: vat ? withVat(o.amount, row.series.currency) : o.amount, currency: row.series.currency, unit: row.series.unit } as never, locale, display)}
            </span>
          </li>
        ))}
      </ol>
    </div>
  );
}
