import { Fragment, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { useGetLocale, useTranslate } from "@refinedev/core";
import { Link } from "react-router";
import { formatDate, formatNumber, type Locale } from "@alanfelez/ui/format";
import { api, canGrant, currentRoles, errorText, unwrap } from "../api";
import { Badge, Button, Card, Input, Notice, Page, Td, Th } from "./ui";
import { RangePicker, type Range, lastDays } from "./dates";

/**
 * Two dashboard watchers (owner, 2026-12-10): a banner when a price source has gone stale (the sources list already says
 * which), and a card with what is left of the SMS credit (sign-in codes stop when it runs out).
 */
export function DashboardWatch() {
  const t = useTranslate();
  const locale = useGetLocale()() as Locale;
  const sources = useQuery({ queryKey: ["admin", "sources"], queryFn: async () => unwrap(await api.GET("/v1/admin/sources", {})).items, refetchInterval: 120_000 });
  const credit = useQuery({ queryKey: ["admin", "sms-credit"], queryFn: async () => unwrap(await api.GET("/v1/admin/sms-credit", {})), refetchInterval: 300_000 });
  const stale = (sources.data ?? []).filter((s) => s.stale);
  const c = credit.data;
  const sep = locale === "fa" ? "، " : ", ";
  return (
    <>
      {stale.length > 0 && (
        <Notice tone="warn">
          <b>{t("watch.stale", { n: formatNumber(stale.length, locale) })}</b>{" "}
          {stale.map((s) => `${s.name}${s.lastPointAt ? ` (${formatDate(s.lastPointAt, locale, true)})` : ""}`).join(sep)}{" "}
          <Link to="/sources" className="font-bold underline">{t("watch.openSources")}</Link>
        </Notice>
      )}
      {c?.configured && (
        <Card className="flex flex-wrap items-center gap-3 p-4">
          <h2 className="text-sm font-bold">{t("watch.smsCredit")}</h2>
          {c.error ? (
            <Badge tone="red">{t("watch.smsUnknown")}</Badge>
          ) : (
            <>
              <b className={`text-lg tabular-nums ${(c.credit ?? 0) <= 0 ? "text-down" : ""}`}>{formatNumber(c.credit ?? 0, locale)}</b>
              {(c.credit ?? 0) <= 0 && <Badge tone="red">{t("watch.smsEmpty")}</Badge>}
            </>
          )}
          <span className="text-xs text-text-3">{t("watch.smsNote")}</span>
        </Card>
      )}
    </>
  );
}

const PAGE = 100;

/** The audit log (admin only): who did what and when, newest first, with filters and paging. */
export function AuditLogPage() {
  const t = useTranslate();
  const locale = useGetLocale()() as Locale;
  const roles = useQuery({ queryKey: ["roles"], queryFn: currentRoles });
  const [range, setRange] = useState<Range>(lastDays(7));
  const [actor, setActor] = useState("");
  const [action, setAction] = useState("");
  const [page, setPage] = useState(0);
  const [open, setOpen] = useState<number | null>(null);
  const admin = canGrant(roles.data ?? []);
  const q = useQuery({
    enabled: admin,
    queryKey: ["admin", "audit-log", range, actor, action, page],
    queryFn: async () => unwrap(await api.GET("/v1/admin/audit-log", {
      params: { query: { from: range.from, to: range.to, ...(actor ? { actor } : {}), ...(action ? { action } : {}), limit: PAGE, offset: page * PAGE } },
    })),
  });
  if (roles.isSuccess && !admin) return <Page title={t("audit.title")}><Notice tone="warn">{t("staff.adminOnly")}</Notice></Page>;
  const total = q.data?.total ?? 0;
  const pages = Math.max(1, Math.ceil(total / PAGE));
  const reset = <T,>(set: (v: T) => void) => (v: T) => { set(v); setPage(0); };
  return (
    <Page title={t("audit.title")} hint={t("audit.hint")}>
      <div className="flex flex-wrap items-end gap-3">
        <RangePicker value={range} onChange={reset(setRange)} locale={locale} />
        <label className="space-y-1 text-xs text-text-2">
          <span className="block">{t("audit.actor")}</span>
          <Input value={actor} onChange={(e) => reset(setActor)(e.target.value.trim())} className="w-40" />
        </label>
        <label className="space-y-1 text-xs text-text-2">
          <span className="block">{t("audit.action")}</span>
          <Input dir="ltr" placeholder="price. · subscription. · customer." value={action} onChange={(e) => reset(setAction)(e.target.value.trim())} className="w-56" />
        </label>
        <span className="flex-1" />
        <b className="text-sm">{t("audit.total", { n: formatNumber(total, locale) })}</b>
      </div>
      {q.isError && <Notice tone="error">{errorText(q.error, t)}</Notice>}
      <Card>
        <table className="w-full text-sm">
          <thead className="bg-surface-2"><tr><Th>{t("audit.when")}</Th><Th>{t("audit.actor")}</Th><Th>{t("audit.action")}</Th><Th>{t("audit.entity")}</Th><Th /></tr></thead>
          <tbody className="divide-y divide-border">
            {q.data?.items.length === 0 && <tr><Td className="text-text-2">{t("table.empty")}</Td></tr>}
            {q.data?.items.map((e) => (
              <Fragment key={e.id}>
                <tr>
                  <Td className="text-xs text-text-2">{formatDate(e.at, locale, true)}</Td>
                  <Td>{e.actorName || "—"}</Td>
                  <Td dir="ltr" className="font-mono text-xs">{e.action}</Td>
                  <Td dir="ltr" className="text-xs text-text-2">{e.entity}{e.entityId ? ` · ${e.entityId}` : ""}</Td>
                  <Td>{Object.keys(e.data).length > 0 && <button type="button" className="text-xs font-bold text-gold-dark" onClick={() => setOpen(open === e.id ? null : e.id)}>{open === e.id ? t("audit.hide") : t("audit.details")}</button>}</Td>
                </tr>
                {open === e.id && <tr><Td className="bg-surface-2" dir="ltr"><pre className="whitespace-pre-wrap break-all text-xs">{JSON.stringify(e.data, null, 2)}</pre></Td></tr>}
              </Fragment>
            ))}
          </tbody>
        </table>
      </Card>
      <div className="flex items-center justify-center gap-3 text-sm">
        <Button type="button" tone="ghost" disabled={page === 0} onClick={() => setPage(page - 1)}>‹</Button>
        <span>{formatNumber(page + 1, locale)} / {formatNumber(pages, locale)}</span>
        <Button type="button" tone="ghost" disabled={page + 1 >= pages} onClick={() => setPage(page + 1)}>›</Button>
      </div>
    </Page>
  );
}
