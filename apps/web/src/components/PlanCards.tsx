import { getTranslations } from "next-intl/server";
import type { Schemas } from "@alanfelez/api-client";
import { formatDate, formatNumber, type Locale } from "@alanfelez/ui/format";
import { Link } from "@/i18n/navigation";
import { TierBadge } from "@/components/Locked";
import { calculatorEnabled } from "@/lib/features";
import { getSite } from "@/lib/content";
import { getEntitlements } from "@/lib/prices";
import { GiftNote } from "@/components/GiftNote";

type Period = Schemas["BillingPeriod"];
type PlanList = { items: Schemas["Plan"][]; purchasable: boolean };
// The rows of the client's plan table (2026-10-26), in its order, plus «اخبار و تحلیل‌های بنیادی» and «تحلیل کاربران»
// (Silver, 2026-10-30).
// «تحلیل تکنیکال» is one row: analysis.read and forecast.read unlock together (Gold). What each plan includes still
// comes from the API.
export const PLAN_FEATURES = [
  "prices.base", "chart.basic", "prices.full", "chart.full", "news.read",
  "community.read", "auctions.read", "analysis.read", "calculator.use", "alerts.sms",
] as const;

/** The plan rows this environment shows: the calculator's only where it is on (client, 2026-11-02). */
export const planFeatures = () => PLAN_FEATURES.filter((f) => f !== "calculator.use" || calculatorEnabled());

/** The three plan cards (plans page and home page), from GET /v1/plans. */
export async function PlanCards({ plans: data, me, period, locale, slider = false }: { plans: PlanList; me: { tier?: string } | null; period: Period; locale: Locale; slider?: boolean }) {
  const t = await getTranslations();
  const toman = (rial: string) => formatNumber(BigInt(rial) / 10n, locale);
  // The launch gift's note (the end is midnight after the last day: show the day before).
  // The launch gift's holder (Gold that ends with the gift) is told it is active instead of being asked to pay (owner, 2026-12-12).
  const launchGold = (await getSite(locale))?.launchGold;
  const ent = me && launchGold ? await getEntitlements() : null;
  const holder = !!launchGold && ent?.tier === "gold" && !!ent.tierEndsAt && new Date(ent.tierEndsAt) <= new Date(new Date(launchGold.endsAt).getTime() + 60_000);
  // While the gift is on: with buying open the buttons open the checkout and a note says the paid plan starts after
  // the gift (owner, 2026-12-28); with buying closed they only tell about the gift.
  const gift = launchGold;
  const giftDate = gift ? formatDate(new Date(new Date(gift.endsAt).getTime() - 60_000).toISOString(), locale) : "";
  // slider: on phones the three cards slide sideways (home page, owner 2026-12-13).
  return (
      <ul className={slider ? "-mx-4 mt-8 flex snap-x snap-mandatory items-stretch gap-4 overflow-x-auto px-4 pb-3 pt-4 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden md:mx-0 md:grid md:grid-cols-3 md:gap-5 md:overflow-visible md:px-0 md:pb-0 md:pt-0" : "mt-8 grid items-stretch gap-5 md:grid-cols-3"}>
        {data.items.map((plan) => {
          const code = plan.code;
          const gold = code === "gold";
          const price = plan.prices.find((x) => x.period === period);
          const current = me?.tier === code;
          return (
            <li
              key={code}
              className={`relative flex flex-col rounded-card bg-surface p-6 ${slider ? "w-[85%] shrink-0 snap-center md:w-auto" : ""} ${gold ? "border-2 border-gold shadow-card md:-my-2 md:py-8" : "border border-border shadow-soft"}`}
            >
              {gold && <span className="absolute -top-3 start-6 rounded-full bg-gold px-3 py-0.5 text-xs font-bold text-graphite">{t("plans.popular")}</span>}
              <div className="flex items-center justify-between">
                <h2 className={`text-xl font-extrabold ${gold ? "text-gold-dark" : ""}`}>{plan.name}</h2>
                {current && <TierBadge plan={code} label={t("plans.current")} />}
              </div>
              <p className="mt-1 text-sm text-text-3">{t(`plans.audience.${code}`)}</p>
              <p className="mt-5 text-3xl font-extrabold tabular-nums">{price ? toman(price.price.amount) : t("plans.free")}</p>
              {price && <p className="text-xs text-text-3">{t(`plans.unit.${period}`)}</p>}
              <ul className="mt-5 flex-1 space-y-2 text-sm">
                {planFeatures().map((f) =>
                  plan.features[f] ? (
                    <li key={f} className="flex gap-2">
                      <span className="text-up" aria-hidden>✓</span>
                      {t(`features.${f.replace(".", "_")}`)}
                    </li>
                  ) : (
                    // What the plan doesn't include, greyed out: the cards then compare like the table on /plans.
                    <li key={f} className="flex gap-2 text-text-3">
                      <span aria-hidden>—</span>
                      <span><span className="sr-only">{t("plans.notIncluded")}: </span>{t(`features.${f.replace(".", "_")}`)}</span>
                    </li>
                  ),
                )}
              </ul>
              <div className="mt-6">
                {code === "free" ? (
                  <Link href={me ? "/prices" : "/account"} className="block rounded-lg border border-border px-4 py-2.5 text-center text-sm font-bold hover:border-gold">
                    {t("plans.cta.free")}
                  </Link>
                ) : data.purchasable ? (
                  <>
                  <Link
                    href={{ pathname: "/checkout", query: { plan: code, period } }}
                    className={`block rounded-lg px-4 py-2.5 text-center text-sm font-bold ${gold ? "bg-gold text-graphite hover:bg-gold-light" : "bg-graphite text-white hover:bg-graphite-2"}`}
                  >
                    {t(`plans.cta.${code}`)}
                  </Link>
                  {gift && <p className="mt-2 rounded-lg bg-gold/15 px-3 py-2 text-center text-xs font-bold leading-6 text-gold-dark">{t(holder ? "launch.mineOpen" : "launch.buyOpen", { date: giftDate })}</p>}
                  </>
                ) : gift ? (
                  <GiftNote
                    label={t(`plans.cta.${code}`)}
                    message={t(holder ? "launch.mine" : "launch.buyNote", { date: giftDate })}
                    className="block w-full rounded-lg bg-surface-2 px-4 py-2.5 text-center text-sm font-bold text-text-2 hover:bg-border"
                  />
                ) : (
                  <span className="block cursor-not-allowed rounded-lg bg-surface-2 px-4 py-2.5 text-center text-sm font-bold text-text-3">{t(`plans.cta.${code}`)}</span>
                )}
              </div>
            </li>
          );
        })}
      </ul>
  );
}
