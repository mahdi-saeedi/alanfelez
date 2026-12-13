import type { Schemas } from "@alanfelez/api-client";

type Row = Schemas["PriceRow"];

/**
 * What the price bar and the live provider need from the «base» price list, and nothing more (client, 2026-12-04: the site must stay
 * light). The full list is 800+ rows of 600 bytes each and used to be copied into the HTML of EVERY page; this is about a tenth of it.
 * A member is [series slug, amount, change in basis points or null, observedAt].
 */
export type Member = [slug: string, amount: string, bp: number | null, observedAt: string];

/** One entry of the bar: a world price, one IME product, or the average of an IME group («شمش خالص آلومینیوم بورس کالا»). */
export type TickerEntry = {
  key: string;
  label: string;
  world: boolean;
  metal: string;
  /** Market slug and name (the badge of a non-IME, non-world entry) and the unit its numbers are in. */
  marketSlug: string;
  marketName: string;
  currency: string;
  unit: string;
  /** More than one member = the average of a group. Members of another currency/unit than the first are left out, as the average did. */
  members: Member[];
};

/** «شمش 1000p-99.8 (آلومینیوم المهدی)» → «شمش 1000p-99.8»; «شمش خالص آلومینیوم بورس کالا» → «شمش خالص آلومینیوم» (the badge says IME). */
const withoutProducer = (name: string) => name.replace(/\s*\([^()]*(\([^()]*\)[^()]*)*\)\s*$/, "").trim() || name;
const withoutIme = (name: string) => name.replace(/\s*بورس کالا\s*$/, "").trim() || name;

const memberOf = (r: Row): Member => [r.series.slug, r.price!.amount, r.change?.bp ?? null, r.observedAt ?? ""];

/** World prices one by one, IME rows one entry per group (their average), the metals taking turns. */
export function tickerEntries(rows: Row[]): TickerEntry[] {
  const out: TickerEntry[] = [];
  const groups = new Map<number, TickerEntry>();
  for (const r of rows.filter((x) => x.series.isBase && x.price)) {
    const s = r.series;
    const world = s.market.scope === "global";
    if (!world && s.market.slug === "ime" && s.group) {
      const g = groups.get(s.group.id);
      if (g) {
        if (r.price!.currency === g.currency && r.price!.unit === g.unit) g.members.push(memberOf(r));
      } else {
        const e = entryOf(r, `g${s.group.id}`, withoutIme(s.group.name), world);
        groups.set(s.group.id, e);
        out.push(e);
      }
      continue;
    }
    out.push(entryOf(r, s.slug, world ? s.metal.name : withoutProducer(s.product.name), world));
  }
  return mix(out);
}

function entryOf(r: Row, key: string, label: string, world: boolean): TickerEntry {
  const s = r.series;
  return { key, label, world, metal: s.metal.slug, marketSlug: s.market.slug, marketName: s.market.name, currency: s.currency, unit: s.unit, members: [memberOf(r)] };
}


/**
 * Mixed (client, 2026-11-18, twice: «در هم و قاطی»): each metal's entries are spread evenly over the whole bar (a metal
 * with 6 entries every ~3 places, one with 1 entry once), never two of one metal side by side, also across the loop's
 * seam. Within a metal its world price comes first. The same order on the server and in the browser (no randomness).
 */
function mix(entries: TickerEntry[]): TickerEntry[] {
  const metalOf = (e: TickerEntry) => e.metal;
  const byMetal = new Map<string, TickerEntry[]>();
  for (const e of entries) byMetal.set(metalOf(e), [...(byMetal.get(metalOf(e)) ?? []), e]);
  const n = entries.length;
  const placed = [...byMetal.values()].flatMap((l, mi) =>
    [...l.filter((e) => e.world), ...l.filter((e) => !e.world)].map((e, k) => ({ e, at: ((k + 0.5) * n) / l.length + mi * 0.01 })),
  );
  const out = placed.sort((a, b) => a.at - b.at).map((p) => p.e);
  // Two of one metal side by side: bring the next entry of another metal in between.
  for (let i = 1; i < out.length; i++) {
    if (metalOf(out[i]!) !== metalOf(out[i - 1]!)) continue;
    const j = out.findIndex((e, k) => k > i && metalOf(e) !== metalOf(out[i]!));
    if (j > 0) out.splice(i, 0, ...out.splice(j, 1));
  }
  // The bar loops (the last entry is followed by the first): if they are of one metal, move the last one in between two
  // entries of other metals.
  if (out.length > 2 && metalOf(out[0]!) === metalOf(out.at(-1)!)) {
    const m = metalOf(out.at(-1)!);
    const i = out.findIndex((e, k) => k > 0 && k < out.length - 1 && metalOf(e) !== m && metalOf(out[k - 1]!) !== m);
    if (i > 0) out.splice(i, 0, out.pop()!);
  }
  return out;
}
