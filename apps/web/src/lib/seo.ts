import type { Metadata } from "next";
import { alternatesFor, englishEnabled } from "./site";

/**
 * Page metadata with canonical, hreflang (only when the English site is on) and Open Graph (NFR SEO-1).
 * `noindex` for personal pages (account, checkout); the layout adds noindex everywhere outside production.
 */
/** The default share picture (Telegram/WhatsApp previews), 1200×630, one per language. */
export function shareImage(locale: string) {
  return { url: `/og-${locale === "en" ? "en" : "fa"}.jpg`, width: 1200, height: 630 };
}

/** A description cut at a word to about what search results show; the page itself keeps the whole text. */
function clip(text: string, max = 160) {
  const t = text.replace(/\s+/g, " ").trim();
  if (t.length <= max) return t;
  const cut = t.slice(0, max);
  return `${cut.slice(0, cut.lastIndexOf(" ")).replace(/[،؛,;:.\-–]+$/, "")}…`;
}

export async function seo(locale: string, path: string, m: { title?: string; absoluteTitle?: boolean; description?: string; noindex?: boolean; type?: "website" | "article" }): Promise<Metadata> {
  const description = m.description ? clip(m.description) : undefined;
  const alternates = alternatesFor(locale, path, await englishEnabled());
  return {
    // absoluteTitle: the whole title as given, without the layout's " | الان‌فلز" (the home page names the brand itself).
    // A long title drops the « | brand» suffix: Google shows about 60 characters and would cut the title itself.
    ...(m.title ? { title: m.absoluteTitle || m.title.length > 48 ? { absolute: m.title } : m.title } : {}),
    ...(description ? { description } : {}),
    alternates,
    // A page's openGraph replaces the layout's as a whole, so the share picture is repeated here (pages may override it).
    openGraph: { ...(m.title ? { title: m.title } : {}), ...(description ? { description } : {}), url: alternates.canonical, type: m.type ?? "website", images: [shareImage(locale)],
      // Name and language of the site for link previews (Telegram, Bale, Eitaa, WhatsApp) and search engines.
      siteName: locale === "en" ? "Alan Felez" : "الان‌فلز", locale: locale === "en" ? "en_US" : "fa_IR" },
    ...(m.noindex ? { robots: { index: false, follow: false } } : {}),
  };
}
