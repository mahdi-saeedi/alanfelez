import { getLocale, getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Logo } from "./Logo";
import { getSite } from "@/lib/content";
import { EnamadBadge } from "./EnamadBadge";
import type { Locale } from "@/lib/prices";
import { hiddenNav } from "@/lib/features";

// The footer's link columns (client, 2026-10-27).
const QUICK = [
  ["prices", "/prices"],
  ["chart", "/chart"],
  ["analysis", "/analysis"],
  ["articles", "/articles"], // educational, open to everyone; in the footer for SEO (client, 2026-11-04)
  ["auctions", "/auctions"],
  ["calculator", "/calculator"],
] as const;
const COMPANY = [
  ["plans", "/plans"],
  ["about", "/about"],
  ["contact", "/contact"],
  ["faq", "/faq"],
  ["methodology", "/methodology"],
] as const;

// The most searched price pages, linked from every page so search engines and visitors find them (SEO, owner 2026-12-19).
// Labels are the pages' own headings (messages seo.forms / seo.landing).
const POPULAR = [
  ["forms", "aluminum-ingot", "/prices/aluminum/ingot"],
  ["forms", "aluminum-billet", "/prices/aluminum/billet"],
  ["forms", "copper-cathode", "/prices/copper/cathode"],
  ["forms", "zinc-ingot", "/prices/zinc/ingot"],
  ["forms", "lead-ingot", "/prices/lead/ingot"],
  ["forms", "iron-rebar", "/prices/iron/rebar"],
  ["forms", "iron-beam", "/prices/iron/beam"],
  ["forms", "iron-sheet", "/prices/iron/sheet"],
  ["landing.category", "scrap", "/prices?category=scrap"],
  ["landing.market", "global", "/prices?market=global"],
  ["landing.market", "ime", "/prices?market=ime"],
] as const;

// Networks as set in the admin (Settings); only the ones with a URL are shown, then email (contact settings).
// Simple line icons in the site's style (self-hosted, no brand assets from foreign CDNs).
const NETWORKS = ["instagram", "telegram", "whatsapp", "bale", "eitaa", "linkedin"] as const;
const ICONS: Record<(typeof NETWORKS)[number] | "email", React.ReactNode> = {
  instagram: (
    <>
      <rect x="3" y="3" width="18" height="18" rx="5" />
      <circle cx="12" cy="12" r="4" />
      <circle cx="17.5" cy="6.5" r="0.6" className="fill-current" />
    </>
  ),
  telegram: <path d="m21 4-18 7 6 2 2 6 3-4 5 4zM9 13l9-6" />,
  linkedin: <path d="M4 9h3v11H4zM5.5 4.5v.01M10 20v-6a3 3 0 0 1 6 0v6m-6-11v11m6 0h3v-6a5 5 0 0 0-5-5" />,
  // A chat bubble with a handset.
  whatsapp: <path d="m3.5 20.5 1.3-4.1a8.5 8.5 0 1 1 3.1 3zM9 8.2c-.1 3.3 3.4 6.8 6.8 6.8l.9-1.5-2-1.1-1 .8a5 5 0 0 1-2.4-2.4l.8-1-1.1-2z" />,
  // «بله» means yes: a chat bubble with a tick.
  bale: <path d="M12 3.5a8.5 8.5 0 1 1-4.3 15.8L3.5 20.5l1.2-4.1A8.5 8.5 0 0 1 12 3.5zM8.5 12.2l2.4 2.4 4.6-4.8" />,
  // A rounded tile with a lowercase e.
  eitaa: (
    <>
      <rect x="3" y="3" width="18" height="18" rx="6" />
      <path d="M8.5 12.5h7a3.5 3.5 0 1 0-1 2.5" />
    </>
  ),
  email: (
    <>
      <rect x="3" y="5" width="18" height="14" rx="2" />
      <path d="m3.5 6.5 8.5 6.5 8.5-6.5" />
    </>
  ),
};

/**
 * Site footer: about + social, quick links, company links, contact (from the admin's Settings; each line only when
 * set), the trust seal, and a bottom bar with the year, terms, privacy and the information-only notice.
 */
