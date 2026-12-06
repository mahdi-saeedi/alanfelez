"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";

/** How often an open page asks whether its sign-in is still alive. With the renewal margin this notices an ended session in ~25 s. */
const PING_MS = 10_000;

/**
 * Rendered only for signed-in visitors. Keeps asking /api/session/ping (which makes the proxy renew the Keycloak token), so a device
 * that the 2-device limit signed out learns it within seconds even if nobody clicks anything. When the session is over it reloads
 * the page's data: the header then shows «ورود شما به پایان رسیده» and the page turns into the guest view. It pauses while the tab
 * is hidden and asks again the moment the tab is shown.
 */
export function SessionWatch() {
  const router = useRouter();
  useEffect(() => {
    let stopped = false;
    const ping = async () => {
      if (stopped || document.hidden) return;
      try {
        const res = await fetch("/api/session/ping", { cache: "no-store", credentials: "same-origin" });
        const body = (await res.json()) as { ended?: boolean };
        if (body.ended && !stopped) {
          stopped = true;
          router.refresh();
        }
      } catch {
        // offline or a hiccup: try again at the next tick
      }
    };
    const id = setInterval(ping, PING_MS);
    const onShow = () => void ping();
    document.addEventListener("visibilitychange", onShow);
    return () => {
      stopped = true;
      clearInterval(id);
      document.removeEventListener("visibilitychange", onShow);
    };
  }, [router]);
  return null;
}
