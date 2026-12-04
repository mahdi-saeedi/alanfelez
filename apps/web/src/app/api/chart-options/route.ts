import { slotGroups } from "@/lib/chart-picker";

// The products of the chart's compare slots, loaded by the page after it is up (so its HTML stays small). Names only; locked products are
// marked, never their data. It depends on the caller's plan, so it is cached in the browser only (`private`).
export async function GET(req: Request) {
  const locale = new URL(req.url).searchParams.get("locale") === "en" ? "en" : "fa";
  const groups = await slotGroups(locale);
  return Response.json({ groups }, { headers: { "Cache-Control": "private, max-age=30" } });
}
