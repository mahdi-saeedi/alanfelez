import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useTranslate } from "@refinedev/core";
import type { Schemas } from "@alanfelez/api-client";
import { api, errorText, unwrap } from "../api";
import { decodeFile, parseCsv } from "./bulk-csv";
import { type AuctionIssue, type PlannedAuction, planAuctions, sampleAuctionsCsv } from "./auctions-csv";
import { isZip, readXlsx } from "./xlsx";
import { Button, Card, Notice } from "./ui";

/**
 * Bulk entry of auctions from Excel (owner, 2026-12-14): sample file → fill → upload → preview (nothing saved) → confirm.
 * Each row goes to the normal «add auction» call one after the other, so roles, rules and the audit log are the same as
 * for the form. The PDF notice of an auction is attached afterwards, in the auction itself.
 */
export function AuctionsBulk({ metals, onAdded }: { metals: Schemas["Metal"][]; onAdded: () => void }) {
  const t = useTranslate();
  const [plan, setPlan] = useState<{ planned: PlannedAuction[]; issues: AuctionIssue[] }>();
  const [fileError, setFileError] = useState(false);
  const [result, setResult] = useState<{ added: number; failed: { row: number; text: string }[] }>();

  const download = () => {
    const url = URL.createObjectURL(new Blob([sampleAuctionsCsv()], { type: "text/csv;charset=utf-8" }));
    const a = document.createElement("a");
    a.href = url;
    a.download = "alanfelez-auctions-sample.csv";
    a.click();
    URL.revokeObjectURL(url);
  };

  const add = useMutation({
    mutationFn: async (planned: PlannedAuction[]) => {
      let added = 0;
      const failed: { row: number; text: string }[] = [];
      for (const p of planned) {
        try {
          unwrap(await api.POST("/v1/admin/auctions", { body: p.body }));
          added++;
        } catch (e) {
          failed.push({ row: p.row, text: errorText(e, t) });
        }
      }
      return { added, failed };
    },
    onSuccess: (r) => {
      setResult(r);
      setPlan(undefined);
      if (r.added > 0) onAdded();
    },
  });

  return (
    <Card>
      <div className="space-y-3 p-4">
        <h2 className="font-bold">{t("auctions.bulk.title")}</h2>
        <p className="text-sm text-text-2">{t("auctions.bulk.hint")}</p>
        <div className="flex flex-wrap items-center gap-3">
          <Button type="button" tone="ghost" onClick={download}>{t("auctions.bulk.sample")}</Button>
          <input
            type="file"
            accept=".xlsx,.csv,text/csv"
            aria-label={t("auctions.bulk.file")}
            className="block text-sm"
            onChange={async (e) => {
              const f = e.target.files?.[0];
              setResult(undefined);
              setFileError(false);
              setPlan(undefined);
              if (!f) return;
              try {
                const bytes = await f.arrayBuffer();
                const rows = isZip(bytes) ? await readXlsx(bytes) : parseCsv(decodeFile(bytes));
                setPlan(planAuctions(rows, metals));
              } catch {
                setFileError(true);
              }
            }}
          />
        </div>
        {fileError && <Notice tone="error">{t("auctions.bulk.fileError")}</Notice>}
        {plan && (
          <div className="space-y-3">
            {plan.planned.length === 0 && plan.issues.length === 0 && <Notice tone="error">{t("auctions.bulk.nothing")}</Notice>}
            {plan.planned.length > 0 && (
              <>
                <p className="text-sm font-bold">{t("auctions.bulk.willAdd", { n: plan.planned.length })}</p>
                <ul className="max-h-48 overflow-auto text-sm text-text-2">
                  {plan.planned.map((p) => <li key={p.row}>{t("auctions.bulk.row", { row: p.row })}: {p.body.titleFa}</li>)}
                </ul>
              </>
            )}
            {plan.issues.length > 0 && (
              <Notice tone="error">
                <p className="font-bold">{t("auctions.bulk.problems")}</p>
                <ul className="mt-1 text-sm">
                  {plan.issues.map((i) => <li key={i.row}>{t("auctions.bulk.row", { row: i.row })} ({i.titleFa}): {t(`auctions.bulk.reason.${i.reason}`)}</li>)}
                </ul>
              </Notice>
            )}
            {plan.planned.length > 0 && (
              <Button type="button" tone="gold" disabled={add.isPending} onClick={() => add.mutate(plan.planned)}>
                {add.isPending ? t("auctions.bulk.adding") : t("auctions.bulk.confirm", { n: plan.planned.length })}
              </Button>
            )}
          </div>
        )}
        {result && (
          <div className="space-y-2">
            {result.added > 0 && <Notice tone="ok">{t("auctions.bulk.done", { n: result.added })}</Notice>}
            {result.failed.length > 0 && (
              <Notice tone="error">
                <p className="font-bold">{t("auctions.bulk.failed", { n: result.failed.length })}</p>
                <ul className="mt-1 text-sm">{result.failed.map((f) => <li key={f.row}>{t("auctions.bulk.row", { row: f.row })}: {f.text}</li>)}</ul>
              </Notice>
            )}
          </div>
        )}
      </div>
    </Card>
  );
}
