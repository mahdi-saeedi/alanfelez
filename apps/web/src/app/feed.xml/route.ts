import { api } from "@/lib/api";
import { articleHref } from "@/lib/article-href";
import { SITE_URL } from "@/lib/site";

// Evaluated per request (SITE_URL is runtime config); the API call is cached.
export const dynamic = "force-dynamic";

const xml = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

/**
 * /feed.xml (RSS 2.0, Persian): the newest articles and analyses, so readers' apps and search engines find new ones soon.
 * Only what the public lists show (title, summary, date); locked bodies are never here.
 */
export async function GET() {
  const res = await api.GET("/v1/articles", { params: { query: { limit: 30 } }, next: { revalidate: 900 } }).then((x) => x.data, () => undefined);
  // An empty feed would tell readers everything was removed, so a failed read answers «try later».
  if (!res) return new Response("feed unavailable", { status: 503, headers: { "retry-after": "300" } });
  const items = res.items.map((a) => {
    const url = xml(`${SITE_URL}${articleHref(a)}`);
    return `<item><title>${xml(a.title)}</title><link>${url}</link><guid>${url}</guid><pubDate>${new Date(a.publishedAt).toUTCString()}</pubDate>${a.summary ? `<description>${xml(a.summary)}</description>` : ""}</item>`;
  });
  const body = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom"><channel>
<title>الان‌فلز: مقاله‌ها و تحلیل‌های بازار فلزات</title>
<link>${xml(SITE_URL)}</link>
<description>تازه‌ترین مقاله‌ها و تحلیل‌های بازار فلزات</description>
<language>fa-IR</language>
<atom:link href="${xml(`${SITE_URL}/feed.xml`)}" rel="self" type="application/rss+xml"/>
${items.join("\n")}
</channel></rss>
`;
  return new Response(body, { headers: { "content-type": "application/rss+xml; charset=utf-8", "cache-control": "public, max-age=900" } });
}
