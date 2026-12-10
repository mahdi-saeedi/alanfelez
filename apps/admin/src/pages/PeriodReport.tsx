import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { useGetLocale, useTranslate } from "@refinedev/core";
import { formatNumber, formatToman, type Locale } from "@alanfelez/ui/format";
import { api, errorText, unwrap } from "../api";
import { Button, Card, Notice, Page, Td, Th } from "./ui";
import { Bar, RangePicker, type Range, downloadCsv, lastDays, metalColor } from "./dates";

/**
 * «گزارش دوره‌ای» (owner, 2026-12-10): a period the staff picks by hand: sign-ups, buyers per plan (new or renewal), revenue,
 * and what was looked at most (metals, sections), with one Excel file that has a sheet for each.
 */
export function PeriodReportPage() {
  const t = useTranslate();
  const locale = useGetLocale()() as Locale;
  const [range, setRange] = useState<Range>(lastDays(30));
  const [exportError, setExportError] = useState<unknown>();
  const [exporting, setExporting] = useState(false);
  const rep = useQuery({
    queryKey: ["admin", "period-report", range],
    queryFn: async () => unwrap(await api.GET("/v1/admin/period-report", { params: { query: { from: range.from, to: range.to } } })),
  });
  const an = useQuery({
    queryKey: ["admin", "analytics", range],
    queryFn: async () => unwrap(await api.GET("/v1/admin/analytics", { params: { query: { from: range.from, to: range.to } } })),
  });
  const n = (v: number) => formatNumber(v, locale);
  const toman = (rial: number) => formatToman(String(rial), locale);
  const r = rep.data;
  const metals = (an.data?.metals ?? []).filter((m) => m.views > 0);
  const sections = (an.data?.sections ?? [])
    .map((s) => ({ ...s, total: s.guest.views + s.free.views + s.paid.views }))
    .sort((a, b) => b.total - a.total)
    .slice(0, 8);
  const exportXlsx = () => {
    setExportError(undefined);
    setExporting(true);
    downloadCsv("/v1/admin/period-report/export", { from: range.from, to: range.to }, `report-${range.from}_${range.to}.xlsx`)
      .catch(setExportError)
      .finally(() => setExporting(false));
  };
  return (
    <Page title={t("pr.title")} hint={t("pr.hint")}>
      <div className="flex flex-wrap items-center gap-3">
        <RangePicker value={range} onChange={setRange} locale={locale} />
        <span className="flex-1" />
        <Button type="button" tone="gold" disabled={exporting || !r} onClick={exportXlsx}>{t("pr.export")}</Button>
      </div>
      <p className="text-xs text-text-3">{t("pr.sheets")}</p>
      {exportError !== undefined && <Notice tone="error">{errorText(exportError, t)}</Notice>}
      {(rep.isError || an.isError) && <Notice tone="error">{errorText(rep.error ?? an.error, t)}</Notice>}
      {r && (
        <>
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
            <Kpi label={t("pr.signups")} value={n(r.signups)} />
            <Kpi label={t("pr.buyers")} value={n(r.buyers)} sub={t("pr.buyersSub")} />
            <Kpi label={t("pr.orders")} value={n(r.orders)} />
            <Kpi label={t("pr.revenue")} value={toman(r.revenueRial)} />
            <Kpi label={t("pr.refunds")} value={toman(r.refundsRial)} />
          </div>
          <Card>
            <h2 className="p-3 font-bold">{t("pr.plans")}</h2>
            <table className="w-full text-sm">
              <thead className="bg-surface-2"><tr><Th>{t("pr.plan")}</Th><Th>{t("pr.kind")}</Th><Th>{t("pr.ordersCol")}</Th><Th>{t("pr.buyersCol")}</Th><Th>{t("pr.amount")}</Th></tr></thead>
              <tbody className="divide-y divide-border">
                {r.plans.length === 0 && <tr><Td className="text-text-2">{t("pr.noOrders")}</Td></tr>}
                {r.plans.map((p) => (
                  <tr key={`${p.plan}-${p.kind}`}>
                    <Td>{t(`plan.${p.plan}`, p.plan)}</Td><Td>{t(`pr.kind.${p.kind}`, p.kind)}</Td>
                    <Td>{n(p.orders)}</Td><Td>{n(p.buyers)}</Td><Td>{toman(p.amountRial)}</Td>
                  </tr>
                ))}
              </tbody>
            </table>
          </Card>
        </>
      )}
      <div className="grid gap-4 md:grid-cols-2">
        <Card className="space-y-2 p-4">
          <h2 className="font-bold">{t("pr.metals")}</h2>
          {metals.length === 0 && <p className="text-sm text-text-3">—</p>}
          {metals.map((m) => (
            <Bar key={m.metal} label={m.name} value={m.views} max={metals[0]?.views ?? 1} color={metalColor(m.metal)} text={`${n(m.views)} ${t("pr.views")} · ${n(m.visitors)} ${t("pr.visitors")}`} />
          ))}
        </Card>
        <Card className="space-y-2 p-4">
          <h2 className="font-bold">{t("pr.sections")}</h2>
          {sections.length === 0 && <p className="text-sm text-text-3">—</p>}
          {sections.map((s) => (
            <Bar key={s.section} label={t(`section.${s.section}`, s.section)} value={s.total} max={sections[0]?.total ?? 1} color="#c9a227" text={`${n(s.total)} ${t("pr.views")} · ${n(s.visitors)} ${t("pr.visitors")}`} />
          ))}
        </Card>
      </div>
    </Page>
  );
}

function Kpi({ label, value, sub }: { label: string; value: string; sub?: string }) {
  return (
    <Card className="p-4">
      <div className="text-xs text-text-2">{label}</div>
      <div className="mt-1 text-xl font-extrabold">{value}</div>
      {sub && <div className="text-xs text-text-3">{sub}</div>}
    </Card>
  );
}
