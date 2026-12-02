// What a product looks like, for its icon (client, 2026-12-02: a simple line icon per product, like the steel shop's).
// A plain module (server and client components import it). The kind comes from the product's name (fa or en) and slug:
// the first rule that matches wins, so the specific shapes (rebar, beam, billet) come before the general ones (scrap).
// Nothing matched = the caller falls back to the metal's ingot.
export type ProductKind =
  | "world" | "battery" | "rail" | "pellet" | "sponge" | "slab" | "billet" | "beam" | "angle" | "channel" | "rebar"
  | "flat" | "coil" | "pipe" | "profile" | "cathode" | "wire" | "powder" | "ore" | "turnings" | "radiator" | "fitting"
  | "wheel" | "ingot" | "can" | "scrap"
  | "billetwire" | "softmix" | "dishes" | "profilebranch" | "softwarf" | "drywarf" | "pistonhead" | "drymix" | "concentrate" | "meltcopper" | "telecom" | "armature" | "cement" | "shaft" | "whitebrass";

const RULES: [ProductKind, RegExp][] = [
  ["world", /قیمت جهانی|world price/],
  ["pistonhead", /پیستون|piston/],
  ["drywarf", /سوفاله آلومینیوم خشک|hard aluminum turnings|dry aluminum turnings/],
  ["softwarf", /سوفاله آلومینیوم نرم|soft aluminum turnings/],
  ["can", /قوطی رانی|\bcans?\b|\bubc\b|\bbeverage/],
  ["billetwire", /بیلت و مفتول|billet and wire/],
  ["profilebranch", /پروفیل و شاخه|profile \(extrusion\)|profile and branch/],
  ["dishes", /ظرفی|utensil/],
  ["drymix", /آلومینیوم خشک|hard aluminum scrap|mixed hard/],
  ["softmix", /آلومینیوم نرم|soft aluminum scrap|mixed soft/],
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
  ["billet", /بیلت|بلوم|\bbillet|\bbloom/],
  ["beam", /تیرآهن|تیر آهن|\bi-?beam|\bbeam/],
  ["angle", /نبشی|\bangle/],
  ["channel", /ناودانی|\bchannel/],
  ["rebar", /میلگرد|سبد|کلاف|\brebar|\bbars?\b|ribbed|\bgirder/],
  ["flat", /تسمه|\bflat bars?|\bstrips?\b/],
  ["coil", /ورق|\bsheets?\b|\bplates?\b|\bcoils?\b|\bstrip|حلب|tin plate|فویل|\bfoil/],
  ["pipe", /لوله|\bpipes?\b|\btubes?\b|\btubing/],
  ["profile", /قوطی|پروفیل|\bprofiles?\b|\bsections?\b|\bsquare|پنجره|\bwindow|\bframe|درب/],
  ["cathode", /کاتد|\bcathode/],
  ["wire", /مفتول|سیم|\bwires?\b|\brods?\b|\bcables?\b|کابل|شاخه|\bbranch/],
  ["powder", /اکسید|هیدروکسید|\boxide|\bhydroxide|\bpowder|\balumina|آلومینا|پودر|\bdust|فلوراید|fluoride|کنسانتره|\bconcentrates?\b|سمانته|\bcement/],
  ["ore", /سرباره|\bslag|\bdross|خاک|\bore\b|\bskim|سنگ|کلوخه|بوکسیت|bauxite|\blump/],
  ["turnings", /سوفاله|تراشه|\bturnings?|\bshavings?|\bchips?\b|\bswarf|براده/],
  ["radiator", /رادیات|\bradiator/],
  ["fitting", /شیرآلات|اتصالات|\bvalves?|\bfittings?|\btaps?\b/],
  ["wheel", /چرخ|رینگ|\bwheels?\b|\brims?\b|\bpiston|پیستون/],
  ["ingot", /شمش|\bingots?|\bpig\b|\bblocks?\b|نیمکره|\bhemisphere/],
  ["can", /قوطی رانی|رانی|\bcans?\b|\bubc\b|\bbeverage/],
  ["scrap", /ضایعات|\bscrap|\bwaste|درهم|\bmixed|\bheavy|\blight|سنگین|سبک|خرده|\bclipping|\bcutting|دم قیچی|\bmill|\bengine|موتور|\bsolid|\bsoft|\bhard|نرم|خشک|ویژه|آلیاژی|گالوانیزه|\bgalvanized|\bspecial|\balloy scrap|شفت|(مس|برنج) \S|\w+ (copper|brass)\b|\b(copper|brass) \w+|\bcast iron|\bductile|\btinplate|\butensil/],
];

/** The kind of a product from its (localized) name and slug, or undefined when no rule fits. */
export function productKind(name: string, slug = ""): ProductKind | undefined {
  const n = `${name} ${slug}`.toLowerCase();
  return RULES.find(([, rx]) => rx.test(n))?.[0];
}
