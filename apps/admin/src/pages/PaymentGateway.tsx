import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useTranslate } from "@refinedev/core";
import { api, errorText, unwrap } from "../api";
import { Button, Card, Field, Input, Notice } from "./ui";

/**
 * The payment gateway's merchant code (owner, 2026-12-28). Shown on the Settings page, which is admin only. The code is
 * write-only: the API never sends it back, so the field starts empty.
 */
export function PaymentGatewayCard() {
  const t = useTranslate();
  const qc = useQueryClient();
  const state = useQuery({ queryKey: ["admin", "payment-gateway"], queryFn: async () => unwrap(await api.GET("/v1/admin/payment-gateway", {})) });
  const [code, setCode] = useState("");
  const save = useMutation({
    mutationFn: async (merchant: string) => unwrap(await api.PUT("/v1/admin/payment-gateway", { body: { merchant } })),
    onSuccess: (r) => {
      setCode("");
      qc.setQueryData(["admin", "payment-gateway"], r);
    },
  });
  const s = state.data;
  return (
    <form
      className="mb-6 max-w-3xl"
      autoComplete="off"
      onSubmit={(e) => {
        e.preventDefault();
        if (code.trim()) save.mutate(code.trim());
      }}
    >
      <Card className="space-y-3 p-4">
        <h2 className="font-bold">{t("gateway.title")}</h2>
        <p className="text-sm text-text-2">{t("gateway.hint")}</p>
        <Field label={t("gateway.field")}>
          <Input dir="ltr" type="password" autoComplete="new-password" value={code} onChange={(e) => setCode(e.target.value)} className="w-full" />
        </Field>
        {s && (
          <p className="text-sm text-text-2">
            {s.configured ? t("gateway.saved") : t("gateway.notSaved")} {t(s.gateway === "zibal" ? "gateway.live" : "gateway.test")}
          </p>
        )}
        {s?.lastErrorAt && (
          <Notice tone="error">
            {t("gateway.lastError", { code: s.lastErrorCode })} {t(`gateway.code.${[0, 102, 103, 104, 106, 113, 115].includes(s.lastErrorCode ?? -1) ? s.lastErrorCode : "other"}`)} ({new Date(s.lastErrorAt).toLocaleString("fa-IR")})
          </Notice>
        )}
        {state.isError && <Notice tone="error">{errorText(state.error, t)}</Notice>}
        {save.isError && <Notice tone="error">{errorText(save.error, t)}</Notice>}
        {save.isSuccess && <Notice tone="ok">{t("common.saved")}</Notice>}
        <div className="flex gap-2">
          <Button tone="gold" type="submit" disabled={save.isPending || !code.trim()}>{save.isPending ? t("common.saving") : t("common.save")}</Button>
          {s?.configured && (
            <Button type="button" disabled={save.isPending} onClick={() => save.mutate("")}>{t("gateway.remove")}</Button>
          )}
        </div>
      </Card>
    </form>
  );
}
