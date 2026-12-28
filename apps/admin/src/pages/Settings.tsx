import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useTranslate } from "@refinedev/core";
import type { Schemas } from "@alanfelez/api-client";
import { api, canEditSettings, currentRoles, errorText, unwrap } from "../api";
import { Button, Card, Field, Input, Notice, Page, Select } from "./ui";
import { PaymentGatewayCard } from "./PaymentGateway";

type Settings = Schemas["AdminSettings"];

type Phone = NonNullable<Settings["contact"]["phones"]>[number];
const PHONE_LABELS = ["", "ceo", "executive", "support", "sales"] as const;
const MAX_PHONES = 5;

const NETWORKS: (keyof Settings["social"])[] = ["instagram", "telegram", "whatsapp", "bale", "eitaa", "linkedin"];

/** Contact details, social links and the eNamad seal shown on the site (empty = hidden; client answer #30), and the daily SMS limits. Admin only. */
export function SettingsPage() {
  const t = useTranslate();
  const loaded = useQuery({ queryKey: ["admin", "settings"], queryFn: async () => unwrap(await api.GET("/v1/admin/settings", {})) });
  if (!loaded.data) return <p className="text-text-2">{loaded.isError ? errorText(loaded.error, t) : "…"}</p>;
  return <SettingsForm initial={loaded.data} />;
}

