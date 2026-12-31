import { NextResponse, type NextRequest } from "next/server";
import { getEntitlements } from "@/lib/prices";
import { buildExport } from "@/lib/export-data";
import { buildPdf } from "@/lib/export-pdf";
import { buildXlsx } from "@/lib/export-xlsx";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

/**
 * Download one product group's prices as PDF or Excel: `GET /api/prices-export?group=12&format=pdf&locale=fa`,
 * or the world prices: `?market=global[&metal=copper]`.
 * Silver and Gold only (feature `prices.export`, checked by the Go API's matrix); the rows are what /v1/prices gives this
 * member, so the file never holds more than the site shows them. Anyone else gets 403 and no data.
 */
export async function GET(req: NextRequest) {
  const q = req.nextUrl.searchParams;
  const group = Number(q.get("group"));
  const format = q.get("format");
  const locale = q.get("locale") === "en" ? "en" : "fa";
  const world = q.get("market") === "global";
  const metal = q.get("metal") ?? undefined;
  if ((!world && (!Number.isInteger(group) || group <= 0)) || (metal && !/^[a-z-]{2,20}$/.test(metal)) || (format !== "pdf" && format !== "xlsx")) return NextResponse.json({ error: "bad request" }, { status: 400 });
  const ent = await getEntitlements();
  if (!ent?.features["prices.export"]) return NextResponse.json({ error: "plan required" }, { status: 403, headers: { "Cache-Control": "no-store" } });
  const data = await buildExport(locale, world ? { world: true, metal } : { group });
  if (!data) return NextResponse.json({ error: "not found" }, { status: 404, headers: { "Cache-Control": "no-store" } });
  const body = format === "pdf" ? await buildPdf(data) : await buildXlsx(data);
  const name = `alanfelez-prices-${world ? `world${metal ? `-${metal}` : ""}` : group}-${new Date().toISOString().slice(0, 10)}.${format}`;
  return new NextResponse(new Uint8Array(body), {
    headers: {
      "Content-Type": format === "pdf" ? "application/pdf" : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      "Content-Disposition": `attachment; filename="${name}"`,
      "Cache-Control": "no-store",
    },
  });
}
