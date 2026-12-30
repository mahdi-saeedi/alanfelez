import { cookies, headers } from "next/headers";
import { redirect } from "next/navigation";
import { getLocale, getTranslations } from "next-intl/server";
import { keycloak, PASSWORD_FIRST } from "@/lib/keycloak";
import { readSession } from "@/lib/session-refresh";
import { Link } from "@/i18n/navigation";
import { auth, signIn, signOut } from "@/auth";
import { LocaleSwitch } from "./LocaleSwitch";
import { Logo } from "./Logo";
import { getSite } from "@/lib/content";
import { accessToken } from "@/lib/api";
import { DesktopNav, MobileMenu } from "./MobileNav";
import { StickyHeader } from "./StickyHeader";
import { hiddenNav } from "@/lib/features";
import { getEntitlements } from "@/lib/prices";
import { getMe } from "@/lib/account";
import { formatDate, formatNumber } from "@alanfelez/ui/format";
import { AccountMenu } from "./AccountMenu";
import { SessionWatch } from "./SessionWatch";
import { RenewBanner } from "./RenewBanner";
import { RENEW_HIDE_COOKIE, SMS_HIDE_COOKIE } from "./renew-cookie";
import { paymentsOpen } from "@/lib/plans";
import { getSmsSettings } from "@/lib/gold";

/** The renewal reminder shows when a paid plan ends within this many days (client, 2026-10-29). */
const RENEW_DAYS = 7;

/** Plan badge colors (CLAUDE.md: رایگان gray, نقره‌ای blue-gray, طلایی gold). */
const PLAN_BADGE = { free: "bg-graphite-3 text-silver-light", silver: "bg-silver-light text-graphite", gold: "bg-gold text-graphite" } as const;

function SearchIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
      <circle cx="11" cy="11" r="7" />
      <path d="m20 20-3.5-3.5" />
    </svg>
  );
}


