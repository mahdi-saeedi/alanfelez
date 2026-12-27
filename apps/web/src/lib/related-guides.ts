/**
 * Articles worth reading next to a product-type price page (SEO internal links, daily routine 2026-12-21): the guide that
 * explains the product or its price, never a price number. Keys are `formKey` («aluminum-ingot»); the titles are in the
 * `prices.guideTitles` messages (the articles' own titles) and the articles are the seed ones of config/seed/reference/66 and 70.
 */
export const RELATED_GUIDES: Record<string, string[]> = {
  "aluminum-ingot": ["ingot-billet-slab-difference", "aluminum-ingot-purity-grades", "aluminum-price-factors", "ime-how-it-works"],
  "aluminum-billet": ["ingot-billet-slab-difference", "aluminum-alloy-series-guide", "aluminum-price-factors"],
  "aluminum-wire-rod": ["aluminum-alloy-series-guide", "aluminum-price-factors"],
  "copper-cathode": ["copper-price-factors", "ime-how-it-works"],
  "copper-wire-rod": ["copper-price-factors"],
  "zinc-ingot": ["zinc-ingot-grades", "ime-how-it-works"],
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
  // The other iron forms (beam, sheet, angle, channel, billet, slab, sponge iron, ore) have no article of their own yet:
  // the general ones that help any price reader.
  "iron-beam": ["how-to-read-metal-price-chart", "dollar-effect-on-metal-prices"],
  "iron-sheet": ["how-to-read-metal-price-chart", "dollar-effect-on-metal-prices"],
  "iron-angle": ["how-to-read-metal-price-chart", "dollar-effect-on-metal-prices"],
  "iron-channel": ["how-to-read-metal-price-chart", "dollar-effect-on-metal-prices"],
  "iron-billet": ["ingot-billet-slab-difference", "ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-slab": ["ingot-billet-slab-difference", "ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-sponge-iron": ["ime-how-it-works", "how-to-read-metal-price-chart"],
  "iron-iron-ore": ["ime-how-it-works", "how-to-read-metal-price-chart"],
};
