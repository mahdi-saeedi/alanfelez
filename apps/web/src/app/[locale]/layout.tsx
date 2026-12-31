import type { Metadata } from "next";
import { Suspense, type ReactNode } from "react";
import { notFound } from "next/navigation";
import { NextIntlClientProvider, hasLocale } from "next-intl";
import { getMessages, getTranslations, setRequestLocale } from "next-intl/server";
import { routing } from "@/i18n/routing";
import { Header } from "@/components/Header";
import { Footer } from "@/components/Footer";
import { NavProgress } from "@/components/NavProgress";
import { BottomTabs } from "@/components/MobileNav";
import { VisitBeacon } from "@/components/VisitBeacon";
import { LivePricesProvider } from "@/components/prices/LivePrices";
import { PriceTicker } from "@/components/prices/PriceTicker";
import { getBasePrices } from "@/lib/prices";
import { tickerEntries } from "@/lib/ticker";
import { INDEXABLE, SITE_URL, alternatesFor, englishEnabled } from "@/lib/site";
import { shareImage } from "@/lib/seo";
import "../globals.css";

export function generateStaticParams() {
  return routing.locales.map((locale) => ({ locale }));
}

export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale });
  const english = await englishEnabled();
  return {
    metadataBase: new URL(SITE_URL),
    title: { default: t("brand.name"), template: `%s | ${t("brand.name")}` },
    description: t("brand.tagline"),
    applicationName: t("brand.name"),
    alternates: alternatesFor(locale, "/", english),
    openGraph: { siteName: t("brand.name"), locale: locale === "fa" ? "fa_IR" : "en_US", type: "website", images: [shareImage(locale)] },
    twitter: { card: "summary_large_image" },
    // favicon: the logo's mark only (the wordmark can't be read at 16–48 px); app icons: the whole logo
    icons: {
      icon: [{ url: "/favicon.ico", sizes: "any" }, { url: "/icon-32.png", sizes: "32x32", type: "image/png" }, { url: "/icon-192.png", sizes: "192x192", type: "image/png" }],
      apple: { url: "/apple-touch-icon.png", sizes: "180x180" },
    },
    // Only production is indexed (SITE_INDEXABLE); staging and local demos never show up in search.
    ...(INDEXABLE ? {} : { robots: { index: false, follow: false } }),
  };
}

export default async function LocaleLayout({ children, params }: { children: ReactNode; params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  if (!hasLocale(routing.locales, locale)) notFound();
  setRequestLocale(locale);
  const t = await getTranslations();
  // Long page text that only server components read stays out of what every page sends to the browser.
  const { scrapGuide: _guide, scrapPages: _pages, seoTitles: _titles, ...clientMessages } = await getMessages();
  // Base prices feed the ticker and the live provider on every page; pages with paid rows fetch those themselves.
  const prices = await getBasePrices(locale as "fa" | "en");
  // Only what the bar needs goes into the page (lib/ticker.ts), not the whole list.
  const entries = tickerEntries(prices?.items ?? []);
  const seeds = entries.map((e) => ({ members: e.members, currency: e.currency, unit: e.unit }));

  return (
    <html lang={locale} dir={locale === "fa" ? "rtl" : "ltr"}>
      <body className="flex min-h-screen flex-col pb-16 lg:pb-0">
        <NextIntlClientProvider messages={clientMessages}>
          <LivePricesProvider initial={seeds}>
            <a href="#main" className="sr-only focus:not-sr-only focus:absolute focus:start-2 focus:top-2 focus:z-50 focus:rounded-lg focus:bg-gold focus:px-4 focus:py-2 focus:font-bold focus:text-graphite">
              {t("nav.skip")}
            </a>
            {/* React moves this into <head>; here because each page's own metadata replaces the layout's alternates. */}
            <link rel="alternate" type="application/rss+xml" title={t("brand.name")} href="/feed.xml" />
            <Suspense fallback={null}>
              <NavProgress label={t("navProgress")} />
            </Suspense>
            <PriceTicker entries={entries} />
            <Header />
            <main id="main" className="flex-1">{children}</main>
            <Footer />
            <BottomTabs />
            <VisitBeacon />
          </LivePricesProvider>
        </NextIntlClientProvider>
      </body>
    </html>
  );
}
