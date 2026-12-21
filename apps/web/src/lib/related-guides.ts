/**
 * Articles worth reading next to a product-type price page (SEO internal links, daily routine 2026-12-21): the guide that
 * explains the product or its price, never a price number. Keys are `formKey` («aluminum-ingot»); the titles are in the
 * `prices.guideTitles` messages (the articles' own titles) and the articles are the seed ones of config/seed/reference/66.
 */
export const RELATED_GUIDES: Record<string, string[]> = {
  "aluminum-ingot": ["aluminum-ingot-purity-grades", "aluminum-price-factors", "ime-how-it-works"],
  "aluminum-billet": ["aluminum-alloy-series-guide", "aluminum-price-factors"],
  "aluminum-wire-rod": ["aluminum-alloy-series-guide", "aluminum-price-factors"],
  "copper-cathode": ["copper-price-factors", "ime-how-it-works"],
  "copper-wire-rod": ["copper-price-factors"],
  "zinc-ingot": ["zinc-ingot-grades", "ime-how-it-works"],
  "lead-ingot": ["lead-uses-and-safety"],
  "iron-rebar": ["rebar-types-iran", "ime-how-it-works"],
};
