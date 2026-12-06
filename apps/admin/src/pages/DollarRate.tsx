import { useEffect, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useTranslate } from "@refinedev/core";
import { api, canWriteContent, currentRoles, errorText, unwrap } from "../api";
import { fromMinor, toMinor } from "../amount";
import { Button, Card, Field, Input, Notice, Page } from "./ui";

/**
 * Today's dollar price for the «امروز» card on the prices page. Staff type it once a day in Toman; it replaces the
 * previous price (no history is kept, owner 2026-12-06). Editor or admin.
 */
export function DollarRatePage() {
  const t = useTranslate();
  const qc = useQueryClient();
  const roles = useQuery({ queryKey: ["roles"], queryFn: currentRoles });
  const writable = canWriteContent(roles.data ?? []);
  const current = useQuery({ queryKey: ["dollar-rate"], queryFn: async () => unwrap(await api.GET("/v1/dollar-rate", {})), retry: false });
  const [text, setText] = useState("");
  useEffect(() => {
    if (current.data) setText(fromMinor(String(current.data.rial), "IRR"));
  }, [current.data]);
  const rial = toMinor(text, "IRR");
  const save = useMutation({
    mutationFn: async () => unwrap(await api.PUT("/v1/admin/dollar-rate", { body: { rial: Number(rial) } })),
    onSuccess: (r) => qc.setQueryData(["dollar-rate"], r),
  });
  return (
    <Page title={t("dollar.title")} hint={t("dollar.hint")}>
      <form
        className="max-w-md space-y-4"
        onSubmit={(e) => {
          e.preventDefault();
          if (rial) save.mutate();
        }}
      >
        <Card className="space-y-4 p-4">
          <Field label={t("dollar.field")}>
            <Input dir="ltr" inputMode="numeric" disabled={!writable} value={text} onChange={(e) => setText(e.target.value)} className="w-full" />
          </Field>
          {current.data && (
            <p className="text-sm text-text-2">
              {t("dollar.last")} {new Date(current.data.updatedAt).toLocaleString("fa-IR", { timeZone: "Asia/Tehran" })}
            </p>
          )}
        </Card>
        {text && !rial && <Notice tone="warn">{t("dollar.invalid")}</Notice>}
        {save.isError && <Notice tone="error">{errorText(save.error, t)}</Notice>}
        {save.isSuccess && <Notice tone="ok">{t("common.saved")}</Notice>}
        {writable ? (
          <Button tone="gold" type="submit" disabled={save.isPending || !rial}>{save.isPending ? t("common.saving") : t("common.save")}</Button>
        ) : (
          roles.isSuccess && <Notice tone="warn">{t("dollar.editorOnly")}</Notice>
        )}
      </form>
    </Page>
  );
}
