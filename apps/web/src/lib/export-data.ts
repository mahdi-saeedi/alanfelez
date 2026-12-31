import "server-only";
import path from "node:path";
import { readFile } from "node:fs/promises";
import { getTranslations } from "next-intl/server";
import { displayAmount, formatBp, formatDate, formatPriceValue, priceUnitLabel, type Locale } from "@alanfelez/ui/format";
import { getSite } from "./content";
import { getPrices } from "./prices";

/**
 * What the PDF and Excel files of one product group (a box of the prices page, e.g. «لوله برنجی») contain. The rows are the
 * ones the API gives this caller (`/v1/prices`, which already leaves out what the plan does not cover), so an export can
 * never hold more than the member sees on the site. Owner, 2026-12-19: Silver and Gold; every file carries the brand.
 */
export type ExportRow = {
  product: string;
  market: string;
  /** The price in display units (Toman or dollars) as a number, for Excel. */
  amount: number;
  price: string;
  unit: string;
  change: string;
  source: string;
  updated: string;
};

export type ExportData = {
  locale: Locale;
  rtl: boolean;
  title: string;
  subtitle: string;
  rows: ExportRow[];
  generated: string;
  phones: string[];
  email?: string;
  site: string;
  /** Message strings the files use (already in the file's language). */
  t: Record<"sheet" | "colProduct" | "colMarket" | "colPrice" | "colUnit" | "colChange" | "colSource" | "colUpdated" | "note" | "phone" | "none", string> & { page: (n: number, total: number) => string };
  brand: { fa: string; en: string };
};

/** Files read at run time from `public/export-assets` (the Docker image runs from apps/web, so cwd is the same in dev and production). */
export async function exportAsset(name: string): Promise<Buffer> {
  return readFile(path.join(process.cwd(), "public", "export-assets", name));
}

/** The rows of one group (or the world prices) for this caller, or null when there is none among the rows they may see. */
export async function buildExport(locale: Locale, target: { group: number } | { world: true; metal?: string }): Promise<ExportData | null> {
  const all = await getPrices(locale);
  if (!all) return null;
  const world = "world" in target;
  const items = all.items.filter((r) =>
    "group" in target ? r.series.group?.id === target.group : r.series.market.slug === "global" && (!target.metal || r.series.metal.slug === target.metal),
  );
  const first = items[0]?.series;
  if (!first || (!world && !first.group)) return null;
  const t = await getTranslations({ locale, namespace: "export" });
  const site = await getSite(locale);
  const contact = site?.contact ?? {};
  const phones = (contact.phones ?? (contact.phone ? [{ number: contact.phone }] : [])).map((p) => p.number);
  const rows: ExportRow[] = items
    .filter((r) => r.price)
    .map((r) => {
      const p = r.price!;
      const usd = p.currency === "USD";
      return {
        product: r.series.product.name,
        market: r.series.market.name,
        amount: Number(displayAmount(p)),
        price: `${usd ? "$" : ""}${formatPriceValue(p, locale)}`,
        unit: priceUnitLabel(p, locale),
        change: r.change ? formatBp(r.change.bp, locale) : "",
        source: r.source ?? "",
        updated: r.observedAt ? formatDate(r.observedAt, locale, true) : "",
      };
    });
  return {
    locale,
    rtl: locale === "fa",
    title: world ? first.market.name : t("title", { group: first.group!.name }),
    subtitle: world ? ("metal" in target && target.metal ? first.metal.name : t("allMetals")) : `${first.metal.name} · ${first.category.name}`,
    rows,
    generated: t("generated", { time: formatDate(new Date().toISOString(), locale, true) }),
    phones,
    email: contact.email,
    site: "alanfelez.ir",
    t: {
      sheet: t("sheet"), colProduct: t("colProduct"), colMarket: t("colMarket"), colPrice: t("colPrice"), colUnit: t("colUnit"),
      colChange: t("colChange"), colSource: t("colSource"), colUpdated: t("colUpdated"), note: t("note"), phone: t("phone"), none: t("none"),
      page: (n, total) => t("page", { n, total }),
    },
    brand: { fa: "الان‌فلز", en: "Alan Felez" },
  };
}
