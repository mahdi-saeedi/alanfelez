import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useGetLocale, useTranslate } from "@refinedev/core";
import { formatDate, type Locale } from "@alanfelez/ui/format";
import { api, currentRoles, errorText, unwrap } from "../api";
import { Button, Card, Field, Input, Notice } from "./ui";

/**
 * The brsapi.ir key for automatic world prices (owner, 2026-12-24). Admin only. The key is write-only: the API never
 * sends it back, so the field starts empty.
 */
export function WorldPriceKeyCard() {
  const t = useTranslate();
  const locale = useGetLocale()() as Locale;
  const qc = useQueryClient();
  const roles = useQuery({ queryKey: ["roles"], queryFn: currentRoles });
  const admin = (roles.data ?? []).includes("admin");
  const state = useQuery({
    queryKey: ["admin", "world-price-key"],
    queryFn: async () => unwrap(await api.GET("/v1/admin/world-price-key", {})),
    enabled: admin,
    refetchInterval: 15_000,
  });
  const [key, setKey] = useState("");
  const save = useMutation({
    mutationFn: async (value: string) => unwrap(await api.PUT("/v1/admin/world-price-key", { body: { key: value } })),
    onSuccess: (r) => {
      setKey("");
      qc.setQueryData(["admin", "world-price-key"], r);
    },
  });
  if (!admin) return null;
  const s = state.data;
  return (
    <form
      className="mb-6 max-w-xl"
      autoComplete="off"
      onSubmit={(e) => {
        e.preventDefault();
        if (key.trim()) save.mutate(key.trim());
      }}
    >
      <Card className="space-y-3 p-4">
        <h2 className="font-bold">{t("worldPrice.title")}</h2>
        <p className="text-sm text-text-2">{t("worldPrice.hint")}</p>
        <Field label={t("worldPrice.field")}>
          <Input dir="ltr" type="password" autoComplete="new-password" value={key} onChange={(e) => setKey(e.target.value)} className="w-full" />
        </Field>
        {s && (
          <p className="text-sm text-text-2">
            {s.configured ? t("worldPrice.saved") : t("worldPrice.notSaved")}
            {s.lastPointAt ? ` ${t("worldPrice.lastPrice")} ${formatDate(s.lastPointAt, locale, true)}` : ""}
          </p>
        )}
        {s?.configured && s.lastRunOk === false && <Notice tone="error">{t("worldPrice.failed")} {s.lastError}</Notice>}
        {state.isError && <Notice tone="error">{errorText(state.error, t)}</Notice>}
        {save.isError && <Notice tone="error">{errorText(save.error, t)}</Notice>}
        {save.isSuccess && <Notice tone="ok">{t("common.saved")}</Notice>}
        <div className="flex gap-2">
          <Button tone="gold" type="submit" disabled={save.isPending || !key.trim()}>{save.isPending ? t("common.saving") : t("common.save")}</Button>
          {s?.configured && (
            <Button type="button" disabled={save.isPending} onClick={() => save.mutate("")}>{t("worldPrice.remove")}</Button>
          )}
        </div>
      </Card>
    </form>
  );
}