export async function Footer() {
  const t = await getTranslations();
  const locale = (await getLocale()) as Locale;
  const site = await getSite(locale);
  const contact = site?.contact ?? {};
  const social: (readonly [keyof typeof ICONS, string])[] = NETWORKS.filter((k) => site?.social[k]).map((k) => [k, site!.social[k]!] as const);
  if (contact.email) social.push(["email", `mailto:${contact.email}`]);
  const year = new Intl.DateTimeFormat(locale === "fa" ? "fa-IR-u-ca-persian" : "en-GB", { year: "numeric" }).format(new Date());
  const company = site?.licensesPage ? [...COMPANY, ["licenses", "/licenses"] as const] : COMPANY;
  const heading = "mb-3 text-sm font-bold text-white";
  const link = "hover:text-white";

  return (
    <footer className="mt-16 bg-graphite text-sm text-silver-light">
      <div className="mx-auto grid max-w-7xl gap-8 px-4 py-10 sm:grid-cols-2 lg:grid-cols-[1.4fr_1fr_1fr_1.2fr]">
        <div>
          <Link href="/" className="inline-flex items-center gap-3 text-white">
            {/* eslint-disable-next-line @next/next/no-img-element -- a small static logo */}
            <Logo name={t("brand.logo")} latin={t("brand.latin")} className="[--logo-h:52px]" />
          </Link>
          <p className="mt-4 max-w-sm leading-7">{t("footer.about")}</p>
          {social.length > 0 && (
            <ul className="mt-4 flex flex-wrap gap-2" aria-label={t("footer.socialTitle")}>
              {social.map(([k, url]) => (
                <li key={k}>
                  <a href={url} {...(k === "email" ? {} : { rel: "noopener noreferrer", target: "_blank" })} aria-label={t(`footer.social.${k}`)} title={t(`footer.social.${k}`)}
                    className="inline-flex h-10 w-10 items-center justify-center rounded-lg border border-graphite-3 hover:border-gold hover:text-white">
                    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden>
                      <g className="fill-none stroke-current" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">{ICONS[k]}</g>
                    </svg>
                  </a>
                </li>
              ))}
            </ul>
          )}
        </div>

        {/* On phones the two link columns sit side by side. */}
        <div className="grid grid-cols-2 gap-8 sm:contents">
          <nav aria-label={t("footer.quick")}>
            <h2 className={heading}>{t("footer.quick")}</h2>
            <ul className="space-y-2.5">
              {QUICK.filter(([key]) => !hiddenNav().includes(key)).map(([key, href]) => <li key={key}><Link href={href} className={link}>{t(`nav.${key}`)}</Link></li>)}
            </ul>
          </nav>
          <nav aria-label={t("footer.company")}>
            <h2 className={heading}>{t("footer.company")}</h2>
            <ul className="space-y-2.5">
              {company.map(([key, href]) => <li key={key}><Link href={href} className={link}>{t(`nav.${key}`)}</Link></li>)}
            </ul>
          </nav>
        </div>

        <div>
          <h2 className={heading}>{t("footer.contactTitle")}</h2>
          <ul className="space-y-2.5">
            {(contact.phones ?? (contact.phone ? [{ number: contact.phone }] : [])).map((ph, i) => (
              <li key={i}>
                {ph.label ? t(`phoneLabels.${ph.label}`) : t("footer.phone")}: <a href={`tel:${ph.number.replace(/[^\d+]/g, "")}`} dir="ltr" className={`${link} tabular-nums`}>{ph.number}</a>
              </li>
            ))}
            {contact.email && <li>{t("footer.email")}: <a href={`mailto:${contact.email}`} dir="ltr" className={link}>{contact.email}</a></li>}
            {contact.address && <li className="leading-7">{t("footer.address")}: {contact.address}</li>}
            {contact.hours && <li>{t("footer.hours")}: {contact.hours}</li>}
            <li>
              <Link href="/contact" className="inline-block rounded-lg border border-graphite-3 px-3 py-1.5 text-white hover:border-gold">{t("footer.contactForm")}</Link>
            </li>
          </ul>
          {site?.enamad && <EnamadBadge id={site.enamad.id} code={site.enamad.code} className="mt-5" />}
        </div>
      </div>

      <nav aria-label={t("footer.popular")} className="border-t border-graphite-3">
        <div className="mx-auto max-w-7xl px-4 py-5">
          <h2 className={heading}>{t("footer.popular")}</h2>
          <ul className="flex flex-wrap gap-x-5 gap-y-2">
            {POPULAR.map(([ns, key, href]) => <li key={href}><Link href={href} className={link}>{t(`seo.${ns}.${key}.h1`)}</Link></li>)}
          </ul>
        </div>
      </nav>

      <div className="border-t border-graphite-3">
        <div className="mx-auto flex max-w-7xl flex-col gap-3 px-4 py-5 text-xs sm:flex-row sm:flex-wrap sm:items-center sm:justify-between">
          <span>{t("footer.rights", { year })}</span>
          <p className="text-silver-light/80">{t("footer.disclaimer")}</p>
          <nav aria-label={t("footer.legal")} className="flex gap-4">
            <Link href="/terms" className={link}>{t("nav.terms")}</Link>
            <Link href="/privacy" className={link}>{t("nav.privacy")}</Link>
          </nav>
        </div>
      </div>
    </footer>
  );
}
