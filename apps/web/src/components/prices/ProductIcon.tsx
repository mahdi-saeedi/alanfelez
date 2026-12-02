import type { ReactNode } from "react";
import { productKind, type ProductKind } from "./product-kind";
import { MetalIcon } from "./MetalIcon";

/**
 * A simple line icon of what the product is (rebar, beam, ingot, battery …), in the style of the steel shop the client
 * showed (2026-12-02): thin rounded strokes in the text colour, no fill. Drawn inline (no image request, nothing hosted
 * abroad) and decorative only: the product's name is always written next to it. A product no rule fits gets the
 * metal's ingot (MetalIcon). 32×32 grid, stroke 1.6.
 */
const SHAPES: Record<Exclude<ProductKind, CompKind>, ReactNode> = {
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
  coil: <><circle cx="11" cy="12" r="8" /><circle cx="11" cy="12" r="4.6" /><circle cx="11" cy="12" r="1.6" /><path d="M2 26h22l5-6H11" /></>,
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
  meltcopper: <><path d="M3 14h26l-4 13H7z" /><path d="M6 17c3-1.5 5 1.5 8 0s5-1.5 8 0 4 1.5 5 0" /><path d="M10 22c3-1 5 1 8 0s4-1 6 0" opacity=".6" /><path d="M13 10c1-2 0-3 1.5-5M19 10c1-2 0-3 1.5-5" opacity=".7" /></>,
  telecom: <><ellipse cx="16" cy="16" rx="12" ry="5" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(35 16 16)" /><ellipse cx="16" cy="16" rx="12" ry="5" transform="rotate(-35 16 16)" /><rect x="13" y="14" width="6" height="4" rx="1" /></>,
  armature: <><path d="M2 16h6M25 16h5" /><rect x="8" y="8" width="11" height="16" rx="1.5" /><path d="M8 12h11M8 16h11M8 20h11" /><rect x="19" y="10" width="6" height="12" rx="1" /><path d="M21 10v12M23 10v12" /></>,
  cement: <><path d="M6 22c-3-3-1-7 2-7 0-4 4-6 7-4 2-3 7-2 8 2 4 0 6 4 3 7 2 3-1 6-5 5-2 2-5 2-7 0-3 1-6 0-8-3z" /><circle cx="13" cy="17" r="1" /><circle cx="19" cy="14.5" r="1" /><circle cx="21" cy="21" r="1" /></>,
  shaft: <><circle cx="16" cy="16" r="3.4" /><circle cx="9" cy="16" r="3.4" /><circle cx="23" cy="16" r="3.4" /><circle cx="12.5" cy="9.9" r="3.4" /><circle cx="19.5" cy="9.9" r="3.4" /><circle cx="12.5" cy="22.1" r="3.4" /><circle cx="19.5" cy="22.1" r="3.4" /></>,
  whitebrass: <><g transform="translate(0 -1)"><path d="M2 7h9M6.5 7v3" /><path d="M3 10h7v3H3z" /><path d="M10 11.5h6a3 3 0 0 1 3 3v4" /></g><g transform="rotate(-28 20 22)"><rect x="6" y="19" width="22" height="5" rx="2.5" /><ellipse cx="28" cy="21.5" rx="1.4" ry="2.5" /></g><path d="M4 27.5h24" /><ellipse cx="4.4" cy="27.5" rx="1.3" ry="1.8" /></>,
  billetwire: <><rect x="2" y="5" width="17" height="4.6" rx="2.3" /><rect x="2" y="13.7" width="17" height="4.6" rx="2.3" /><rect x="2" y="22.4" width="17" height="4.6" rx="2.3" /><path d="M6 5v4.6M10 5v4.6M14 5v4.6M6 13.7v4.6M10 13.7v4.6M14 13.7v4.6M6 22.4v4.6M10 22.4v4.6M14 22.4v4.6" opacity=".55" /><ellipse cx="25" cy="16" rx="5" ry="10" /><ellipse cx="25" cy="16" rx="2.3" ry="5.5" /><path d="M20.4 11.5c3 1 6 7 9 9M20.4 20.5c3-1 6-7 9-9" opacity=".55" /></>,
  softmix: <><ellipse cx="7" cy="8" rx="4" ry="1.7" /><path d="M3 8v14c0 1.2 1.8 2.2 4 2.2s4-1 4-2.2V8" /><path d="M12 17h15c0 5.5-3.3 9-7.5 9S12 22.5 12 17z" /><path d="M11 17h17" /><rect x="18" y="4" width="10" height="10" rx="1.5" /><rect x="21" y="7" width="4" height="4" /></>,
  dishes: <><path d="M5 13h14v9a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2z" /><path d="M5 16h14M2 15.5h3v3H2zM19 15.5h3v3h-3z" /><ellipse cx="22" cy="23" rx="7" ry="3.4" /><ellipse cx="22" cy="23" rx="4.2" ry="1.8" /><path d="M28.5 21l3-3" /><path d="M9 8c1-3 4-3 5 0" /></>,
  profilebranch: <><rect x="3" y="11" width="13" height="13" rx="1.5" /><rect x="6.5" y="14.5" width="6" height="6" rx=".8" /><rect x="19" y="5" width="8" height="8" rx="1" /><rect x="21.2" y="7.2" width="3.6" height="3.6" /><rect x="19" y="16" width="8" height="8" rx="1" transform="rotate(12 23 20)" /><rect x="21.2" y="18.2" width="3.6" height="3.6" transform="rotate(12 23 20)" /></>,
  softwarf: <><path d="M10 12a1.4 1.4 0 1 1 1.4 1.4a3.2 3.2 0 1 1-3.2-3.2a5 5 0 1 1 5 5" /><path d="M22 21a1.4 1.4 0 1 1 1.4 1.4a3.2 3.2 0 1 1-3.2-3.2a5 5 0 1 1 5 5" /><path d="M4 27c4-1 6-3 8-6M18 9c3-2 6-2 10 0" /></>,
  drywarf: <><path d="M4 22l4-3 3 3-3 3z" /><path d="M12 24l5-2 1 4-5 1z" /><path d="M10 14l3-3 3 2-2 4z" /><path d="M19 17l5-3 2 4-4 2z" /><path d="M20 8l4-2 2 3-3 2z" /><path d="M22 26l4-2 2 3-4 1z" /><path d="M4 11l3-2 1 3z" /></>,
  pistonhead: <><rect x="2.5" y="3" width="27" height="9" rx="1.5" /><circle cx="8" cy="7.5" r="2" /><circle cx="13.7" cy="7.5" r="2" /><circle cx="19.3" cy="7.5" r="2" /><circle cx="25" cy="7.5" r="2" /><rect x="5.2" y="15" width="5.6" height="13" rx="1" /><rect x="10.9" y="15" width="5.6" height="13" rx="1" /><rect x="16.5" y="15" width="5.6" height="13" rx="1" /><rect x="22.2" y="15" width="5.6" height="13" rx="1" /><path d="M5.2 18h5.6M10.9 18h5.6M16.5 18h5.6M22.2 18h5.6M5.2 20.5h5.6M10.9 20.5h5.6M16.5 20.5h5.6M22.2 20.5h5.6" opacity=".6" /></>,
  drymix: <><path d="M3 12q0-3 3.5-3t3.5 3v14q0 1-1 1H4q-1 0-1-1z" /><path d="M3 14h7M3 16.5h7" /><circle cx="6.5" cy="21.5" r="1.4" /><circle cx="21" cy="20" r="8.5" /><circle cx="21" cy="20" r="2.2" /><path d="M21 11.5v5M21 23.5v5M12.5 20h5M24.5 20h5M15 14l3.5 3.5M24 22.5l3.5 3.5M27 14l-3.5 3.5M18 22.5l-3.5 3.5" /><path d="M13 4l4-2 2 3-3 2zM22 4l4 1-1 3-4-1z" /></>,
  sheets: <><path d="M3 27l6-4.5h20l-6 4.5z" /><path d="M3 27v2.5h20V27M23 27l6-4.5V25l-6 4.5" /><path d="M3 20l6-4.5h20l-6 4.5z" /><path d="M3 20v2.5h20V20M23 20l6-4.5V18l-6 4.5" /><path d="M3 13l6-4.5h20l-6 4.5z" /><path d="M3 13v2.5h20V13M23 13l6-4.5V11l-6 4.5" /></>,
  rocks: <><path d="M3 26l1.5-7 6-2 4 4-1 5z" /><path d="M4.5 19l4 2 2-4" opacity=".6" /><path d="M14 27l1.5-8 7-2 5 5-2 5z" /><path d="M15.5 19l6 3 5.5-5" opacity=".6" /><path d="M9 14l2-6 6-2 4 4-1 5-5 2z" /><path d="M11 8l5 4 5-2" opacity=".6" /></>,
  slagpour: <><path d="M17 3l9 4-3 8-10-3z" /><path d="M13 12l-3-2M13.5 12.5c-1 3-1 5 0 7.5" /><path d="M24.5 11c3-1.5 5 0 5.5 1.5" opacity=".6" /><path d="M2 24c3-4 6-3 9-1s6 3 9 0 7-3 10 1v5H2z" /><path d="M7 27c3-1.5 5 .5 8 0M18 27c2-1 4 1 7 0" opacity=".6" /></>,
  soilheap: <><path d="M2 26c4-1 7-13 14-13s10 12 14 13z" /><path d="M2 26h28" /><path d="M10 22l3-1M14 18l3 1M18 22l3-1M13 24l2 .5M20 17l2 1.5M8 25l2-.5" /><circle cx="22" cy="23.5" r="1" /><circle cx="12" cy="20.5" r="0.9" /><circle cx="17" cy="15.5" r="0.9" /></>,
  leadsoft: <><path d="M3 24l3-9 6-3 3 4 5-6 7 4 3 9z" /><path d="M7 18l4 5M14 16l-2 7M19 12l1 7M25 14l-2 9M6 22l8-1" opacity=".7" /></>,
  leaddry: <><rect x="3" y="5" width="20" height="3.4" rx=".8" transform="rotate(-14 13 7)" /><rect x="8" y="12" width="20" height="3.4" rx=".8" transform="rotate(10 18 14)" /><path d="M6 25a2.4 2.4 0 1 1 2.4 2.4a4.6 4.6 0 1 1-4.6-4.6" /><path d="M16 23l4-2 2 3-3 3zM24 26l4-1 .6 3-4 .6z" /></>,
  motobattery: <><rect x="1.5" y="11" width="12" height="14" rx="1.6" /><path d="M4 11V8.6h2.6V11M8.6 11V8.6h2.6V11M4.6 17.8h2.8M9.2 16.4v2.8M8.2 17.8h2.8" /><circle cx="18.6" cy="24.5" r="3.2" /><circle cx="29" cy="24.5" r="3.2" /><path d="M18.6 24.5l3.6-6h6.6l1.2 6" /><path d="M22.6 18.5h4.4v5h-4.4z" /><path d="M28 18.5l1.4-3.4h2.2" /><path d="M20.4 18.4h3" /></>,
  clippings: <><path d="M3 9l9-4 9 2 9 6-3 8-9 6-8-2-5-6z" /><circle cx="10" cy="12" r="1.7" /><circle cx="16" cy="17" r="2.2" /><circle cx="22" cy="12" r="1.4" /><circle cx="11" cy="21" r="1.4" /><circle cx="23" cy="21" r="1.9" /><circle cx="16" cy="9.5" r="1" /></>,
  yellowbrass: <><ellipse cx="8" cy="9" rx="5" ry="2.4" /><ellipse cx="8" cy="9" rx="2.8" ry="1.3" /><path d="M3 9v11c0 1.4 2.2 2.4 5 2.4s5-1 5-2.4V9" /><path d="M15 14l4-3h10l-4 3z" /><path d="M15 14v8h10v-8M25 14l4-3v8l-4 3" /><path d="M4 27h25M4 29.6h25" /><path d="M4 27v2.6M29 27v2.6" /></>,
  ciswarf: <><path d="M4 22a2 2 0 0 1 4 0M10 24a2 2 0 0 1 4 0M16 21a2 2 0 0 1 4 0M22 24a2 2 0 0 1 4 0M7 15a2 2 0 0 1 4 0M13 17a2 2 0 0 1 4 0M19 14a2 2 0 0 1 4 0M24 18a2 2 0 0 1 4 0M10 9a2 2 0 0 1 4 0M18 8a2 2 0 0 1 4 0" /><circle cx="6" cy="27" r="0.9" /><circle cx="15" cy="27.5" r="0.9" /><circle cx="27" cy="27" r="0.9" /></>,
  nihard: <><path d="M3 25A13 13 0 0 1 29 25" /><path d="M10 25A6 6 0 0 1 22 25" /><path d="M3 25h7M22 25h7" /><path d="M21.6 22.9L28.2 20.6L30.3 19.8M20.2 20.8L25.2 15.8L26.7 14.3M18.1 19.4L20.4 12.8L21.2 10.7M16.0 19.0L16.0 12.0L16.0 9.8M13.9 19.4L11.6 12.8L10.8 10.7M11.8 20.8L6.8 15.8L5.3 14.3M10.4 22.9L3.8 20.6L1.7 19.8" /></>,
  bloom: <><path d="M3 13h15v14H3z" /><path d="M3 13l5-5h15l-5 5" /><path d="M18 27l5-5V8M18 13l5-5" /><path d="M6.5 16.5h8v7h-8z" opacity=".55" /></>,
  plainrod: <><rect x="2" y="12.5" width="28" height="7" rx="3.5" transform="rotate(-35 16 16)" /><path d="M7 20.5l13-9" opacity=".45" /></>,
  heavyiron: <><path d="M2 26l2-10 8-5 8 4 2 9-6 3z" /><path d="M4 16l8 3 8-4M12 19l-2 8M12 19l10 3" opacity=".6" /><path d="M16 11l5-6 7 3 2 7-5 4" /><path d="M21 5l1 7 8 3" opacity=".6" /></>,
  woolswarf: <><ellipse cx="16" cy="16" rx="14" ry="2.4" transform="rotate(-32 16 16)" /><ellipse cx="16" cy="16" rx="14" ry="2.4" transform="rotate(-12 16 16)" /><ellipse cx="16" cy="16" rx="14" ry="2.4" transform="rotate(10 16 16)" /><ellipse cx="16" cy="16" rx="14" ry="2.4" transform="rotate(30 16 16)" /><ellipse cx="16" cy="16" rx="14" ry="2.4" transform="rotate(52 16 16)" /></>,
  chipswarf: <><path d="M4 8h6a3 3 0 0 1-6 0zM16 6a3 3 0 0 1 6 0zM24 10h5a2.6 2.6 0 0 1-5 0zM9 16a3 3 0 0 1 6 0zM19 15h6a3 3 0 0 1-6 0zM3 21h5a2.6 2.6 0 0 1-5 0zM12 24a3 3 0 0 1 6 0zM22 22h6a3 3 0 0 1-6 0z" /></>,
  window: <><path d="M4 4h24v24H4z" /><path d="M16 4v24M4 16h24" /><rect x="7" y="7" width="6" height="6" rx=".5" opacity=".5" /><rect x="19" y="19" width="6" height="6" rx=".5" opacity=".5" /><path d="M19 15v2M13 17v-2" /><path d="M2 29h28" /></>,
  lightiron: <><path d="M3 13c3-2 5 2 8 0s5 2 8 0 5 2 8 0v6c-3 2-5-2-8 0s-5-2-8 0-5-2-8 0z" /><path d="M5 23c4-4 6 4 10 0s6 4 10 0" /><path d="M26 25h4M26 28h4" /><path d="M4 27h8" /></>,
  millpowder: <><g fill="currentColor" stroke="none"><circle cx="1.0" cy="26.5" r="0.85" /><circle cx="3.5" cy="26.5" r="0.85" /><circle cx="6.0" cy="26.5" r="0.85" /><circle cx="8.5" cy="26.5" r="0.85" /><circle cx="11.0" cy="26.5" r="0.85" /><circle cx="13.5" cy="26.5" r="0.85" /><circle cx="16.0" cy="26.5" r="0.85" /><circle cx="18.5" cy="26.5" r="0.85" /><circle cx="21.0" cy="26.5" r="0.85" /><circle cx="23.5" cy="26.5" r="0.85" /><circle cx="26.0" cy="26.5" r="0.85" /><circle cx="28.5" cy="26.5" r="0.85" /><circle cx="31.0" cy="26.5" r="0.85" /><circle cx="3.5" cy="24.3" r="0.85" /><circle cx="6.0" cy="24.3" r="0.85" /><circle cx="8.5" cy="24.3" r="0.85" /><circle cx="11.0" cy="24.3" r="0.85" /><circle cx="13.5" cy="24.3" r="0.85" /><circle cx="16.0" cy="24.3" r="0.85" /><circle cx="18.5" cy="24.3" r="0.85" /><circle cx="21.0" cy="24.3" r="0.85" /><circle cx="23.5" cy="24.3" r="0.85" /><circle cx="26.0" cy="24.3" r="0.85" /><circle cx="28.5" cy="24.3" r="0.85" /><circle cx="6.0" cy="22.1" r="0.85" /><circle cx="8.5" cy="22.1" r="0.85" /><circle cx="11.0" cy="22.1" r="0.85" /><circle cx="13.5" cy="22.1" r="0.85" /><circle cx="16.0" cy="22.1" r="0.85" /><circle cx="18.5" cy="22.1" r="0.85" /><circle cx="21.0" cy="22.1" r="0.85" /><circle cx="23.5" cy="22.1" r="0.85" /><circle cx="26.0" cy="22.1" r="0.85" /><circle cx="8.5" cy="19.9" r="0.85" /><circle cx="11.0" cy="19.9" r="0.85" /><circle cx="13.5" cy="19.9" r="0.85" /><circle cx="16.0" cy="19.9" r="0.85" /><circle cx="18.5" cy="19.9" r="0.85" /><circle cx="21.0" cy="19.9" r="0.85" /><circle cx="23.5" cy="19.9" r="0.85" /><circle cx="11.0" cy="17.7" r="0.85" /><circle cx="13.5" cy="17.7" r="0.85" /><circle cx="16.0" cy="17.7" r="0.85" /><circle cx="18.5" cy="17.7" r="0.85" /><circle cx="21.0" cy="17.7" r="0.85" /><circle cx="13.5" cy="15.5" r="0.85" /><circle cx="16.0" cy="15.5" r="0.85" /><circle cx="18.5" cy="15.5" r="0.85" /><circle cx="16.0" cy="13.3" r="0.85" /><circle cx="9" cy="9" r="0.8" /><circle cx="14" cy="5.5" r="0.8" /><circle cx="21" cy="7.5" r="0.8" /><circle cx="25" cy="11" r="0.8" /><circle cx="6.5" cy="14" r="0.8" /></g><path d="M2 29h28" /></>,
  scrap: <><path d="M4 26l4-8 7 1.5 3 6.5z" /><path d="M14 26l3-11 8 2 3 9z" /><path d="M19 14l2-7 5 3-1 6" /></>,
};

