import { getTranslations } from "next-intl/server";
import type { Schemas } from "@alanfelez/api-client";
import type { Locale } from "@alanfelez/ui/format";
import { ChangePill } from "./ChangePill";

type Mover = Schemas["PriceMover"];

/**
 * «بیشترین رشد» / «بیشترین کاهش» sidebar blocks. The API ranks them over every product, paid ones included, and sends
 * names and percentages only (owner, 2026-12-29), so they are the same for everyone. Shown as rendered, not updated live:
 * the number beside a name is always the one it was ranked by (owner, 2026-12-28).
 */
export async function Movers({ movers, locale }: { movers: Schemas["PriceMovers"]; locale: Locale }) {
  const t = await getTranslations("prices");
  const block = (title: string, tone: string, items: Mover[]) => (
    <section className="rounded-card border border-border bg-surface p-4 shadow-soft">
      <h2 className={`mb-2 text-sm font-bold ${tone}`}>{title}</h2>
      {items.length ? (
        <ul>
          {items.map((m) => (
            <li key={m.series.slug} className="flex items-center justify-between gap-2 py-1.5 text-sm">
              <span className="truncate">{m.series.product.name}</span>
              <ChangePill bp={m.bp} locale={locale} size="sm" />
            </li>
          ))}
        </ul>
      ) : (
        <p className="text-xs text-text-3">{t("moversNone")}</p>
      )}
    </section>
  );
  return (
    <>
      {block(t("gainers"), "text-up", movers.gainers)}
      {block(t("losers"), "text-down", movers.losers)}
    </>
  );
}
