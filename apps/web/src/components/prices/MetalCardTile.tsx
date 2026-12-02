import { cardLook } from "./metal-colors";

/**
 * The metal tile of the home price card: a periodic-table style tile in the metal's colour (atomic number in the
 * corner, the chemical symbol, the metal's name) on the dark card. Decorative; the name is also written next to it.
 * An alloy (brass, cast iron) has no atomic number. A metal without an entry gets a neutral grey tile.
 */
export function MetalCardTile({ slug, name }: { slug: string; name: string }) {
  const look = cardLook(slug);
  const len = look.symbol?.length ?? 0;
  const size = len <= 2 ? "text-[34px]" : len === 3 ? "text-[28px]" : "text-[22px]";
  return (
    <div
      className="relative mx-auto grid h-[104px] w-full max-w-[112px] place-items-center rounded-2xl border-[2.5px]"
      style={{ background: `linear-gradient(180deg, ${look.from}, ${look.to})`, borderColor: look.edge }}
      aria-hidden
    >
      {look.z !== undefined && (
        <span className="absolute start-2 top-1.5 text-[11px] font-bold" style={{ color: look.edge }} dir="ltr">{look.z}</span>
      )}
      {look.symbol && (
        <span
          className={`-mt-3 font-black leading-none ${size}`}
          style={{ color: look.ink, WebkitTextStroke: `0.5px ${look.edge}`, paintOrder: "stroke fill" }}
          dir="ltr"
        >
          {look.symbol}
        </span>
      )}
      <span className="absolute inset-x-0 bottom-2 text-center text-[13px] font-extrabold" style={{ color: look.ink }}>{name}</span>
    </div>
  );
}
