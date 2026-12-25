import { getTranslations } from "next-intl/server";
import { JsonLd } from "@/components/JsonLd";
import { SITE_URL } from "@/lib/site";

/** Breadcrumb data (home → this section) for search results; not shown on the page. */
export async function CrumbsLd({ locale, path, name }: { locale: string; path: string; name: string }) {
  const t = await getTranslations({ locale, namespace: "nav" });
  const base = `${SITE_URL}${locale === "en" ? "/en" : ""}`;
  return (
    <JsonLd
      data={{
        "@context": "https://schema.org",
        "@type": "BreadcrumbList",
        itemListElement: [
          { "@type": "ListItem", position: 1, name: t("home"), item: `${base}/` },
          { "@type": "ListItem", position: 2, name, item: `${base}${path}` },
        ],
      }}
    />
  );
}