export async function Header() {
  const t = await getTranslations();
  const locale = await getLocale();
  const [session, site, token] = await Promise.all([auth(), getSite(locale as "fa" | "en"), accessToken()]);
  // Signed in to the website but without a working API token: the Keycloak session ended (another device took this
  // one's place under the device limit, or it expired). Every page then shows guest data, so say so and offer to sign in
  // again, instead of showing the user's name over a free-plan view.
  const expired = !!session?.user && !token;
  const signedIn = !!session?.user && !expired;
  const showLocale = !!site?.englishSite || locale === "en";
  const ent = signedIn ? await getEntitlements() : null;
  const tier = ent?.tier ?? "free";
  // No renewal reminder while buying is closed (owner, 2026-12-15): its button would lead to the checkout.
  const renew = (await paymentsOpen()) ? await renewReminder(ent?.tier, ent?.tierEndsAt) : null;
  const chooseSms = !renew && tier === "gold" && (await smsReminder());

  // The launch gift (flag launch.gold): guests see the offer, the people who got it see until when. The end is
  // midnight after the last day, so the date shown is a minute earlier (the last day itself).
  const giftEnd = site?.launchGold ? new Date(site.launchGold.endsAt) : null;
  const launch = giftEnd && !expired && (!signedIn || (tier === "gold" && !!ent?.tierEndsAt && new Date(ent.tierEndsAt) <= new Date(giftEnd.getTime() + 60_000)))
    ? { mine: signedIn, date: formatDate(new Date(giftEnd.getTime() - 60_000).toISOString(), locale as "fa" | "en") }
    : null;
  // After the launch gift (flag welcome.gold): visitors are told that a first sign-up gets a free week of Gold.
  const welcome = !launch && !signedIn && !expired ? site?.welcomeGold : undefined;

  // «ورود»: username + password first; «ثبت‌نام»: mobile number + SMS code (see PASSWORD_FIRST).
  async function login() {
    "use server";
    (await cookies()).delete(RENEW_HIDE_COOKIE);
    (await cookies()).delete(SMS_HIDE_COOKIE);
    await signIn("keycloak", undefined, { ...PASSWORD_FIRST, ui_locales: locale });
  }
  async function signup() {
    "use server";
    (await cookies()).delete(RENEW_HIDE_COOKIE);
    (await cookies()).delete(SMS_HIDE_COOKIE);
    await signIn("keycloak", undefined, { ui_locales: locale });
  }
  // Ends the website session AND the Keycloak session (otherwise "login" would silently sign the same person back
  // in through SSO, which matters on shared computers).
  async function logout() {
    "use server";
    const session = await readSession(await headers()).catch(() => null);
    (await cookies()).delete(RENEW_HIDE_COOKIE);
    (await cookies()).delete(SMS_HIDE_COOKIE);
    await signOut({ redirect: false });
    const url = new URL(`${keycloak.issuer}/protocol/openid-connect/logout`);
    url.searchParams.set("client_id", keycloak.clientId);
    url.searchParams.set("post_logout_redirect_uri", `${process.env.AUTH_URL ?? "http://localhost:3000"}${locale === "en" ? "/en" : "/"}`);
    if (session?.idToken) url.searchParams.set("id_token_hint", session.idToken);
    redirect(url.toString());
  }

  return (
    <StickyHeader>
      {/* Phone widths (360 px) are tight: logo, language switch, log in and sign up must fit on one row. */}
      <div className="mx-auto flex max-w-7xl items-center gap-1.5 px-4 py-3 transition-[padding] group-data-[compact]:py-1.5 sm:gap-3 lg:gap-6">
        <MobileMenu hide={hiddenNav()} locale={showLocale ? { label: t("locale.switch"), ariaLabel: t("locale.switchLabel") } : undefined} />
        <Link href="/" className="flex shrink-0 items-center gap-2 whitespace-nowrap text-lg font-extrabold text-white">
          {/* The wide logo without its dark square (client, 2026-11-01): the name in it is the brand name, so no text beside it. */}
          <Logo name={t("brand.logo")} latin={t("brand.latin")} className="[--logo-h:40px] group-data-[compact]:[--logo-h:32px] sm:[--logo-h:48px] lg:[--logo-h:56px] lg:group-data-[compact]:[--logo-h:40px]" />
        </Link>
        <DesktopNav hide={hiddenNav()} />
        <div className="ms-auto flex items-center gap-1.5 sm:gap-2 lg:ms-0">
          <Link href="/search" aria-label={t("search.open")} title={t("search.open")} className="grid h-9 w-8 shrink-0 sm:w-9 place-items-center rounded-lg text-silver-light hover:bg-graphite-2 hover:text-white">
            <SearchIcon />
          </Link>
          {/* On phones the language switch is in the menu, so the logo has room to be read. */}
          {showLocale && <span className="hidden sm:inline-flex"><LocaleSwitch label={t("locale.switch")} ariaLabel={t("locale.switchLabel")} /></span>}
          {signedIn && session?.user ? (
            <div className="flex items-center gap-2">
              <SessionWatch />
              {/* Name and plan badge open the account menu (client, 2026-10-29); on phones the badge alone. */}
              <AccountMenu
                name={session.user.name || t("auth.account")}
                tier={t(`lock.plan.${tier}`)}
                badgeClass={PLAN_BADGE[tier]}
                logout={logout}
                labels={{ menu: t("auth.menu"), account: t("auth.myAccount"), plan: t("auth.myPlan"), tickets: t("auth.myTickets"), logout: t("auth.logout") }}
              />
              {tier === "free" && (
                <Link href="/plans" className="hidden whitespace-nowrap rounded-lg border border-gold px-3 py-1.5 text-sm font-bold text-gold-light hover:bg-gold hover:text-graphite sm:inline">
                  {t("auth.upgrade")}
                </Link>
              )}
            </div>
          ) : (
            <form action={login} className="flex items-center gap-2">
              <button className="whitespace-nowrap rounded-lg px-2 py-2 text-sm hover:bg-graphite-2 sm:px-3">{t("auth.login")}</button>
              {/* Sign-up is the phone + code page: a new number creates the account, then the sign-up form. */}
              <button formAction={signup} className="whitespace-nowrap rounded-lg bg-gold px-3 py-2 text-sm font-bold sm:px-4 text-graphite hover:bg-gold-light">
                {t("auth.signup")}
              </button>
            </form>
          )}
        </div>
      </div>
      {renew && (
        <RenewBanner
          text={renew.days <= 0 ? t("auth.renewToday", { plan: t(`lock.plan.${renew.plan}`) }) : t("auth.renewSoon", { plan: t(`lock.plan.${renew.plan}`), days: formatNumber(renew.days, locale as "fa" | "en") })}
          renew={t("auth.renewNow")}
          hide={t("auth.renewHide")}
          href={{ pathname: "/checkout", query: { plan: renew.plan, period: "month" } }}
        />
      )}
      {chooseSms && (
        <RenewBanner
          text={t("sms.banner")}
          renew={t("sms.bannerCta")}
          hide={t("auth.renewHide")}
          href={{ pathname: "/account", hash: "sms" }}
          cookie={SMS_HIDE_COOKIE}
        />
      )}
      {launch && (
        <div role="status" className="border-t border-graphite-3 bg-gold/15">
          <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-center gap-x-3 gap-y-1 px-4 py-2 text-center text-sm text-white">
            <span>{launch.mine ? t("launch.mine", { date: launch.date }) : t("launch.promo", { date: launch.date })}</span>
            {!session?.user && (
              <form action={signup}>
                <button className="rounded-lg bg-gold px-3 py-1 text-sm font-bold text-graphite hover:bg-gold-light">{t("launch.cta")}</button>
              </form>
            )}
          </div>
        </div>
      )}
      {welcome && (
        <div role="status" className="border-t border-graphite-3 bg-gold/15">
          <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-center gap-x-3 gap-y-1 px-4 py-2 text-center text-sm text-white">
            <span>{t("launch.welcome", { days: welcome.days.toLocaleString(locale === "fa" ? "fa-IR" : "en-US") })}</span>
            <form action={signup}>
              <button className="rounded-lg bg-gold px-3 py-1 text-sm font-bold text-graphite hover:bg-gold-light">{t("launch.cta")}</button>
            </form>
          </div>
        </div>
      )}
      {expired && (
        <div role="status" className="border-t border-graphite-3 bg-gold/15">
          <form action={login} className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-2 px-4 py-2 text-sm text-white">
            <span>{t("auth.expired")}</span>
            <button className="rounded-lg bg-gold px-4 py-1.5 text-sm font-bold text-graphite hover:bg-gold-light">{t("auth.loginAgain")}</button>
          </form>
        </div>
      )}
    </StickyHeader>
  );
}

/**
 * The renewal reminder's plan and days left, or null: a paid plan ending within RENEW_DAYS, with no renewal already
 * queued, and not hidden with × since the user signed in. Asks for the subscription details only when it's close.
 */
/** The "choose your SMS metals" notice: Gold bought less than 7 days ago and no metal chosen (the API's chooseUntil). */
async function smsReminder() {
  if ((await cookies()).get(SMS_HIDE_COOKIE)) return false;
  const sms = await getSmsSettings();
  return !!sms?.chooseUntil && Date.parse(sms.chooseUntil) > Date.now();
}

async function renewReminder(tier: string | undefined, endsAt: string | undefined) {
  if (!tier || tier === "free" || !endsAt) return null;
  const days = Math.ceil((Date.parse(endsAt) - Date.now()) / 86_400_000);
  if (days > RENEW_DAYS) return null;
  if ((await cookies()).get(RENEW_HIDE_COOKIE)) return null;
  const me = await getMe();
  if (!me?.current || me.next) return null;
  return { plan: me.current.plan, days };
}
