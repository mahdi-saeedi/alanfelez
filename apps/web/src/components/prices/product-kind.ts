// What a product looks like, for its icon (client, 2026-12-02: a simple line icon per product, like the steel shop's).
// A plain module (server and client components import it). The kind comes from the product's name (fa or en) and slug:
// the first rule that matches wins, so the specific shapes (rebar, beam, billet) come before the general ones (scrap).
// Nothing matched = the caller falls back to the metal's ingot.
export type ProductKind =
  | "world" | "battery" | "rail" | "pellet" | "sponge" | "slab" | "billet" | "beam" | "angle" | "channel" | "rebar"
  | "flat" | "coil" | "pipe" | "profile" | "cathode" | "wire" | "powder" | "ore" | "turnings" | "radiator" | "fitting"
  | "wheel" | "ingot" | "can" | "scrap"
  | "millpowder" | "billetwire" | "softmix" | "dishes" | "profilebranch" | "softwarf" | "drywarf" | "pistonhead" | "drymix" | "concentrate" | "meltcopper" | "telecom" | "armature" | "cement" | "shaft" | "whitebrass"
  | "sheets" | "rocks" | "slagpour" | "soilheap" | "leadsoft" | "leaddry" | "motobattery" | "clippings" | "yellowbrass" | "ciswarf" | "nihard" | "bloom" | "plainrod" | "heavyiron" | "woolswarf" | "chipswarf" | "window" | "lightiron" | "brassmix" | "ciSmall" | "ciLarge" | "ductSmall" | "ductLarge" | "special" | "superspecial" | "galv" | "alloyiron" | "oilsheet" | "tinplate";

