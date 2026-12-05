"use client";

import { createContext, useContext, useEffect, useRef, useState, type ReactNode } from "react";
import type { Schemas } from "@alanfelez/api-client";
import type { Member } from "@/lib/ticker";

type Row = Schemas["PriceRow"];
type Event = Schemas["PriceEvent"];

export type Live = {
  price: Schemas["Price"];
  change?: Schemas["PriceChange"];
  observedAt: string;
  /** Direction of the last live move, for a short highlight. */
  flash?: "up" | "down";
  /** Increments on every live update of this series (restarts the highlight animation). */
  tick: number;
};

type State = { live: Record<string, Live>; connected: boolean };
const Ctx = createContext<State>({ live: {}, connected: false });

/** The series the layout starts with: the ticker's (see lib/ticker.ts), as compact members with the unit of their entry. */
export type LiveSeed = { members: Member[]; currency: string; unit: string };

function fromSeeds(seeds: LiveSeed[]): Record<string, Live> {
  const out: Record<string, Live> = {};
  for (const { members, currency, unit } of seeds) {
    for (const [slug, amount, bp, observedAt] of members) {
      if (observedAt) out[slug] = { price: { amount, currency, unit } as Schemas["Price"], change: bp === null ? undefined : ({ bp } as Schemas["PriceChange"]), observedAt, tick: 0 };
    }
  }
  return out;
}

/**
 * Live prices for the whole page. Starts from the server-rendered rows and applies SSE events from
 * /api/prices/stream (which only carries series the user may see). EventSource reconnects by itself; every
 * (re)connect starts with a snapshot, so nothing is missed. Bursts are applied once per animation frame.
 */
export function LivePricesProvider({ initial, children }: { initial: LiveSeed[]; children: ReactNode }) {
  const [state, setState] = useState<State>(() => ({ live: fromSeeds(initial), connected: true })); // «Reconnecting…» only after a real connection error, not while the first connection opens
  const pending = useRef<Event[]>([]);
  const frame = useRef<number | null>(null);

  useEffect(() => {
    const es = new EventSource("/api/prices/stream");
    const flush = () => {
      frame.current = null;
      const batch = pending.current;
      pending.current = [];
      setState((s) => {
        const live = { ...s.live };
        for (const ev of batch) {
          const prev = live[ev.series];
          if (prev && prev.observedAt > ev.observedAt) continue; // out of order
          const moved = prev ? BigInt(ev.price.amount) - BigInt(prev.price.amount) : 0n;
          live[ev.series] = {
            price: ev.price,
            change: ev.change,
            observedAt: ev.observedAt,
            flash: moved > 0n ? "up" : moved < 0n ? "down" : prev?.flash,
            tick: (prev?.tick ?? 0) + (moved !== 0n ? 1 : 0),
          };
        }
        return { live, connected: true };
      });
    };
    es.addEventListener("price", (e) => {
      pending.current.push(JSON.parse((e as MessageEvent<string>).data) as Event);
      frame.current ??= requestAnimationFrame(flush);
    });
    es.onopen = () => setState((s) => ({ ...s, connected: true }));
    es.onerror = () => setState((s) => ({ ...s, connected: false }));
    return () => {
      es.close();
      if (frame.current !== null) cancelAnimationFrame(frame.current);
    };
  }, []);

  return <Ctx.Provider value={state}>{children}</Ctx.Provider>;
}

/**
 * The live value of a series. Pass the server-rendered row as fallback: rows that aren't in the page-wide initial set
 * (the layout only preloads base series) show their server value until the stream sends one.
 */
export function useLive(slug: string, fallback?: Row): Live | undefined {
  const live = useContext(Ctx).live[slug];
  // A seed of the layout's compact feed carries only the change in basis points (see fromSeeds): a row of the page that is the same moment brings the full change (amount) too.
  if (live && live.change && live.change.amount === undefined && fallback?.change && fallback.observedAt === live.observedAt) return { ...live, change: fallback.change };
  if (live || !fallback?.price || !fallback.observedAt) return live;
  return { price: fallback.price, change: fallback.change, observedAt: fallback.observedAt, tick: 0 };
}

/** Every live value of the page by series slug (for numbers made of several series, like the ticker's IME averages). */
export function useLiveMap(): Record<string, Live> {
  return useContext(Ctx).live;
}

export function useLiveConnected(): boolean {
  return useContext(Ctx).connected;
}
