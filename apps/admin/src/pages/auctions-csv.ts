/**
 * Bulk entry of auctions from Excel (owner, 2026-12-14): download a sample file, write one auction per row, upload it, see
 * a preview, confirm. Plain helpers (no React) so they can be tested on their own. The rows are sent one by one to the
 * normal «add auction» endpoint, so every rule and the audit log are the same as for the form.
 */
import type { Schemas } from "@alanfelez/api-client";
import { jalaliMonthDays, tehranToUTC } from "@alanfelez/ui/jalali";
import { normalizeDigits } from "../amount";

type Input = Schemas["AdminAuctionInput"];

/** Column titles of the file, in order. The upload finds each column by its title, so columns may be moved. */
export const AUCTION_HEADER = [
  "عنوان", "فلز", "دسته", "مقدار", "واحد", "وضعیت", "مهلت (تاریخ شمسی و ساعت)", "محل", "برگزارکننده", "توضیحات",
  "عنوان انگلیسی", "محل انگلیسی", "برگزارکننده انگلیسی", "توضیحات انگلیسی",
];
const KEYS = ["titleFa", "metal", "category", "quantity", "unit", "status", "deadline", "locationFa", "organizerFa", "detailsFa",
  "titleEn", "locationEn", "organizerEn", "detailsEn"] as const;
type Key = (typeof KEYS)[number];

const CATEGORY: Record<string, Input["category"]> = {
  "شمش و محصولات میانی": "intermediate", "شمش": "intermediate", "محصولات میانی": "intermediate", "میانی": "intermediate", intermediate: "intermediate",
  "ضایعات": "scrap", "ضایعه": "scrap", scrap: "scrap",
  "مواد اولیه معدنی": "raw", "مواد اولیه": "raw", "معدنی": "raw", raw: "raw",
};
const UNIT: Record<string, Input["unit"]> = {
  "تن": "ton", ton: "ton", t: "ton", "کیلوگرم": "kg", "کیلو": "kg", kg: "kg", "عدد": "piece", piece: "piece", pcs: "piece",
};
const STATUS: Record<string, Input["status"]> = {
  "در حال برگزاری": "open", "باز": "open", open: "open", "متوقف‌شده": "paused", "متوقف شده": "paused", "متوقف": "paused", paused: "paused",
  "پایان‌یافته": "closed", "پایان یافته": "closed", "بسته": "closed", "پایان": "closed", closed: "closed",
};

/** The sample file: the header, one filled example row (marked with # so it is ignored), UTF-8 with BOM for Excel. */
export function sampleAuctionsCsv(): string {
  const cell = (v: string) => (/[",\r\n]/.test(v) ? `"${v.replace(/"/g, '""')}"` : v);
  const example = ["# نمونه: این سطر را پاک کنید یا با # باقی بگذارید", "آلومینیوم", "ضایعات", "20", "تن", "در حال برگزاری", "1405/10/05 14:00", "تهران", "نام برگزارکننده", "", "", "", "", ""];
  return "﻿" + [AUCTION_HEADER, example].map((l) => l.map(cell).join(",")).join("\r\n") + "\r\n";
}

export type PlannedAuction = { row: number; body: Input };
export type AuctionIssue = { row: number; titleFa: string; reason: "title" | "metal" | "category" | "quantity" | "unit" | "status" | "deadline" };

/** "1405/10/05" or "1405/10/05 14:30" (Persian or Latin digits, / or -) → UTC ISO, or null if it is not a real date. */
export function parseDeadline(raw: string): string | null {
  const m = raw.trim().split(/\s+/).map(normalizeDigits).join(" ").match(/^(\d{4})[/-](\d{1,2})[/-](\d{1,2})(?:[ T]+(\d{1,2}):(\d{2}))?$/);
  if (!m) return null;
  const [year, month, day, hour = 0, minute = 0] = [m[1], m[2], m[3], m[4], m[5]].map((x) => Number(x ?? 0));
  if (year! < 1300 || year! > 1500 || month! < 1 || month! > 12 || day! < 1 || day! > jalaliMonthDays(year!, month!) || hour! > 23 || minute! > 59) return null;
  return tehranToUTC({ year: year!, month: month!, day: day! }, hour!, minute!);
}

/** Turns the file's rows into what to add and what is wrong (row numbers are the file's, the header is row 1). */
export function planAuctions(rows: string[][], metals: Schemas["Metal"][]): { planned: PlannedAuction[]; issues: AuctionIssue[] } {
  const planned: PlannedAuction[] = [];
  const issues: AuctionIssue[] = [];
  const head = (rows[0] ?? []).map((h) => h.replace(/^﻿/, "").trim());
  const col = new Map<Key, number>();
  KEYS.forEach((k, i) => {
    const at = head.indexOf(AUCTION_HEADER[i]!);
    if (at >= 0) col.set(k, at);
  });
  const metalBy = new Map<string, string>();
  for (const m of metals) { metalBy.set(m.slug.toLowerCase(), m.slug); metalBy.set(m.name.trim(), m.slug); }
  const clean = (s: string) => s.replace(/‌/g, " ").replace(/\s+/g, " ").trim().toLowerCase();
  const find = <T,>(map: Record<string, T>, v: string): T | undefined => {
    const want = clean(v);
    return Object.entries(map).find(([k]) => clean(k) === want)?.[1];
  };

  for (const [at, r] of rows.slice(1).entries()) {
    const row = at + 2;
    const get = (k: Key) => (r[col.get(k) ?? -1] ?? "").trim();
    const titleFa = get("titleFa");
    if (!titleFa || titleFa.startsWith("#")) continue;
    const bad = (reason: AuctionIssue["reason"]) => issues.push({ row, titleFa, reason });

    const metal = metalBy.get(get("metal").toLowerCase()) ?? metalBy.get(get("metal"));
    // Empty cells are fine (the notice may not say): no category = scrap, no quantity = one lot (1 piece). Only the title
    // and the metal must be there; a quantity without a unit is the one case that stays an error.
    const category = get("category") === "" ? "scrap" : find(CATEGORY, get("category"));
    const noQuantity = get("quantity") === "";
    const quantity = noQuantity ? 1 : Number(normalizeDigits(get("quantity")).replace(/,/g, ""));
    const unit = get("unit") === "" && noQuantity ? "piece" : find(UNIT, get("unit"));
    const status = get("status") === "" ? "open" : find(STATUS, get("status"));
    const deadlineRaw = get("deadline");
    const deadline = deadlineRaw === "" ? undefined : parseDeadline(deadlineRaw);

    if (titleFa.length < 2 || titleFa.length > 200) bad("title");
    else if (!metal) bad("metal");
    else if (!category) bad("category");
    else if (!Number.isInteger(quantity) || quantity < 1 || quantity > 1_000_000_000) bad("quantity");
    else if (!unit) bad("unit");
    else if (!status) bad("status");
    else if (deadline === null) bad("deadline");
    else {
      const body: Input = { titleFa, metal, category, quantity, unit, status };
      if (deadline) body.deadlineAt = deadline;
      const optional: [Key, keyof Input][] = [["locationFa", "locationFa"], ["organizerFa", "organizerFa"], ["detailsFa", "detailsFa"],
        ["titleEn", "titleEn"], ["locationEn", "locationEn"], ["organizerEn", "organizerEn"], ["detailsEn", "detailsEn"]];
      for (const [k, to] of optional) if (get(k)) (body as Record<string, unknown>)[to] = get(k);
      planned.push({ row, body });
    }
  }
  return { planned, issues };
}