function SettingsForm({ initial }: { initial: Settings }) {
  const t = useTranslate();
  const qc = useQueryClient();
  const [v, setV] = useState<Settings>(initial);
  const roles = useQuery({ queryKey: ["roles"], queryFn: currentRoles });
  const writable = canEditSettings(roles.data ?? []);
  const save = useMutation({
    mutationFn: async () => unwrap(await api.PUT("/v1/admin/settings", { body: v })),
    onSuccess: (s) => qc.setQueryData(["admin", "settings"], s),
  });
  const enamad = v.enamad ?? { id: "", code: "" };
  const sms = v.sms ?? { perUserDailyToman: 50_000, dailyBudgetToman: 0 };
  // Either field also takes the whole snippet from the eNamad panel: id and Code are read out of its link.
  const setEnamad = (text: string, field: "id" | "code") => {
    const id = /[?&]id=(\d+)/.exec(text)?.[1];
    const code = /[?&]Code=([A-Za-z0-9]+)/.exec(text)?.[1];
    setV({ ...v, enamad: id && code ? { id, code } : { ...enamad, [field]: text } });
  };
  // The phone list: the old single number counts as the first row; `phone` always mirrors the first number.
  const phones: Phone[] = v.contact.phones ?? (v.contact.phone ? [{ number: v.contact.phone }] : []);
  const setPhones = (list: Phone[]) => setV({ ...v, contact: { ...v.contact, phones: list, phone: list.find((p) => p.number.trim())?.number ?? "" } });
  const contact = (k: Exclude<keyof Settings["contact"], "phones">, ltr = false) => (
    <Field label={t(`settings.contact.${k}`)}>
      <Input dir={ltr ? "ltr" : undefined} disabled={!writable} value={v.contact[k]} onChange={(e) => setV({ ...v, contact: { ...v.contact, [k]: e.target.value } })} className="w-full" />
    </Field>
  );
  return (
    <Page title={t("settings.title")} hint={t("settings.hint")}>
      <PaymentGatewayCard />
      <form
        className="max-w-3xl space-y-4"
        onSubmit={(e) => {
          e.preventDefault();
          save.mutate();
        }}
      >
        <Card className="space-y-4 p-4">
          <h2 className="font-bold">{t("settings.contactTitle")}</h2>
          <div className="grid gap-4 md:grid-cols-2">
            <div className="space-y-2 md:col-span-2">
              <span className="text-sm font-bold">{t("settings.contact.phones")}</span>
              {phones.map((ph, i) => (
                <div key={i} className="flex flex-wrap items-center gap-2">
                  <Input dir="ltr" disabled={!writable} value={ph.number} maxLength={40} placeholder="021…" onChange={(e) => setPhones(phones.map((x, j) => (j === i ? { ...x, number: e.target.value } : x)))} className="w-56" />
                  <Select disabled={!writable} value={ph.label ?? ""} onChange={(e) => setPhones(phones.map((x, j) => (j === i ? { ...x, label: e.target.value || undefined } : x)))}>
                    {PHONE_LABELS.map((l) => <option key={l} value={l}>{l ? t(`settings.phoneLabel.${l}`) : t("settings.phoneLabel.none")}</option>)}
                  </Select>
                  {writable && <Button type="button" tone="danger" onClick={() => setPhones(phones.filter((_, j) => j !== i))}>{t("settings.phone.remove")}</Button>}
                </div>
              ))}
              {writable && phones.length < MAX_PHONES && (
                <Button type="button" tone="ghost" onClick={() => setPhones([...phones, { number: "" }])}>{t("settings.phone.add")}</Button>
              )}
              <span className="block text-xs text-text-3">{t("settings.phone.hint", { max: MAX_PHONES })}</span>
            </div>
            {contact("email", true)}
            {contact("addressFa")}
            {contact("addressEn", true)}
            {contact("hoursFa")}
            {contact("hoursEn", true)}
          </div>
        </Card>
        <Card className="space-y-4 p-4">
          <h2 className="font-bold">{t("settings.socialTitle")}</h2>
          <div className="grid gap-4 md:grid-cols-2">
            {NETWORKS.map((k) => (
              <Field key={k} label={t(`settings.social.${k}`)}>
                <Input dir="ltr" disabled={!writable} placeholder={k === "whatsapp" ? "https://wa.me/98912…" : "https://"} value={v.social[k] ?? ""} onChange={(e) => setV({ ...v, social: { ...v.social, [k]: e.target.value } })} className="w-full" />
              </Field>
            ))}
          </div>
        </Card>
        <Card className="space-y-4 p-4">
          <h2 className="font-bold">{t("settings.enamadTitle")}</h2>
          <p className="text-sm text-text-2">{t("settings.enamadHint")}</p>
          <div className="grid gap-4 md:grid-cols-2">
            <Field label={t("settings.enamad.id")}>
              <Input dir="ltr" disabled={!writable} value={enamad.id} onChange={(e) => setEnamad(e.target.value, "id")} className="w-full" />
            </Field>
            <Field label={t("settings.enamad.code")}>
              <Input dir="ltr" disabled={!writable} value={enamad.code} onChange={(e) => setEnamad(e.target.value, "code")} className="w-full" />
            </Field>
          </div>
        </Card>
        <Card className="space-y-4 p-4">
          <h2 className="font-bold">{t("settings.smsTitle")}</h2>
          <p className="text-sm text-text-2">{t("settings.smsHint")}</p>
          <div className="grid gap-4 md:grid-cols-2">
            {(["perUserDailyToman", "dailyBudgetToman"] as const).map((k) => (
              <Field key={k} label={t(`settings.sms.${k}`)}>
                <Input
                  type="number" min={0} step={1000} dir="ltr" disabled={!writable} className="w-full"
                  value={sms[k]}
                  onChange={(e) => setV({ ...v, sms: { ...sms, [k]: Math.max(0, Math.floor(Number(e.target.value) || 0)) } })}
                />
              </Field>
            ))}
          </div>
        </Card>
        {save.isError && <Notice tone="error">{errorText(save.error, t)}</Notice>}
        {save.isSuccess && <Notice tone="ok">{t("common.saved")}</Notice>}
        {writable ? (
          <Button tone="gold" type="submit" disabled={save.isPending}>{save.isPending ? t("common.saving") : t("common.save")}</Button>
        ) : (
          roles.isSuccess && <Notice tone="warn">{t("settings.adminOnly")}</Notice>
        )}
      </form>
    </Page>
  );
}
