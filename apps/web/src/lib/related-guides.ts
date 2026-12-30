/**
 * Articles worth reading next to a product-type price page (SEO internal links, daily routine 2026-12-21): the guide that
 * explains the product or its price, never a price number. Keys are `formKey` («aluminum-ingot»); the titles are in the
 * `prices.guideTitles` messages (the articles' own titles) and the articles are the seed ones of config/seed/reference/66, 68 and 70. A form's first article also links
 * back to the form's price page.
 */
export const RELATED_GUIDES: Record<string, string[]> = {
  "aluminum-ingot": ["ingot-billet-slab-difference", "aluminum-ingot-purity-grades", "aluminum-price-factors", "ime-how-it-works"],
  "aluminum-billet": ["ingot-billet-slab-difference", "aluminum-alloy-series-guide", "aluminum-price-factors"],
  "aluminum-wire-rod": ["aluminum-alloy-series-guide", "aluminum-price-factors"],
  "copper-cathode": ["copper-price-factors", "ime-how-it-works"],
  "copper-wire-rod": ["copper-price-factors"],
  "zinc-ingot": ["zinc-ingot-grades", "ime-how-it-works", "zinc-scrap-types"],
  "lead-ingot": ["lead-uses-and-safety"],
  "aluminum-sheet": ["aluminum-sheet-types-guide", "aluminum-alloy-series-guide"],
  "aluminum-profile": ["aluminum-alloy-series-guide", "aluminum-price-factors"],
  "aluminum-scrap": ["soft-vs-hard-aluminum-scrap", "how-scrap-price-is-calculated", "aluminum-dross-chips-guide"],
  "copper-scrap": ["copper-scrap-types", "how-scrap-price-is-calculated"],
  "iron-scrap": ["iron-scrap-types", "how-scrap-price-is-calculated"],
  "brass-scrap": ["brass-scrap-types", "how-scrap-price-is-calculated"],
  "lead-scrap": ["lead-battery-scrap-recycling", "how-scrap-price-is-calculated"],
  "cast-iron-scrap": ["cast-iron-scrap-types", "how-scrap-price-is-calculated"],
  "iron-rebar": ["rebar-types-iran", "ime-how-it-works"],
  "iron-beam": ["iron-beam-angle-channel-guide", "how-to-read-metal-price-chart"],
  "iron-angle": ["iron-beam-angle-channel-guide", "how-to-read-metal-price-chart"],
  "iron-channel": ["iron-beam-angle-channel-guide", "how-to-read-metal-price-chart"],
  "iron-sheet": ["steel-sheet-hot-cold-galvanized", "dollar-effect-on-metal-prices"],
  // The other iron forms (billet, slab, sponge iron, ore) share general articles.
  "iron-billet": ["ingot-billet-slab-difference", "ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-slab": ["ingot-billet-slab-difference", "ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-sponge-iron": ["ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-iron-ore": ["ime-how-it-works", "how-to-read-metal-price-chart"],
};

/** The product types this article is the first guide of, for the article's links back to their price pages. */
export const formsExplainedBy = (slug: string): string[] => Object.keys(RELATED_GUIDES).filter((k) => RELATED_GUIDES[k]![0] === slug && !k.endsWith("-scrap"));
