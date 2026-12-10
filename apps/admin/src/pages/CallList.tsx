import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useGetLocale, useTranslate } from "@refinedev/core";
import { Link } from "react-router";
import { formatDate, formatNumber, type Locale } from "@alanfelez/ui/format";
import type { components } from "@alanfelez/api-client";
import { api, errorText, unwrap } from "../api";
import { Badge, Button, Card, Input, Notice, Page, Select, Td, Th } from "./ui";
import { DayPicker, downloadCsv, noonOf, todayTehran } from "./dates";

type Tab = "bought" | "ending" | "nobuy";
type Item = components["schemas"]["CallListItem"];
type Outcome = components["schemas"]["CallOutcome"];
const OUTCOMES: Outcome[] = ["answered", "no_answer", "will_renew", "wont_renew", "call_back"];
const DEFAULT_DAYS: Record<Tab, string> = { bought: "15", ending: "3", nobuy: "3" };
const DAY_CHOICES: Record<Tab, string[]> = { bought: ["1", "3", "7", "15", "30"], ending: ["1", "3", "7", "14"], nobuy: ["1", "3", "7"] };

/**
 * «لیست تماس» (owner, 2026-12-10): the people sales should call today: who bought N days ago (their opinion), whose plan ends
 * in N days (will they renew?), who signed up and never bought. Thursday's list also holds Friday's. Excel (CSV) export,
 * one-click copy of the mobiles, and the call result is saved as a customer note.
 */
export function CallListPage() {
  const t = useTranslate();
  const locale = useGetLocale()() as Locale;
  const [tab, setTab] = useState<Tab>("bought");
  const [days, setDays] = useState(DEFAULT_DAYS.bought);
  const [day, setDay] = useState(todayTehran());
  const [msg, setMsg] = useState("");
  const [exportError, setExportError] = useState<unknown>(null);
  const query = { tab, days: Number(days), date: day };
  const list = useQuery({
    queryKey: ["admin", "call-list", tab, days, day],
    queryFn: async () => unwrap(await api.GET("/v1/admin/call-list", { params: { query } })).items,
  });
  const pick = (next: Tab) => { setTab(next); setDays(DEFAULT_DAYS[next]); setMsg(""); };
  const copy = async (numbers: string[], count = numbers.length) => {
    await navigator.clipboard.writeText(numbers.join("\n"));
    setMsg(t("call.copied", { n: formatNumber(count, locale) }));
  };
  const items = list.data ?? [];
  return (
    <Page title={t("call.title")} hint={t("call.hint")}>
      <div className="flex flex-wrap items-center gap-2">
        {(["bought", "ending", "nobuy"] as const).map((k) => (
          <Button key={k} type="button" tone={tab === k ? "gold" : "ghost"} onClick={() => pick(k)}>{t(`call.tab.${k}`)}</Button>
        ))}
      </div>
      <div className="flex flex-wrap items-end gap-3">
        <label className="space-y-1 text-xs text-text-2">
          <span className="block">{t(`call.days.${tab}`, { n: "N" })}</span>
          <Select value={days} onChange={(e) => setDays(e.target.value)}>
            {DAY_CHOICES[tab].map((d) => <option key={d} value={d}>{t(`call.days.${tab}`, { n: formatNumber(Number(d), locale) })}</option>)}
          </Select>
        </label>
        <label className="space-y-1 text-xs text-text-2">
          <span className="block">{t("call.day")}</span>
          <DayPicker value={day} onChange={setDay} locale={locale} label={t("call.day")} max={todayTehran()} />
        </label>
        <span className="flex-1" />
        <b className="text-sm">{t("call.count", { n: formatNumber(items.length, locale) })}</b>
        <Button type="button" tone="ghost" disabled={!items.length} onClick={() => void copy(items.map((i) => i.mobile))}>📋 {t("call.copyAll")}</Button>
        <Button type="button" tone="gold" disabled={!items.length}
          onClick={() => { setExportError(null); downloadCsv("/v1/admin/call-list/export", { ...Object.fromEntries(Object.entries(query).map(([k, v]) => [k, String(v)])) }, "call-list.csv").catch(setExportError); }}>
          ⬇ {t("act.export")}
        </Button>
      </div>
      {msg && <Notice tone="ok">{msg}</Notice>}
      {exportError != null && <Notice tone="error">{errorText(exportError, t)}</Notice>}
      {list.isError && <Notice tone="error">{errorText(list.error, t)}</Notice>}
      <Card>
        <table className="w-full text-sm">
          <thead className="border-b border-border bg-surface-2">
            <tr><Th>{t("call.person")}</Th>{tab !== "nobuy" && <Th>{t("call.plan")}</Th>}<Th>{t("call.when")}</Th><Th>{t("call.last")}</Th><Th>{t("call.result")}</Th></tr>
          </thead>
          <tbody className="divide-y divide-border">
            {items.length === 0 && !list.isPending && <tr><Td className="text-text-2">{t("call.empty")}</Td></tr>}
            {items.map((i) => <Row key={`${i.userId}-${i.plan ?? ""}-${i.eventDay}`} item={i} tab={tab} locale={locale} onCopy={(m) => void copy([m], 1)} />)}
          </tbody>
        </table>
      </Card>
    </Page>
  );
}