const RULES: [ProductKind, RegExp][] = [
  ["world", /قیمت جهانی|world price/],
  ["pistonhead", /پیستون|piston/],
  ["drywarf", /سوفاله آلومینیوم خشک|hard aluminum turnings|dry aluminum turnings/],
  ["softwarf", /سوفاله آلومینیوم نرم|soft aluminum turnings|سوفاله برنج|brass turnings/],
  ["can", /قوطی رانی|\bcans?\b|\bubc\b|\bbeverage/],
  ["billetwire", /بیلت و مفتول|billet and wire/],
  ["profilebranch", /پروفیل و شاخه|profile \(extrusion\)|profile and branch/],
  ["dishes", /ظرفی|utensil/],
  ["drymix", /آلومینیوم خشک|hard aluminum scrap|mixed hard/],
  ["softmix", /آلومینیوم نرم|soft aluminum scrap|mixed soft/],
  ["motobattery", /باتری موتوری|motorcycle batter/],
  ["nihard", /نایهارد|ni-?hard/],
  ["ductSmall", /داکتیل چدن ریز|small ductile/],
  ["ductLarge", /داکتیل چدن درشت|large ductile/],
  ["ciSmall", /چدن ریز|small cast iron/],
  ["ciLarge", /چدن درشت|large cast iron/],
  ["ciswarf", /سوفاله چدن|cast iron turnings/],
  ["slagpour", /سرباره|\bslag\b/],
  ["soilheap", /خاک روی|calamine|zinc ore/],
  ["leadsoft", /ضایعات سرب نرم|soft lead/],
  ["leaddry", /ضایعات سرب خشک|hard lead/],
  ["clippings", /دم قیچی|brass clippings/],
  ["yellowbrass", /برنج زرد|yellow brass/],
  ["brassmix", /برنج درهم|mixed brass/],
  ["superspecial", /سوپر ویژه|super special/],
  ["special", /آهن ویژه|^special scrap/],
  ["heavyiron", /آهن سنگین|heavy scrap/],
  ["lightiron", /آهن سبک|light scrap/],
  ["alloyiron", /^آهن آلیاژی|alloy scrap/],
  ["galv", /گالوانیزه|new galvanized/],
  ["oilsheet", /روغنی|\boily/],
  ["tinplate", /حلب|tinplate/],
  ["woolswarf", /پوشالی|loose turnings/],
  ["chipswarf", /ناخنی|chip turnings/],
  ["plainrod", /میلگرد ساده|بدون آج|plain (rebar|bar)/],
  ["bloom", /بلوم|\bbloom/],
  ["window", /درب و پنجره|doors? and windows?/],
  ["rocks", /کلوخه|\blumps?\b/],
  ["millpowder", /مس آسیابی|milled copper/],
  ["meltcopper", /مس ذوبی|melted copper/],
  ["telecom", /مس مخابراتی|telecom copper/],
  ["armature", /مس آرمیچری|armature/],
  ["cement", /سمانته|\bcement/],
  ["shaft", /شفت|\bshaft/],
  ["whitebrass", /برنج سفید|white brass/],
  ["concentrate", /کنسانتره|\bconcentrates?\b/],
  ["battery", /باتری|batter(y|ies)/],
  ["rail", /ریل|\brail/],
  ["pellet", /گندله|pellet/],
  ["sponge", /اسفنجی|sponge|\bdri\b/],
  ["slab", /تختال|\bslab/],
  ["billet", /بیلت|\bbillet/],
  ["beam", /تیرآهن|تیر آهن|\bi-?beam|\bbeam/],
  ["angle", /نبشی|\bangle/],
  ["channel", /ناودانی|\bchannel/],
  ["rebar", /میلگرد|سبد|کلاف|\brebar|\bbars?\b|ribbed|\bgirder/],
  ["flat", /تسمه|\bflat bars?|\bstrips?\b/],
  ["sheets", /ورق|\bsheets?\b|\bplates?\b/],
  ["coil", /\bcoils?\b|\bstrip|tin plate|فویل|\bfoil/],
  ["pipe", /لوله|\bpipes?\b|\btubes?\b|\btubing/],
  ["profile", /قوطی|پروفیل|\bprofiles?\b|\bsections?\b|\bsquare|\bframe/],
  ["cathode", /کاتد|\bcathode/],
  ["wire", /مفتول|سیم|\bwires?\b|\brods?\b|\bcables?\b|کابل|شاخه|\bbranch/],
  ["powder", /اکسید|هیدروکسید|\boxide|\bhydroxide|\bpowder|\balumina|آلومینا|پودر|\bdust|فلوراید|fluoride|کنسانتره|\bconcentrates?\b|سمانته|\bcement/],
  ["ore", /\bdross|\bore\b|\bskim|سنگ|بوکسیت|bauxite/],
  ["turnings", /سوفاله|تراشه|\bturnings?|\bshavings?|\bchips?\b|\bswarf|براده/],
  ["radiator", /رادیات|\bradiator/],
  ["fitting", /شیرآلات|اتصالات|\bvalves?|\bfittings?|\btaps?\b/],
  ["wheel", /چرخ|رینگ|\bwheels?\b|\brims?\b|\bpiston|پیستون/],
  ["ingot", /شمش|\bingots?|\bpig\b|\bblocks?\b|نیمکره|\bhemisphere/],
  ["can", /قوطی رانی|رانی|\bcans?\b|\bubc\b|\bbeverage/],
  ["scrap", /ضایعات|\bscrap|\bwaste|درهم|\bmixed|\bheavy|\blight|سنگین|سبک|خرده|\bclipping|\bcutting|دم قیچی|\bmill|\bengine|موتور|\bsolid|\bsoft|\bhard|نرم|خشک|ویژه|آلیاژی|گالوانیزه|\bgalvanized|\bspecial|\balloy scrap|شفت/],
];

/** The kind of a product from its (localized) name and slug, or undefined when no rule fits. */
export function productKind(name: string, slug = ""): ProductKind | undefined {
  const n = `${name} ${slug}`.toLowerCase();
  const hit = RULES.find(([, rx]) => rx.test(n));
  // A metal's own world-price row has «scrap» only in its slug: it keeps the metal's ingot.
  if (hit?.[0] === "scrap" && !hit[1].test(name.toLowerCase())) return undefined;
  return hit?.[0];
}
