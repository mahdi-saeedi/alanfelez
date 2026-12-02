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
  billet: <><path d="M6 10h16a4 7 0 0 1 0 14H6a4 7 0 0 1 0-14z" /><path d="M6 10a4 7 0 0 0 0 14" /><ellipse cx="22" cy="17" rx="4" ry="7" /><ellipse cx="22" cy="17" rx="2" ry="3.6" /><path d="M9 13h9M9 21h9" opacity=".55" /></>,
  beam: <path d="M6 6h20v4.5h-7.5v11H26V26H6v-4.5h7.5v-11H6z" />,
  angle: <path d="M7 6h6v14h13v6H7z" />,
  channel: <path d="M7 6h19v5.5H13v9h13V26H7z" />,
  rebar: <><rect x="2" y="12.5" width="28" height="7" rx="3.5" transform="rotate(-35 16 16)" /><g transform="rotate(-35 16 16)"><path d="M8 12.5v7M12 12.5v7M16 12.5v7M20 12.5v7M24 12.5v7" /></g></>,
  flat: <><rect x="4" y="8" width="24" height="16" rx="1.5" /><path d="M4 13.3h24M4 18.7h24M10 8v16M16 8v16M22 8v16" /></>,
  coil: <><circle cx="14" cy="15" r="10.5" /><circle cx="14" cy="15" r="6.8" /><circle cx="14" cy="15" r="2.6" /><path d="M14 4.5a10.5 10.5 0 0 1 9.6 6.4" /><path d="M20 22.5l9 4.5M22.5 19.5l7 3.5M29 27v-4" /></>,
  pipe: <g transform="rotate(-30 16 16)"><path d="M5 11h19a2.5 5 0 0 1 0 10H5z" /><ellipse cx="5" cy="16" rx="2.5" ry="5" /><ellipse cx="24" cy="16" rx="1.2" ry="2.6" /></g>,
  profile: <><rect x="3" y="12" width="17" height="16" rx="1.5" /><rect x="6.4" y="15.4" width="10.2" height="9.2" rx=".8" /><path d="M11.5 15.4v9.2M6.4 20h10.2" /><path d="M3 12l7-6h17M20 12l7-6M27 6v16l-7 6" /></>,
  cathode: <><path d="M4 8h24M11 8v3M21 8v3" /><rect x="8" y="11" width="16" height="16" rx="1" /><path d="M12 16h8M12 20h8" /></>,
  wire: <><path d="M5 7h22v3.5H5zM5 21.5h22V25H5z" /><path d="M8 10.5v11M24 10.5v11M8 14h16M8 18h16" /></>,
  powder: <><path d="M3 26c5-1 8-12 13-12s8 11 13 12z" /><circle cx="16" cy="19" r="0.9" /><circle cx="12" cy="22.5" r="0.9" /><circle cx="20.5" cy="22" r="0.9" /><circle cx="16" cy="10" r="0.9" /><circle cx="19" cy="6.5" r="0.9" /></>,
  ore: <><path d="M6 25l-2-9 6-8 10-2 9 8 1 11z" /><path d="M10 9l6 7 10-3M16 16v9" /></>,
  turnings: <path d="M4 20c0-7 7-7 7 0s7 7 7 0 7-7 7 0M5 11c0-4 4-4 4 0s4 4 4 0 4-4 4 0 4 4 4 0" />,
  radiator: <><rect x="5" y="7" width="22" height="18" rx="2" /><path d="M10.5 11v10M16 11v10M21.5 11v10" /></>,
  fitting: <><path d="M5 14h22v6H5z" /><path d="M16 14V8M12 8h8M10 20v5M22 20v5" /></>,
  wheel: <><circle cx="16" cy="16" r="11" /><circle cx="16" cy="16" r="3" /><path d="M16 5v8M16 19v8M5 16h8M19 16h8M8.2 8.2l5 5M18.8 18.8l5 5M23.8 8.2l-5 5M13.2 18.8l-5 5" /></>,
  ingot: <><path d="M9 10h14l6 11H3z" /><path d="M3 21v4h26v-4" /></>,
  can: <><ellipse cx="16" cy="6.5" rx="5.5" ry="1.8" /><ellipse cx="16" cy="6.5" rx="3.6" ry="1.1" /><path d="M10.5 6.5c0 2.2-1 3.2-1.4 5.5v12.2c0 1.8 3 3.3 6.9 3.3s6.9-1.5 6.9-3.3V12c-.4-2.3-1.4-3.3-1.4-5.5" /><path d="M15 5.9h2" /></>,
  concentrate: <><path d="M3 26c3-2 6-11 13-11s10 9 13 11z" /><circle cx="10" cy="23" r="1.1" /><circle cx="14.5" cy="20.5" r="1.1" /><circle cx="19" cy="22.5" r="1.1" /><circle cx="23" cy="24" r="1.1" /><circle cx="16" cy="24.5" r="1.1" /><circle cx="13" cy="9" r="0.9" /><circle cx="17" cy="6.5" r="0.9" /><circle cx="19.5" cy="10.5" r="0.9" /></>,
  meltcopper: <><path d="M9 8h14l6 14H3z" /><path d="M3 22v3h26v-3" /><text x="16" y="19" textAnchor="middle" fontSize="8.5" fontWeight="700" fill="currentColor" stroke="none" fontFamily="Vazirmatn, sans-serif">Cu</text></>,
  telecom: <><ellipse cx="16" cy="16" rx="12" ry="5" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(35 16 16)" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(-35 16 16)" /><rect x="13" y="14" width="6" height="4" rx="1" /></>,
  armature: <><path d="M2 16h6M25 16h5" /><rect x="8" y="8" width="11" height="16" rx="1.5" /><path d="M8 12h11M8 16h11M8 20h11" /><rect x="19" y="10" width="6" height="12" rx="1" /><path d="M21 10v12M23 10v12" /></>,
  cement: <><path d="M6 22c-3-3-1-7 2-7 0-4 4-6 7-4 2-3 7-2 8 2 4 0 6 4 3 7 2 3-1 6-5 5-2 2-5 2-7 0-3 1-6 0-8-3z" /><circle cx="13" cy="17" r="1" /><circle cx="19" cy="14.5" r="1" /><circle cx="21" cy="21" r="1" /></>,
  shaft: <><circle cx="16" cy="16" r="3.4" /><circle cx="9" cy="16" r="3.4" /><circle cx="23" cy="16" r="3.4" /><circle cx="12.5" cy="9.9" r="3.4" /><circle cx="19.5" cy="9.9" r="3.4" /><circle cx="12.5" cy="22.1" r="3.4" /><circle cx="19.5" cy="22.1" r="3.4" /></>,
  whitebrass: <><path d="M16 5l9 5v10l-9 5-9-5V10z" /><circle cx="16" cy="15" r="4" /></>,
  billetwire: <><rect x="2" y="5" width="17" height="4.6" rx="2.3" /><rect x="2" y="13.7" width="17" height="4.6" rx="2.3" /><rect x="2" y="22.4" width="17" height="4.6" rx="2.3" /><path d="M6 5v4.6M10 5v4.6M14 5v4.6M6 13.7v4.6M10 13.7v4.6M14 13.7v4.6M6 22.4v4.6M10 22.4v4.6M14 22.4v4.6" opacity=".55" /><ellipse cx="25" cy="16" rx="5" ry="10" /><ellipse cx="25" cy="16" rx="2.3" ry="5.5" /><path d="M20.4 11.5c3 1 6 7 9 9M20.4 20.5c3-1 6-7 9-9" opacity=".55" /></>,
  softmix: <><ellipse cx="7" cy="8" rx="4" ry="1.7" /><path d="M3 8v14c0 1.2 1.8 2.2 4 2.2s4-1 4-2.2V8" /><path d="M12 17h15c0 5.5-3.3 9-7.5 9S12 22.5 12 17z" /><path d="M11 17h17" /><rect x="18" y="4" width="10" height="10" rx="1.5" /><rect x="21" y="7" width="4" height="4" /></>,
  dishes: <><path d="M5 13h14v9a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2z" /><path d="M5 16h14M2 15.5h3v3H2zM19 15.5h3v3h-3z" /><ellipse cx="22" cy="23" rx="7" ry="3.4" /><ellipse cx="22" cy="23" rx="4.2" ry="1.8" /><path d="M28.5 21l3-3" /><path d="M9 8c1-3 4-3 5 0" /></>,
  profilebranch: <><rect x="3" y="11" width="13" height="13" rx="1.5" /><rect x="6.5" y="14.5" width="6" height="6" rx=".8" /><rect x="19" y="5" width="8" height="8" rx="1" /><rect x="21.2" y="7.2" width="3.6" height="3.6" /><rect x="19" y="16" width="8" height="8" rx="1" transform="rotate(12 23 20)" /><rect x="21.2" y="18.2" width="3.6" height="3.6" transform="rotate(12 23 20)" /></>,
  softwarf: <><path d="M10 12a1.4 1.4 0 1 1 1.4 1.4a3.2 3.2 0 1 1-3.2-3.2a5 5 0 1 1 5 5" /><path d="M22 21a1.4 1.4 0 1 1 1.4 1.4a3.2 3.2 0 1 1-3.2-3.2a5 5 0 1 1 5 5" /><path d="M4 27c4-1 6-3 8-6M18 9c3-2 6-2 10 0" /></>,
  drywarf: <><path d="M4 22l4-3 3 3-3 3z" /><path d="M12 24l5-2 1 4-5 1z" /><path d="M10 14l3-3 3 2-2 4z" /><path d="M19 17l5-3 2 4-4 2z" /><path d="M20 8l4-2 2 3-3 2z" /><path d="M22 26l4-2 2 3-4 1z" /><path d="M4 11l3-2 1 3z" /></>,
  pistonhead: <><rect x="2.5" y="3" width="27" height="9" rx="1.5" /><circle cx="8" cy="7.5" r="2" /><circle cx="13.7" cy="7.5" r="2" /><circle cx="19.3" cy="7.5" r="2" /><circle cx="25" cy="7.5" r="2" /><rect x="5.2" y="15" width="5.6" height="13" rx="1" /><rect x="10.9" y="15" width="5.6" height="13" rx="1" /><rect x="16.5" y="15" width="5.6" height="13" rx="1" /><rect x="22.2" y="15" width="5.6" height="13" rx="1" /><path d="M5.2 18h5.6M10.9 18h5.6M16.5 18h5.6M22.2 18h5.6M5.2 20.5h5.6M10.9 20.5h5.6M16.5 20.5h5.6M22.2 20.5h5.6" opacity=".6" /></>,
  drymix: <><path d="M3 12q0-3 3.5-3t3.5 3v14q0 1-1 1H4q-1 0-1-1z" /><path d="M3 14h7M3 16.5h7" /><circle cx="6.5" cy="21.5" r="1.4" /><circle cx="21" cy="20" r="8.5" /><circle cx="21" cy="20" r="2.2" /><path d="M21 11.5v5M21 23.5v5M12.5 20h5M24.5 20h5M15 14l3.5 3.5M24 22.5l3.5 3.5M27 14l-3.5 3.5M18 22.5l-3.5 3.5" /><path d="M13 4l4-2 2 3-3 2zM22 4l4 1-1 3-4-1z" /></>,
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