type CompKind = "brassmix" | "ciSmall" | "ciLarge" | "ductSmall" | "ductLarge" | "special" | "superspecial" | "galv" | "alloyiron" | "oilsheet" | "tinplate";
// Icons made of several smaller ones: [part, x, y, scale]; a part is one of PARTS or one of SHAPES.
const COMPS: Record<CompKind, [string, number, number, number][]> = {
  brassmix: [["faucet", 0, 1, 0.8], ["clippings", 11, 0, 0.55], ["yellowbrass", 15, 13, 0.55]],
  ciSmall: [["valve", 2, 3, 0.75], ["valve", 15, 5, 0.65], ["plate", 4, 15, 0.38], ["cbar", 18, 16, 0.4], ["valve", 5, 22, 0.55], ["plate", 17, 23, 0.34], ["cbar", 6, 11, 0.3]],
  ciLarge: [["valve", 1, 2, 1.6], ["plate", 6, 17, 0.7], ["cbar", 5, 27, 0.6]],
  ductSmall: [["flange", 1, 1, 0.42], ["plate", 15, 3, 0.4], ["plate", 15, 8, 0.4], ["plate", 4, 17, 0.5], ["plate", 4, 22, 0.5]],
  ductLarge: [["flange", 14, 1, 0.55], ["plate", 1, 5, 0.75], ["plate", 1, 13, 0.75], ["plate", 1, 21, 0.75]],
  special: [["beamsm", 1, 5, 0.55], ["anglesm", 14, 3, 0.55], ["pipesm", 2, 19, 0.38], ["rodsm", 12, 21, 0.5]],
  superspecial: [["beamsm", 1, 3, 0.3], ["anglesm", 11, 3, 0.3], ["pipesm", 21, 3, 0.26], ["rodsm", 3, 13, 0.27], ["beamsm", 14, 12, 0.27], ["anglesm", 22, 12, 0.27], ["rodsm", 2, 23, 0.25], ["pipesm", 12, 22, 0.24], ["beamsm", 20, 22, 0.25]],
  galv: [["sheets", 0, 0, 1], ["galvspan", 0, 0, 1]],
  alloyiron: [["gear", 0, 0, 1], ["spring", 0, 0, 1]],
  oilsheet: [["sheets", 0, 3, 0.9], ["drop", 0, 0, 1]],
  tinplate: [["tincan", 0, 2, 1], ["strips", 0, 0, 1]],
};

