# SEO / GEO / AEO audit, phase 1 (2026-12-06)

Read-only: nothing on the site or in the database was changed. Checked: the code in `apps/web` (sitemap, robots, seo.ts, JSON-LD) and
the live production site `alanfelez.ir` (22 pages fetched, headers, robots, sitemap). Production release at the time: v0.64.0.

## 1. What is already good
- Server-rendered (Next.js): the text, prices and links are in the HTML, not built by JavaScript. Good for crawlers and AI.
- Every page has its own title, description (fa and en), canonical and hreflang (`x-default` too), Open Graph with a share picture.
- One `<h1>` per page, sensible `<h2>`s, every image has `alt`.
- Structured data exists: Organization + WebSite (home), BreadcrumbList (metal pages, articles), Article + Person (articles),
  FAQPage (faq, only the visible questions). No Product/Offer/Review (correct for an information site).
- `sitemap.xml` is generated from the real data (56 addresses: pages, 7 metal pages, articles) with hreflang alternates.
- HTML is gzip-compressed; HSTS, CSP, Referrer-Policy are set. `alanfelez.com`, `www` and `http` all redirect (308) to `https://alanfelez.ir`.
- Unknown addresses answer a real 404.

## 2. Problems and chances, by priority

| # | Level | Finding | Fix | Effort |
|---|---|---|---|---|
| 1 | Critical (on purpose until launch) | The whole site is `noindex` + `robots.txt: Disallow: /` + `X-Robots-Tag: noindex` (`SITE_INDEXABLE` is not true). Correct today, but on launch day it must be switched, then Search Console/Bing. | Set `SITE_INDEXABLE=true` in production values at launch (owner decision, deploy/environments/production). | small |
| 2 | High | **English is ON in production** (`/v1/site` says `englishSite: true`, `/en` answers 200, the sitemap lists `/en` alternates). Earlier notes said it was off. All English pages go live to search at launch. | Owner decides: keep it on (then English review F4 must be done) or switch it off in the admin before launch. | small |
| 3 | High | Demo content is public and would be indexed: 8 `demo-*` analysis articles (e.g. /analysis/demo-aluminum-outlook), demo auctions, demo prices of 9 aluminium profiles. | Delete before launch (already in TODO). | small |
| 4 | High | Metal pages (`/prices/<metal>`) have **no text about the metal**, no FAQ and no related articles: only the price blocks (about 800-900 words of mostly UI). No Q&A for AEO. No FAQ schema. | Phase 4/5: add an explanation block, factors affecting price, a per-metal FAQ and links to the matching articles and chart; text needs the owner's approval. | medium |
| 5 | High | Prices on the metal and price pages are in the HTML but there is no structured data for them (no `Dataset`/`WebPage` with `dateModified`), and no visible "last updated" in the page head text of the metal pages was confirmed. | Phase 4: show source + last update near the price (rule already in CLAUDE.md), add `WebPage` with `dateModified`. | medium |
| 6 | High | Very heavy pages: `/analysis` 1.6 MB HTML and 13.6 s to answer, `/prices` 0.9 MB (3.5 s), `/prices/iron` 0.7 MB (3 s). Other pages 0.2 MB, about 1 s. Hurts LCP and crawl budget. | Phase 7: paginate `/analysis`, trim `/prices` data in the HTML, cache. | medium |
| 7 | Medium | All pages send `Cache-Control: no-store` (dynamic render), so no CDN/browser caching of HTML. | Phase 7: short caching for anonymous visitors (careful with login state and prices). | medium |
| 8 | Medium | Articles: `Article` schema has no `publisher` and the article page has no visible "last updated" text check yet; `author` is a Person for every article (for team-written pieces better Organization). 20 new articles have a generic team author. | Phase 6: add `publisher` (Organization), author = Organization or a real named analyst; show updated date. | small |
| 9 | Medium | Organization schema uses the contact data from site settings: the public email is a personal Gmail address, `sameAs` only Instagram. The planned `info@alanfelez.ir`, Telegram, WhatsApp, Bale, Eitaa links are not there yet (TODO "waiting on the owner"). | Owner supplies the official contact data; then it flows into schema and the About/Contact pages. | small (needs owner) |
| 10 | Medium | Meta descriptions of some pages are very short: `/about` 31 chars, `/terms` 31, `/privacy` 31, `/faq` 56, `/contact` 73 (others 110-190). | Write fuller descriptions (client's wording for About/FAQ). | small |
| 11 | Medium | No `/llms.txt` (404). Optional helper only; no proven ranking effect. | Phase 6: decide; low value, cheap. | small |
| 12 | Medium | Internal links: metal pages link to chart and history, but not to the metal's articles/analysis; articles do not link back to price pages (needs a check per article). | Phase 3/4: related links both ways. | medium |
| 13 | Low | The calculator page is hidden in production (404) by design (`FEATURE_CALCULATOR`); keep it out of the sitemap (it is already filtered). | Decide at launch whether it opens. | none |
| 14 | Low | Account/checkout paths are disallowed in robots (fine). Auth pages `auth.alanfelez.ir` are a separate host (Keycloak): make sure it is `noindex` too. | Check in phase 8. | small |
| 15 | Low | Sitemap has no `lastModified` for the fixed pages (only for articles) and is one file. | Add dates for metal pages (price update time), split into sections only if it grows. | small |
| 16 | Info | Brief mentions «اعلام بار» and buying/selling: removed from v1 (SCOPE §4), so not built or optimised. The word «پیش‌بینی» in titles must stay with the estimate wording (copy rule). | none | none |

## 3. Not yet checked (later phases)
- Real Lighthouse / Core Web Vitals numbers (needs PageSpeed Insights or a browser run; not run in this phase).
- Rich-result validation of the JSON-LD with Google's tool (needs the pages indexable or a public URL test).
- Keyword research with volumes: no search-volume data source is available here; the keyword lists will be built from the brief and the existing approved titles, without invented volumes.
- Search Console / Bing / GA4 / IndexNow: need owner actions (DNS TXT, accounts).
- `alanfelez.ir` AI-crawler policy (GPTBot, Google-Extended, PerplexityBot...): owner must decide allow or block; nothing changed.

## 4. Proposed order
1. Owner decisions: English on/off (#2), official contact data (#9), crawler policy for AI bots.
2. Phase 3 (small, safe, one PR): short descriptions (#10), article schema (#8), sitemap dates (#15), internal links (#12).
3. Phase 4/5: metal page text, per-metal FAQ with FAQ schema, last-update and source lines (#4, #5). Text goes to the owner for approval before it is published.
4. Phase 7: heavy pages and caching (#6, #7).
5. Launch day: demo cleanup (#3), `SITE_INDEXABLE=true` (#1), Search Console + Bing.
