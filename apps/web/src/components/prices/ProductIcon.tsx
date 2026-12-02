import type { ReactNode } from "react";
import { productKind, type ProductKind } from "./product-kind";
import { MetalIcon } from "./MetalIcon";

/**
 * A simple line icon of what the product is (rebar, beam, ingot, battery …), in the style of the steel shop the client
 * showed (2026-12-02): thin rounded strokes in the text colour, no fill. Drawn inline (no image request, nothing hosted
 * abroad) and decorative only: the product's name is always written next to it. A product no rule fits gets the
 * metal's ingot (MetalIcon). 32×32 grid, stroke 1.6.
 */
const SHAPES: Record<ProductKind, ReactNode> = {
  world: <><circle cx="16" cy="16" r="10" /><ellipse cx="16" cy="16" rx="4.5" ry="10" /><path d="M6 16h20M8 10.5h16M8 21.5h16" /></>,
  battery: <><rect x="5" y="11" width="22" height="15" rx="2" /><path d="M9 11V8h4v3M19 11V8h4v3M9 18.5h4M19 18.5h4M21 16.5v4" /></>,
  rail: <path d="M11 5h10v4.5h-3.5V22H26v4.5H6V22h8.5V9.5H11z" />,
  pellet: <><circle cx="8" cy="23" r="4.2" /><circle cx="16" cy="23" r="4.2" /><circle cx="24" cy="23" r="4.2" /><circle cx="12" cy="15.5" r="4.2" /><circle cx="20" cy="15.5" r="4.2" /><circle cx="16" cy="8.5" r="4.2" /></>,
  sponge: <><path d="M6 21c-1-6 3-12 9-13s11 3 11 9-4 10-10 9-9-1-10-5z" /><circle cx="13" cy="15" r="1.6" /><circle cx="20" cy="13" r="1.2" /><circle cx="18" cy="20" r="2" /><circle cx="11" cy="21" r="1" /></>,
  slab: <><path d="M4 14l6-5h18l-6 5z" /><path d="M4 14v7h18v-7M22 14v7l6-5V9" /></>,
  billet: <><path d="M8 9h16a3 7 0 0 1 0 14H8a3 7 0 0 1 0-14z" /><path d="M8 9a3 7 0 0 0 0 14" /></>,
  beam: <path d="M6 6h20v4.5h-7.5v11H26V26H6v-4.5h7.5v-11H6z" />,
  angle: <path d="M7 6h6v14h13v6H7z" />,
  channel: <path d="M7 6h19v5.5H13v9h13V26H7z" />,
  rebar: <><rect x="2" y="12.5" width="28" height="7" rx="3.5" transform="rotate(-35 16 16)" /><g transform="rotate(-35 16 16)"><path d="M8 12.5v7M12 12.5v7M16 12.5v7M20 12.5v7M24 12.5v7" /></g></>,
  flat: <><rect x="4" y="8" width="24" height="16" rx="1.5" /><path d="M4 13.3h24M4 18.7h24M10 8v16M16 8v16M22 8v16" /></>,
  coil: <><circle cx="15" cy="15" r="10" /><circle cx="15" cy="15" r="6" /><circle cx="15" cy="15" r="2" /><path d="M23 22l4.5 4.5" /></>,
  pipe: <g transform="rotate(-30 16 16)"><path d="M5 11h19a2.5 5 0 0 1 0 10H5z" /><ellipse cx="5" cy="16" rx="2.5" ry="5" /><ellipse cx="24" cy="16" rx="1.2" ry="2.6" /></g>,
  profile: <><rect x="6" y="6" width="20" height="20" rx="2.5" /><rect x="10.5" y="10.5" width="11" height="11" rx="1" /></>,
  cathode: <><path d="M4 8h24M11 8v3M21 8v3" /><rect x="8" y="11" width="16" height="16" rx="1" /><path d="M12 16h8M12 20h8" /></>,
  wire: <><path d="M5 7h22v3.5H5zM5 21.5h22V25H5z" /><path d="M8 10.5v11M24 10.5v11M8 14h16M8 18h16" /></>,
  powder: <><path d="M3 26c5-1 8-12 13-12s8 11 13 12z" /><circle cx="16" cy="19" r="0.9" /><circle cx="12" cy="22.5" r="0.9" /><circle cx="20.5" cy="22" r="0.9" /><circle cx="16" cy="10" r="0.9" /><circle cx="19" cy="6.5" r="0.9" /></>,
  ore: <><path d="M6 25l-2-9 6-8 10-2 9 8 1 11z" /><path d="M10 9l6 7 10-3M16 16v9" /></>,
  turnings: <path d="M4 20c0-7 7-7 7 0s7 7 7 0 7-7 7 0M5 11c0-4 4-4 4 0s4 4 4 0 4-4 4 0 4 4 4 0" />,
  radiator: <><rect x="5" y="7" width="22" height="18" rx="2" /><path d="M10.5 11v10M16 11v10M21.5 11v10" /></>,
  fitting: <><path d="M5 14h22v6H5z" /><path d="M16 14V8M12 8h8M10 20v5M22 20v5" /></>,
  wheel: <><circle cx="16" cy="16" r="11" /><circle cx="16" cy="16" r="3" /><path d="M16 5v8M16 19v8M5 16h8M19 16h8M8.2 8.2l5 5M18.8 18.8l5 5M23.8 8.2l-5 5M13.2 18.8l-5 5" /></>,
  ingot: <><path d="M9 10h14l6 11H3z" /><path d="M3 21v4h26v-4" /></>,
  can: <><ellipse cx="16" cy="9" rx="7" ry="3" /><path d="M9 9v14c0 1.7 3.1 3 7 3s7-1.3 7-3V9" /></>,
  concentrate: <><path d="M3 26c3-2 6-11 13-11s10 9 13 11z" /><circle cx="10" cy="23" r="1.1" /><circle cx="14.5" cy="20.5" r="1.1" /><circle cx="19" cy="22.5" r="1.1" /><circle cx="23" cy="24" r="1.1" /><circle cx="16" cy="24.5" r="1.1" /><circle cx="13" cy="9" r="0.9" /><circle cx="17" cy="6.5" r="0.9" /><circle cx="19.5" cy="10.5" r="0.9" /></>,
  meltcopper: <><path d="M9 8h14l6 14H3z" /><path d="M3 22v3h26v-3" /><text x="16" y="19" textAnchor="middle" fontSize="8.5" fontWeight="700" fill="currentColor" stroke="none" fontFamily="Vazirmatn, sans-serif">Cu</text></>,
  telecom: <><ellipse cx="16" cy="16" rx="12" ry="5" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(35 16 16)" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(-35 16 16)" /><rect x="13" y="14" width="6" height="4" rx="1" /></>,
  armature: <><path d="M2 16h6M25 16h5" /><rect x="8" y="8" width="11" height="16" rx="1.5" /><path d="M8 12h11M8 16h11M8 20h11" /><rect x="19" y="10" width="6" height="12" rx="1" /><path d="M21 10v12M23 10v12" /></>,
  cement: <><path d="M6 22c-3-3-1-7 2-7 0-4 4-6 7-4 2-3 7-2 8 2 4 0 6 4 3 7 2 3-1 6-5 5-2 2-5 2-7 0-3 1-6 0-8-3z" /><circle cx="13" cy="17" r="1" /><circle cx="19" cy="14.5" r="1" /><circle cx="21" cy="21" r="1" /></>,
  shaft: <><circle cx="16" cy="16" r="3.4" /><circle cx="9" cy="16" r="3.4" /><circle cx="23" cy="16" r="3.4" /><circle cx="12.5" cy="9.9" r="3.4" /><circle cx="19.5" cy="9.9" r="3.4" /><circle cx="12.5" cy="22.1" r="3.4" /><circle cx="19.5" cy="22.1" r="3.4" /></>,
  whitebrass: <><path d="M16 5l9 5v10l-9 5-9-5V10z" /><circle cx="16" cy="15" r="4" /></>,
  scrap: <><path d="M4 26l4-8 7 1.5 3 6.5z" /><path d="M14 26l3-11 8 2 3 9z" /><path d="M19 14l2-7 5 3-1 6" /></>,
};

export function ProductIcon({ name, slug, metal, className = "h-8 w-8" }: { name: string; slug?: string; metal: string; className?: string }) {
  const kind = productKind(name, slug);
  // The metal itself (its world price, an ingot of it): the coloured ingot with the chemical symbol, as on the home page.
  if (!kind || kind === "world" || kind === "ingot") return <MetalIcon slug={metal} className={className} />;
  return (
    <svg viewBox="0 0 32 32" className={`shrink-0 ${className}`} fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden focusable="false">
      {SHAPES[kind]}
    </svg>
  );
}
