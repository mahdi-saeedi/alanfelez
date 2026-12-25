"use client";

import { useEffect, useState } from "react";
import { usePathname, useSearchParams } from "next/navigation";

/**
 * A top bar and a small «loading» note from the click on a link until the new page is there (owner, 2026-12-24: the price
 * filters looked dead while the next list loaded). Not a `loading.tsx`: that would start the answer before the page knows
 * whether it is a redirect or a 404. It must sit inside <Suspense> (useSearchParams).
 */
export function NavProgress({ label }: { label: string }) {
  const here = `${usePathname()}?${useSearchParams().toString()}`;
  const [from, setFrom] = useState<string | null>(null);
  // Pending only while the address is still the one the click happened on; arriving anywhere else ends it.
  const pending = from === here;

  useEffect(() => {
    const onClick = (e: MouseEvent) => {
      if (e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      const a = (e.target as Element | null)?.closest?.("a[href]") as HTMLAnchorElement | null;
      if (!a || a.hasAttribute("download") || (a.target && a.target !== "_self")) return;
      const to = new URL(a.href, window.location.href);
      const now = window.location;
      if (to.origin !== now.origin || (to.pathname === now.pathname && to.search === now.search)) return;
      setFrom(`${now.pathname}?${new URLSearchParams(now.search).toString()}`);
    };
    const reset = () => setFrom(null); // back from the browser's page cache
    document.addEventListener("click", onClick, true); // capture: Next's <Link> stops the event's default later
    window.addEventListener("pageshow", reset);
    return () => {
      document.removeEventListener("click", onClick, true);
      window.removeEventListener("pageshow", reset);
    };
  }, []);

  useEffect(() => {
    if (from === null) return;
    // Arrived: forget it, so going back to that address later does not show the bar again. The timer covers a lost click.
    const t = setTimeout(() => setFrom(null), pending ? 20_000 : 0);
    return () => clearTimeout(t);
  }, [from, pending]);

  if (!pending) return null;
  return (
    <div role="status" className="pointer-events-none fixed inset-x-0 top-0 z-[100]">
      <div className="h-1 w-full animate-pulse bg-gold" />
      <div className="mx-auto mt-2 flex w-fit items-center gap-2 rounded-full bg-graphite px-4 py-2 text-sm font-bold text-white shadow-card">
        <span aria-hidden className="h-4 w-4 animate-spin rounded-full border-2 border-white/30 border-t-gold" />
        {label}
      </div>
    </div>
  );
}
