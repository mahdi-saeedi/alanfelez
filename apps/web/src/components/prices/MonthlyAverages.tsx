import { getTranslations } from "next-intl/server";
import type { Schemas } from "@alanfelez/api-client";
import { formatPriceValue, type Locale } from "@alanfelez/ui/format";

type Series = Schemas["SeriesRef"];

/**
 * «قیمت … (میانگین ماهانه)» for every product whose current price the plan hides (owner, 2026-12-30, for search engines).
 * A server-rendered list, so the names and averages are in the page's HTML even while the table's boxes are closed.
 */
export async function MonthlyAverages({ locale, metal, series, averages }: { locale: Locale; metal: string; series: Series[]; averages: Record<string, string> }) {
  const listed = series.filter((s) => averages[s.slug]);
  if (!listed.length) return null;
  const t = await getTranslations("prices");
  // A scrap grade is often named by its kind alone («کابلی قرمز»): say what it is, the way people search for it.
  const name = (s: Series) => {
    const n = s.product.name;
    if (s.category.slug !== "scrap" || /ضایعات|scrap/i.test(n)) return n;
    // Most grades already name their metal («مس کابلی قرمز»).
    return t("scrapName", { name: n.toLowerCase().includes(s.metal.name.toLowerCase()) ? n : `${s.metal.name} ${n}` });
  };
  const unit = (s: Series) =>
    s.currency === "USD" ? t("unitLabel.usd") : `${t("unitLabel.toman")}/${t(s.unit === "bar" ? "units.bar" : s.unit === "meter" ? "units.meter" : s.unit === "ton" ? "units.ton" : "units.kg")}`;
  return (
    <details className="rounded-card border border-border bg-surface p-4 shadow-soft">
      <summary className="cursor-pointer">
        <h2 className="inline text-base font-extrabold">{t("averagesTitle", { metal })}</h2>
      </summary>
      <p className="mt-2 text-xs text-text-3">{t("averagesNote")}</p>
      <ul className="mt-3 grid gap-x-6 text-sm sm:grid-cols-2">
        {listed.map((s) => (
          <li key={s.slug} className="flex flex-wrap items-baseline justify-between gap-x-3 border-t border-border py-2">
            <h3 className="text-text-2">
              {t("averageOf", { name: name(s) })} <span className="text-xs text-text-3">· {s.market.name}</span>
            </h3>
            <span className="tabular-nums">
              <span className="font-bold">{s.currency === "USD" ? "$" : ""}{formatPriceValue({ amount: averages[s.slug]!, currency: s.currency, unit: s.unit } as never, locale)}</span> <span className="text-xs text-text-3">{unit(s)}</span>
            </span>
          </li>
        ))}
      </ul>
    </details>
  );
}
