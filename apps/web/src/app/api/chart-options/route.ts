import { slotGroups } from "@/lib/chart-picker";

// The products of the chart's compare slots, loaded by the page after it is up (so its HTML stays small). Names only; locked products are
// marked, never their data. It depends on the caller's plan, so it is cached in the browser only (`private`).
// Gzipped here: Next does not compress route handler responses behind the proxy (365 KB of JSON became 30 KB).
export async function GET(req: Request) {
  const locale = new URL(req.url).searchParams.get("locale") === "en" ? "en" : "fa";
  const json = JSON.stringify({ groups: await slotGroups(locale) });
  const headers: Record<string, string> = { "Content-Type": "application/json", "Cache-Control": "private, max-age=30", Vary: "Accept-Encoding" };
  if (!(req.headers.get("accept-encoding") ?? "").includes("gzip")) return new Response(json, { headers });
  const body = new Blob([json]).stream().pipeThrough(new CompressionStream("gzip"));
  return new Response(body, { headers: { ...headers, "Content-Encoding": "gzip" } });
}