const PARTS: Record<string, ReactNode> = {
  faucet: <><path d="M4 7h11M9.5 7v4" /><path d="M5 11h9v4H5z" /><path d="M14 13h9a4 4 0 0 1 4 4v5" /><path d="M7 15v3M12 15v3" /></>,
  galvspan: <><path d="M13 15l2 1.2v2.4l-2 1.2-2-1.2v-2.4zM19 12l2 1.2v2.4l-2 1.2-2-1.2v-2.4zM23 17l2 1.2v2.4l-2 1.2-2-1.2v-2.4z" opacity=".7" /></>,
  gear: <><circle cx="12" cy="13" r="5" /><circle cx="12" cy="13" r="1.8" /><path d="M12 5v3M12 18v3M4 13h3M17 13h3M6.3 7.3l2.1 2.1M15.6 16.6l2.1 2.1M17.7 7.3l-2.1 2.1M8.4 16.6l-2.1 2.1" /></>,
  spring: <><path d="M21 12h4M21 15c4 0 4 2 0 2s-4 2 0 2 4 2 0 2-4 2 0 2h4" /></>,
  drop: <><path d="M26 3c3 4 4.2 6 4.2 8a4.2 4.2 0 0 1-8.4 0c0-2 1.2-4 4.2-8z" /></>,
  tincan: <><ellipse cx="9" cy="10" rx="6" ry="2.4" /><path d="M3 10v11c0 1.5 2.7 2.6 6 2.6s6-1.1 6-2.6V10" /><path d="M3 14.5c2 1.4 10 1.4 12 0M3 18.5c2 1.4 10 1.4 12 0" opacity=".6" /></>,
  strips: <><path d="M18 8l11-3v3.4l-11 3z" /><path d="M18 16l11-3v3.4l-11 3z" /><path d="M18 24l11-3v3.4l-11 3z" /></>,
  valve: <><circle cx="6" cy="6" r="4" /><circle cx="6" cy="6" r="1.6" /><path d="M10 6h3M6 10v3" /></>,
  flange: <><circle cx="16" cy="16" r="11" /><circle cx="16" cy="16" r="4.6" /><circle cx="16" cy="7.6" r="1.2" /><circle cx="16" cy="24.4" r="1.2" /><circle cx="7.6" cy="16" r="1.2" /><circle cx="24.4" cy="16" r="1.2" /></>,
  plate: <><path d="M2 12l6-5h22l-6 5z" /><path d="M2 12v3.6h22V12M24 12l6-5v3.6l-6 5" /></>,
  cbar: <><rect x="2" y="2" width="26" height="6" rx="3" /></>,
  beamsm: <><path d="M4 4h24v5H19v14h9v5H4v-5h9V9H4z" /></>,
  anglesm: <><path d="M6 4h7v18h15v6H6z" /></>,
  pipesm: <><ellipse cx="16" cy="16" rx="11" ry="11" /><ellipse cx="16" cy="16" rx="6" ry="6" /></>,
  rodsm: <><rect x="2" y="12" width="28" height="7" rx="3.5" /></>,
};

function shapeOf(kind: ProductKind): ReactNode {
  const comp = COMPS[kind as CompKind];
  if (!comp) return SHAPES[kind as Exclude<ProductKind, CompKind>];
  return comp.map(([n, x, y, s], i) => (
    <g key={i} transform={`translate(${x} ${y}) scale(${s})`} strokeWidth={1.6 / s}>
      {PARTS[n] ?? (SHAPES as Record<string, ReactNode>)[n]}
    </g>
  ));
}

export function ProductIcon({ name, slug, metal, className = "h-8 w-8" }: { name: string; slug?: string; metal: string; className?: string }) {
  const kind = productKind(name, slug);
  // The metal itself (its world price, an ingot of it): the coloured ingot with the chemical symbol, as on the home page.
  if (!kind || kind === "world" || kind === "ingot") return <MetalIcon slug={metal} className={className} />;
  return (
    <svg viewBox="0 0 32 32" className={`shrink-0 ${className}`} fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden focusable="false">
      {shapeOf(kind)}
    </svg>
  );
}
