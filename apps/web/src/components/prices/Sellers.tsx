"use client";

import { useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import type { Schemas } from "@alanfelez/api-client";
import { formatPriceValue, withVat, type Locale, type PriceDisplay } from "@alanfelez/ui/format";

type Row = Schemas["PriceRow"];

const COLUMNS = "grid-cols-[minmax(0,1fr)_auto] items-center gap-x-3 sm:grid-cols-[minmax(0,1fr)_10rem_7rem]";

/**
 * A market («بازار») row with sellers opens them when clicked and reaches the chart by its own button (owner, 2026-12-27).
 * A row without sellers (none entered yet, or a plan that doesn't get them) opens the chart as every other row does.
 */
export const hasSellerList = (row: Row) => row.series.market.slug === "free" && !!row.offers?.length;

/** «سایر فروشندگان» with its arrow, under a product's name. */
export function MoreSellers({ open }: { open: boolean }) {
  const t = useTranslations("prices.sellers");
  return (
    <span className="flex items-center gap-1 text-xs font-bold text-info">
      {t("more")}
      <svg aria-hidden viewBox="0 0 16 16" className={`h-3 w-3 transition-transform ${open ? "rotate-180" : ""}`} fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round">
        <path d="M3.5 6l4.5 4.5L12.5 6" />
      </svg>
    </span>
  );
}

/** The open/closed state of one row's seller list. */
export function useSellersOpen() {
  const [open, setOpen] = useState(false);
  return { open, toggle: () => setOpen((v) => !v) };
}

/** Who the price is from: the first seller's name, else the market as before. */
export const sourceOf = (row: Row) => row.offers?.[0]?.name ?? row.source ?? row.series.market.name;

const phoneDigits = (phone: string, locale: Locale) => (locale === "fa" ? phone.replace(/\d/g, (d) => "۰۱۲۳۴۵۶۷۸۹"[Number(d)]!) : phone);

/** How many sellers show before «show all». */
const FIRST = 5;

/**
 * The sellers of a market price, best first as the API sends them: name, phone (tap to call) and price. The API
 * only sends them with a price the reader's plan includes.
 */
export function SellerList({ row, vat, display }: { row: Row; vat: boolean; display: PriceDisplay }) {
  const locale = useLocale() as Locale;
  const t = useTranslations("prices.sellers");
  const [all, setAll] = useState(false);
  const offers = row.offers ?? [];
  const shown = all ? offers : offers.slice(0, FIRST);
  const number = (n: number) => n.toLocaleString(locale === "fa" ? "fa-IR" : "en-US");
  return (
    <div className="bg-gold/5 px-3 py-2 sm:px-4">
      <p className="mb-1 text-xs font-bold text-text-2">{t("title")}</p>
      {/* Fixed columns, so names, phone numbers and prices each line up under one another (owner, 2026-12-27). */}
      <div className="overflow-hidden rounded-lg border border-gold/40 bg-surface">
        <div aria-hidden className={`hidden border-b border-gold/40 bg-gold/10 px-3 py-1.5 text-xs font-bold text-text-2 sm:grid ${COLUMNS}`}>
          <span className="ps-7">{t("name")}</span>
          <span className="text-center">{t("phone")}</span>
          <span className="text-end">{t("price")}</span>
        </div>
        <ol className="divide-y divide-border">
          {shown.map((o, i) => (
            <li key={`${o.name}-${o.phone}-${i}`} className={`grid gap-y-1 px-3 py-2 text-sm ${COLUMNS}`}>
              <span className="flex min-w-0 items-center gap-2 font-semibold">
                <span aria-hidden className="grid h-5 w-5 shrink-0 place-items-center rounded-full bg-gold/20 text-[11px] font-bold">{number(i + 1)}</span>
                <span className="min-w-0 break-words">{o.name}</span>
              </span>
              {/* On phones the number sits on a second line under the name, and the price stays beside the name. */}
              <a href={`tel:${o.phone}`} className="order-last col-span-2 justify-self-start ps-7 font-bold tabular-nums text-info hover:underline sm:order-none sm:col-span-1 sm:justify-self-center sm:ps-0" aria-label={t("call", { name: o.name })}>
                <bdi dir="ltr">{phoneDigits(o.phone, locale)}</bdi>
              </a>
              <span className="text-end font-extrabold tabular-nums">
                {formatPriceValue({ amount: vat ? withVat(o.amount, row.series.currency) : o.amount, currency: row.series.currency, unit: row.series.unit } as never, locale, display)}
              </span>
            </li>
          ))}
        </ol>
        {offers.length > FIRST && (
          <button type="button" aria-expanded={all} onClick={(e) => { e.stopPropagation(); setAll((v) => !v); }} className="w-full border-t border-border px-3 py-2 text-xs font-bold text-info hover:bg-gold/10">
            {all ? t("less") : t("all", { count: number(offers.length) })}
          </button>
        )}
      </div>
    </div>
  );
}
