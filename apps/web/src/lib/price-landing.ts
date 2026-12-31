import type { getTranslations } from "next-intl/server";

/**
 * Search landing pages on the price tables (SEO, owner 2026-12-17). A single filter, alone, is a page of its own:
 * `/prices?market=ime` («قیمت بورس کالا»), `/prices?category=scrap` («قیمت ضایعات»), `/prices/aluminum?market=ime`.
 * Only these exact URLs get their own title, heading and canonical (and a sitemap entry); any other mix of filters keeps
 * the canonical of the plain page, so no endless family of near-duplicate URLs is offered to Google.
 * And «forms»: one product type of one metal, at its own path (`/prices/aluminum/ingot` = «قیمت شمش آلومینیوم»).
 */
export const LANDING_MARKETS = ["ime", "global", "free"] as const;
export const LANDING_CATEGORIES = ["scrap", "raw", "intermediate"] as const;

export type Landing = { kind: "market" | "category"; value: string };

/** The landing a query string stands for, or null when it has no filter, an unknown value, or more than one parameter. */
export function landingOf(query: Record<string, unknown>): Landing | null {
  const keys = Object.keys(query).filter((k) => query[k] !== undefined);
  if (keys.length !== 1) return null;
  const k = keys[0];
  if (k === undefined) return null;
  const v = query[k];
  if (k === "market" && typeof v === "string" && (LANDING_MARKETS as readonly string[]).includes(v)) return { kind: "market", value: v };
  if (k === "category" && typeof v === "string" && (LANDING_CATEGORIES as readonly string[]).includes(v)) return { kind: "category", value: v };
  return null;
}

/** The path with its query, as used for the canonical and the sitemap: `/prices/aluminum?market=ime`. */
export function landingPath(metal: string | undefined, l: Landing): string {
  return `${metal ? `/prices/${metal}` : "/prices"}?${l.kind}=${l.value}`;
}

/** A metal page needs this many visible (unlocked) rows before its filter combination is worth a page of its own. */
export const MIN_METAL_LANDING_ROWS = 3;
/** A world price is one series per metal («قیمت جهانی مس»), so a single visible row is enough for its page. */
export const minLandingRows = (l: Landing) => (l.kind === "market" && l.value === "global" ? 1 : MIN_METAL_LANDING_ROWS);

/** Title, description and heading of a landing, from `seo.landing.*` (the metal's name fills `{metal}`). */
export async function landingText(
  t: Awaited<ReturnType<typeof getTranslations>>,
  l: Landing,
  metalName?: string,
): Promise<{ title: string; description: string; h1: string }> {
  const group = metalName ? (l.kind === "market" ? "metalMarket" : "metalCategory") : l.kind;
  const at = (leaf: string) => t(`landing.${group}.${l.value}.${leaf}`, { metal: metalName ?? "" });
  return { title: at("title"), description: at("description"), h1: at("h1") };
}

/** Product types with a page of their own. `code` is what follows the producer in the IME series slug (`aluminum-ime-<producer>-<code>…`). */
export const PRICE_FORMS = [
  { metal: "aluminum", slug: "ingot", code: "ap" },
  { metal: "aluminum", slug: "billet", code: "ab" },
  { metal: "aluminum", slug: "wire-rod", code: "ar" },
  { metal: "copper", slug: "wire-rod", code: "cr" },
  { metal: "copper", slug: "cathode", code: "oac" },
  { metal: "zinc", slug: "ingot", code: "zi" },
  { metal: "lead", slug: "ingot", code: "lead" },
  { metal: "aluminum", slug: "sheet", name: /^(ورق|sheet|aluminium sheet|aluminum sheet)/i },
  { metal: "aluminum", slug: "profile", name: /^(پروفیل|profile)/i },
  // Scrap is a category, not a product code: the metal's «ضایعات» rows.
  { metal: "aluminum", slug: "scrap", category: "scrap" },
  { metal: "copper", slug: "scrap", category: "scrap" },
  { metal: "iron", slug: "scrap", category: "scrap" },
  { metal: "brass", slug: "scrap", category: "scrap" },
  { metal: "lead", slug: "scrap", category: "scrap" },
  { metal: "cast-iron", slug: "scrap", category: "scrap" },
  // Iron products have no common code, so they are matched by name (Persian or English) and also include the locked open-market rows.
  { metal: "iron", slug: "rebar", name: /(میلگرد|rebar)/i },
  { metal: "iron", slug: "beam", name: /(تیرآهن|\bbeam)/i },
  { metal: "iron", slug: "sheet", name: /^(ورق|sheet)/i },
  { metal: "iron", slug: "angle", name: /^(نبشی|angle)/i },
  { metal: "iron", slug: "channel", name: /^(ناودانی|channel)/i },
  { metal: "iron", slug: "billet", name: /^(شمش|bloom|billet)/i },
  { metal: "iron", slug: "slab", name: /^(تختال|slab)/i },
  { metal: "iron", slug: "sponge-iron", name: /(آهن اسفنجی|sponge iron)/i },
  { metal: "iron", slug: "iron-ore", name: /(سنگ آهن|iron ore|گندله|pellet|کنسانتره|concentrate)/i },
] as const;

export type PriceForm = (typeof PRICE_FORMS)[number];

/** Kinds of scrap with a page of their own (`/prices/<metal>/scrap/<type>`); `product` is the catalog's product slug. */
export const SCRAP_PAGES = [
  { metal: "copper", type: "red-cable", product: "copper-red" },
  { metal: "copper", type: "armature", product: "copper-armature" },
  { metal: "aluminum", type: "soft", product: "aluminum-soft-scrap" },
  { metal: "aluminum", type: "hard", product: "aluminum-dry" },
] as const;

export type ScrapPage = (typeof SCRAP_PAGES)[number];
export const scrapPageOf = (metal: string, type: string): ScrapPage | undefined => SCRAP_PAGES.find((p) => p.metal === metal && p.type === type);
export const scrapPageKey = (p: ScrapPage) => `${p.metal}-${p.type}`;
/** The metal's scrap form narrowed to one product, for the price table of a scrap type page. */
export type ProductForm = { metal: string; slug: "scrap"; product: string };

export const formsOf = (metal: string): PriceForm[] => PRICE_FORMS.filter((f) => f.metal === metal);
export const formOf = (metal: string, slug: string): PriceForm | undefined => PRICE_FORMS.find((f) => f.metal === metal && f.slug === slug);
export const formKey = (f: PriceForm | ProductForm) => `${f.metal}-${f.slug}`;

/** True when a series belongs to the form: by IME product code (same in both languages), by product name or by category. */
export function formMatcher(f: PriceForm | ProductForm): (s: { product: { slug: string; name: string }; category: { slug: string } }) => boolean {
  if ("product" in f) return (s) => s.product.slug === f.product;
  if ("category" in f) return (s) => s.category.slug === f.category;
  if ("name" in f) {
    const re = f.name;
    return (s) => re.test(s.product.name);
  }
  const re = new RegExp(`^${f.metal}-ime-[a-z0-9]+-${f.code}`);
  return (s) => re.test(s.product.slug);
}