function Row({ item: i, tab, locale, onCopy }: { item: Item; tab: Tab; locale: Locale; onCopy: (mobile: string) => void }) {
  const t = useTranslate();
  const qc = useQueryClient();
  const [outcome, setOutcome] = useState<Outcome | "">("");
  const [comment, setComment] = useState("");
  const save = useMutation({
    mutationFn: async () => unwrap(await api.POST("/v1/admin/users/{id}/notes", {
      params: { path: { id: i.userId } },
      body: { body: comment.trim() || t(`call.out.${outcome as Outcome}`), outcome: outcome as Outcome },
    })),
    onSuccess: () => { setOutcome(""); setComment(""); void qc.invalidateQueries({ queryKey: ["admin", "call-list"] }); void qc.invalidateQueries({ queryKey: ["admin", "notes", i.userId] }); },
  });
  const when = tab === "ending" ? i.endsAt : tab === "bought" ? i.startsAt : i.createdAt;
  return (
    <tr className="align-top">
      <Td>
        <div className="flex flex-wrap items-center gap-2">
          <b>{i.name || "—"}</b>
          {i.fromFriday && <Badge tone="gold">{t("call.fromFriday")}</Badge>}
          {i.renewed && <Badge tone="green">{t("call.renewed")}</Badge>}
        </div>
        <div className="flex items-center gap-2 text-xs text-text-2">
          <a href={`tel:${i.mobile}`} dir="ltr">{i.mobile}</a>
          <button type="button" className="text-gold-dark" onClick={() => onCopy(i.mobile)}>{t("call.copy")}</button>
        </div>
        <div className="text-xs text-text-3">{[i.company, i.province, i.metals.map((m) => t(`signup.metal.${m}`, m)).join(locale === "fa" ? "، " : ", ")].filter(Boolean).join(" · ")}</div>
        <Link to={`/activity/${i.userId}`} className="text-xs font-bold text-gold-dark">{t("users.activity")}</Link>
      </Td>
      {tab !== "nobuy" && (
        <Td className="text-xs">
          <Badge tone={i.plan === "gold" ? "gold" : "gray"}>{t(`plan.${i.plan ?? "free"}`)}</Badge>
          {i.amountRial ? <div className="mt-1 text-text-2">{formatNumber(Math.round(i.amountRial / 10), locale)}</div> : null}
        </Td>
      )}
      <Td className="text-xs text-text-2">{when ? formatDate(when, locale, true) : formatDate(noonOf(i.eventDay), locale)}</Td>
      <Td className="max-w-xs text-xs text-text-2">
        {i.lastNote ? (
          <>
            {i.lastOutcome && <Badge tone="gray">{t(`call.out.${i.lastOutcome}`)}</Badge>}
            <p className="whitespace-pre-wrap leading-6">{i.lastNote}</p>
            <span className="text-text-3">{i.lastNoteBy} · {i.lastNoteAt ? formatDate(i.lastNoteAt, locale) : ""}</span>
          </>
        ) : "—"}
      </Td>
      <Td>
        <form className="flex min-w-56 flex-col gap-1" onSubmit={(e) => { e.preventDefault(); if (outcome) save.mutate(); }}>
          <Select value={outcome} onChange={(e) => setOutcome(e.target.value as Outcome | "")} aria-label={t("call.result")}>
            <option value="">{t("call.choose")}</option>
            {OUTCOMES.map((o) => <option key={o} value={o}>{t(`call.out.${o}`)}</option>)}
          </Select>
          <Input value={comment} maxLength={2000} placeholder={t("call.comment")} onChange={(e) => setComment(e.target.value)} />
          <Button tone="gold" type="submit" disabled={!outcome || save.isPending}>{t("call.save")}</Button>
          {save.isSuccess && <span className="text-xs text-green-700">{t("call.saved")}</span>}
          {save.isError && <span className="text-xs text-red-700">{errorText(save.error, t)}</span>}
        </form>
      </Td>
    </tr>
  );
}
