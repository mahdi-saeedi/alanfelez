# To-do

The one list of open work. **Keep it current:** whoever finishes, starts or discovers a job updates this file in the
same change (Claude: the `update-todo` skill). Newest decisions on top of each group; done items move to *Done* with
the date, and *Done* keeps only the last 30 days (git history has the rest).

Last updated: 2026-12-08 (Release checks pushed images; registry garbage-collection runbook)

## Now (in progress)
- [ ] 2026-12-31 (owner), branch `feat/internal-links`, not shipped: internal links (metal price pages list their guides, scrap guides and type pages link to each other, 16 more guides linked, «روش و منبع قیمت‌ها» beside the sources) and PDF/Excel of the world prices (Silver and Gold, same `prices.export`).
- [ ] 2026-12-31 (owner): upload the IME's own downloaded offer file in the admin and have it matched to products (asked whether possible; needs a sample file, then a plan and his yes).
- [ ] 2026-12-31 (owner), staging trial: upload the IME's downloaded file as it is on «ورود گروهی» (`apps/admin/src/pages/ime-file.ts`, matched by symbol, no API or database change). Hidden on the live panel (`IME_FILE` in `Bulk.tsx`) until he approves; if he does not, revert that one commit. Symbols the site does not have yet are only listed.
- [ ] 2026-12-27, on staging for the owner: VAT switch easier to see; product pages for scrap (6 metals), aluminium sheet and profile; empty exchange rows of the daily Excel upload are left as they are; brass scrap guide links two guides (00331).
- 2026-12-28 Exchange prices of 7 Dey 1405 entered from the owner's four files (00337); billets show no change (no trade for two weeks).
- 2026-12-27 Exchange prices of 6 Dey 1405 entered from the owner's four files (00333).
- [ ] Five sellers per market price (owner, 2026-12-27): built and sent to staging (row opens the list, chart button, Excel columns «قیمت/نام/شماره» for any number of sellers, the site shows 5 and «نمایش همه», Silver and Gold only). Waiting for the owner's check, then production.
- [x] Auctions of 25 Azar (migration 00314, 5 notices b076–b080; boilers and two scrap cars added as scrap iron, owner to confirm).
- [x] The «قیمت تتر» labels (web `today.dollar`/`today.source`, admin `nav/dollar.*`, fa+en) are back, together with the sealed ArzDigital key (owner, 2026-12-17).
- [x] Admin «قیمت‌ها»: a «نوع قیمت» filter (world price, exchange, intermediate, raw, scrap) next to the metal filter; it also narrows the table-entry mode (owner, 2026-12-17).
- [ ] Dollar rate from ArzDigital every 10 minutes (owner, 2026-12-17): job `usd_rate.refresh` (tether price in Toman → `usd_rate` setting; held back if outside 10 000–5 000 000 Toman or >25 % jump) is written. The key is sealed for production (2026-12-17); the job starts when production's worker next restarts, so publish soon after the merge. Check afterwards that the «امروز» card updates and that the worker log has no «dollar price not updated».
- [ ] `deploy/server/seal-backup-keys.sh` still seals on staging for both servers, but each cluster makes its own new sealing key every 30 days (different since 2026-11-11), so production can't decrypt the result: seal per server like `seal-arzdigital-key.sh`. The offline copy of the Sealed Secrets key must cover both servers' newest keys.
- [ ] **Later (owner, 2026-12-30):** make the GitHub repository private (and pay GitHub) once the site reaches Google's first page; not now.
- [ ] **Daily:** SEO, AEO, GEO, AIO (AI answers) and SXO (search experience: speed, clarity, mobile) work, one small safe item a day (owner, 2026-12-17).
      2026-12-17: `llms.txt` now lists every educational article (read from the API, on staging). Measured on production: transfer sizes are small (home 63 KB,
      `/prices` 90 KB, `/prices/copper` 54 KB compressed); only `/prices` is slow to start (first byte ~1.5 s, others ~0.4 s: it parses the whole 1 MB price list) —
      idea: cache that list or send fewer rows; HTML is `no-store` (nothing cached at the edge).
      2026-12-19 daily check (production): all pages 200, meta/hreflang/og/JSON-LD fine. New: product-type pages (e.g. `/prices/copper/cathode`)
      link to no article, while `/prices/copper` shows 6 related articles; idea: show the metal's related articles there too. `/prices` still ~1.8 s first byte, 1.1 MB HTML.
      2026-12-20 daily check (production): all pages 200; `/prices` better (1.4 s first byte, 307 KB HTML) but still the slowest; home HTML 409 KB.
      New: 3 analyses (`central-banks-fed-policy-metals`, `treasury-yields-real-rates-gold`, `us-inflation-jobs-fed-metals`) have a 490–600-character
      summary, used as the meta description (search engines show ~155), and 6 of 12 sampled analyses have no cover, so their Article JSON-LD has no `image`.
      Fix is content, in the admin: a 1–2 sentence summary and a cover picture (staff/owner; no code change).
      2026-12-30 daily check (production): all 123 sitemap pages 200, no duplicate titles, meta/hreflang/JSON-LD fine. New: the articles `rebar-types-iran`,
      `iron-beam-angle-channel-guide` and `steel-sheet-hot-cold-galvanized` link only to `/prices/iron`; idea: link them to `/prices/iron/rebar`, `/beam`, `/angle`, `/channel`, `/sheet`.
      The VAT switch is dark when it is off, so on a phone it can look on; idea: a light grey track for off.
      2026-12-31 daily check (production): all 124 sitemap pages 200, no duplicate titles, meta/hreflang/JSON-LD fine. New: `/prices/iron` is now the
      heaviest page (2.17 MB HTML, 136 KB compressed, about 670 rows; first byte 2.0–4.5 s in 4 tries, `/prices/copper` 1.0–1.9 s); idea: send fewer rows first.
      `/methodology` is linked from the footer but not from the content of the price pages; idea: a «روش جمع‌آوری قیمت‌ها» link beside the source line.
- [x] **SEO landing pages (published v0.96.0 on 2026-12-18; owner 2026-12-17):** 6 product-type pages at `/prices/<metal>/<type>` (شمش/بیلت/مفتول آلومینیوم, مفتول و کاتد مس, شمش روی), and a page of its own (title, heading, self-canonical, sitemap) for one filter alone: `?market=ime|global|free`, `?category=scrap|raw|intermediate`, also per metal when it has ≥3 visible rows. Other filter mixes keep the plain canonical. Copy is in `seo.landing` / `seo.forms` (fa + en): the owner reads it before publishing. Next: product-type pages for scrap, internal links from articles.
      2026-12-19: lead ingot page published (v0.100.0). Written, branch `feat/seo-methodology`, not shipped: `/methodology` page (owner's source facts, footer link, sitemap) and 3 articles (config/seed/reference/69: aluminium ingot chart, copper cathode chart with screenshots of the site chart, aluminium sheet types). Owner decided (2026-12-19): show **yesterday's price** of scrap/open-market series to everyone, live price stays locked — needs a plan first (API access + contract + web), tier matrix change: explain, then build.
      2026-12-19: six more iron pages published (v0.99.0). Lead ingot page written (`feat/seo-lead-ingot`, not shipped). Brass, cast iron and zinc-dust have too little open data for a page of their own.
      2026-12-19: iron pages published (rebar, I-beam, sheet; v0.98.0). Six more iron pages written (angle, channel, bloom/steel billet, slab, sponge iron, iron ore/pellet/concentrate), on branch `feat/seo-iron-forms-2`, not shipped. Open: scrap and open-market prices are locked for visitors, so per-metal scrap and aluminum sheet pages cannot show numbers to Google (owner to decide: keep locked, show samples, or open).
      2026-12-18: `llms.txt` lists the new landing and product-type pages (on branch `feat/seo-llms-forms`, not shipped). Measured: `/prices` first byte 1.7–2.8 s (API 0.3–0.5 s, so the cost is rendering ~870 rows); `/prices/<metal>` 0.5 s. Next: methodology/sources page needs the owner's facts first.
- [x] Staging sends no price, reminder or greeting SMS any more (owner, 2026-12-16: every price SMS came twice, from staging and from the main site); sign-in codes stay real. To try SMS on staging again, set `api.smsProvider: smsir` in `deploy/environments/staging/values.yaml`.
- [x] IME prices of 25 Azar 1405 (owner, 2026-12-16): migration 00313, 48 prices from three exchange files (script `history-import-scripts/ime_day_25.py`), one new product (short-length rebar A3-12); the IME «updated» SMS goes out after 08:00.
- [ ] SEO/GEO/AEO round 2 (owner, 2026-12-16; written, not shipped): link previews name the site and language (og:site_name, og:locale fa_IR / en_US: Telegram, Bale, Eitaa, WhatsApp), article JSON-LD gets keywords, articleSection and always an author (site as Organization), sitemap lists an article's last edit. Owner still to do: register the site at Yandex Webmaster, Parsijoo and Zarebin (verification tags go in the layout), submit sitemap.xml in Search Console and Bing.
- [x] Auctions of 24 Azar (owner, 2026-12-16): migration 00312, 9 notices (b067-b075) from «مزایدات 24 آذر.docx»; mixed-goods notices (3, 5, 9) added as iron, batteries as lead.
- [x] 4 new articles (owner, 2026-12-16; staging, waiting for his OK before production): beam/angle/channel, hot/cold/galvanized sheet, how to follow prices (site pictures), exchange vs free vs global price
      (`config/seed/reference/68-articles-steel-products.yaml`, pictures in `apps/web/public/articles/site-guide`); a «today's price» link under every public article that has a metal.
- [x] IME prices of 24 Azar 1405 (owner, 2026-12-15): migration 00311, 35 prices from the four exchange files (script `history-import-scripts/ime_day_24.py`),
      one new product (billet 6063-8, South Aluminum); the IME «updated» SMS goes out after 08:00 (as 00308).
- [x] No SMS at night (owner, 2026-12-15): renewal reminders and welcome/thank-you SMS now also pause 22:00–08:00 Tehran
      (price SMS already did); they go out after 08:00. OTP login codes are not affected (Keycloak).
- [x] Auctions from Excel (owner, 2026-12-14): released v0.84.0 (2026-12-14) with the 22 Azar auctions (`apps/admin/src/pages/auctions-csv.ts`, `AuctionsBulk.tsx`,
      button «ورود گروهی (اکسل)» on «مزایدات»). Sample file → fill → upload → preview → confirm; each row goes to the normal
      add-auction call (no API change). Repeated rows are added again on purpose; deadline optional («1405/10/05» or with «14:00»);
      empty cells are fine (only title and metal needed; no category = scrap, no quantity = 1 piece). Sample .xlsx is on the owner's Desktop.
      Also 00306: the 9 metal auctions of 22 Azar (notices 1 and 3 have no metal, left out; owner decides).
      PDFs are attached afterwards in each auction. Needs: look at it on staging, then ship.
- [ ] Postgres AppArmor fix (`fix/postgres-apparmor`): Ubuntu 26.04 AppArmor blocked signals inside the Postgres pod, so the
      nightly backups failed 2026-11-06…08 (staging WAL archiving too) and production stuck in recovery 2026-11-07.
      Production moves to the new 50 GB server `alanfelez-production-2` (185.226.116.217) on 2026-11-08 with this fix:
      the database starts from the old server's backups and backs up to `production-2/`. After the move: delete the old
      server 188.121.120.201 (keep it off for 2 days), its GitHub deploy key, and add bootstrap.sh's SSH/inotify hardening.
- [ ] World prices: migration 00061 loads about five years for all seven metals and rejects the made-up points of 00028;
      00062 also rejects every price staff typed in by hand for these seven series (client's decision, 2026-11-29).
      Older parts of aluminium, copper, zinc, lead and iron (ore) are weekly values read off the client's charts
      (approximate). Cast iron is SMM «Foundry Pig Iron Z18» daily averages from the client's download (00064; 00063's
      demo history was only for staging and is deleted by it); the Q12 price 456.4 is another grade and was rejected.
      Refresh the aluminium, copper, zinc, brass and cast iron daily files from time to time until a source is automatic.
- [ ] Scrap price history (client, 2026-12-01): migrations 00069–00101 load it from the client's channel files (real data only). The client checks all of it on staging, then says «بفرست روی سایت اصلی» (production gets every scrap-history migration together). Left: «لوله مس» (file 10's is 1.7 times higher), the 7-week hole 2026-02-28 to 04-16 in every series, products with no price (brass fittings, the cast iron scrap) and file names with no site product.
- [ ] Zinc raw-material history (client's Excel «تاریخچه روی», 2026-12-04): migrations 00106 (26 new concentrate products, 45–70 %, in a new group) and 00107–00110 on staging for the owner to
      check (oxide lumps 16 grades, sulphide lumps 16, sulphide concentrate 26; daily 1402/01/05 to 1405/09/12, Toman/ton ×10 = Rial/ton, 78,300 prices equal to the file).
      The old (fake) prices of the 32 lump series are rejected (owner said yes). Then «بفرست روی سایت اصلی». Same 11 % jump days as the aluminium and copper files: ask the client the source.
- [ ] Lead raw-material history (client's Excel «تاریخچه مواد معدنی سرب», 2026-12-04): migrations 00111 (26 new sulphide concentrate products, 45–70 %, in a new group) and 00112–00116 on staging for the owner to
      check (oxide lumps 8 grades, sulphide lumps 8, oxide concentrate 26, sulphide concentrate 26; daily 1402/01/05 to 1405/09/13, Toman/ton ×10 = Rial/ton, 91,868 prices equal to the file).
      The old (fake) prices of the 68 series are rejected (as for zinc). Then «بفرست روی سایت اصلی». Same 11 % jump days as the other raw-material files: ask the client the source.
- [ ] Aluminium intermediate products history (client's CSV «aluminum_products_history_long_en», 100 products, owner 2026-12-04; every price is Toman per kg although billets say «piece»; ×10 = Rial/kg):
      migrations 00164–00166 (26 series, one price per day 2021-11-29..2026-12-02, 41,730 prices equal to the file; tested twice on Postgres, not on staging yet): 12 profiles, 6 billets (7 inch = the AVERAGE of the file's 4 variants, owner's choice),
      8 sheets. History-import-scripts/alu_gen.py has the hand-made matching (PAIRS). Nothing is hidden (owner: keep the 9 new conversion/standard profiles with their fake prices; the other 193 site products with no file price — pipes 88, boxes 56, angles 41, ingots 8 — stay visible until the owner decides).
      Sheets (owner: «in the sheets the file is the reference»): 00167 adds the 69 file sheets the site did not have (Nord Arak / Pars / Pars Aluman Kar by thickness and size, wood, anodized, embossed, ribbed; names as in the file, group «ورق آلومینیوم») and 00168–00175 their history (110,745 prices equal to the file; tested twice).
      Left: 3 site sheets with no file history (plain 1200, plain 3105, thin 1050); the 6 file-only billets/profiles (billet 1050 custom, 3 more 7 inch variants are in the average, profile 4000 20x40 2mm) are not added; the 9 profile placeholder prices to delete when real ones come.
      Production waits: the owner checks ALL staging changes (rebar, other iron, aluminium, speed work) and says «بفرست روی سایت اصلی» once.
- [ ] Galvanized sheet history by factory (client's file «galvanized_zinc_history.xlsx», owner 2026-12-05: categories rebuilt by factory, Toman/kg ×10 = Rial/kg): migrations 00192 (4 groups: Shahr-e Kord 19, Kashan 22, Haft Almas 22, Shahriyar Tabriz 6; 69 new products; the 22 brandless sheets of 00048 hidden, their group deleted)
      and 00193–00200 (69 series, one price per day 2021-11-29..2026-12-02, 110,745 prices equal to the file; tested twice on Postgres, not on staging yet). Script: history-import-scripts/zinc_gen.py.
      Zinc ingots (99.97 %, 99.98 %, Tehran agency): 00201 (2 series, 3,210 prices). The file says Toman/ton, but the owner checked (1405/09/11, 99.98 % = 742,500 Toman/kg = 7,425,000 Rial/kg): loaded AS THEY ARE as Rial/kg (history-import-scripts/zinc_ingot_gen.py). Not on staging yet.
      The file's sheet «Product Mapping» has a column «Metal Elasticity (Zn)»: 0.3 for galvanized sheets, 0.5 for ingots: keep it for the intermediate-product relationship model (dollar/world price → intermediates), built only after real sample prices.
- [ ] Brass intermediate products history (client's CSV «brass_products_history_long_en», 127 products, owner 2026-12-05; ×10 = Rial/kg): migrations 00203 (25 new strips, named width*thickness like the site's) and 00204–00218 (127 series, one price per day 2021-11-29..2026-12-02, 203,835 prices equal to the file ×10; tested twice on Postgres, not on staging yet).
      The file's unit labels (Toman/m, Toman/sheet) are wrong: prices don't follow weight or size (all pipes 2.24 M, bars ~2.23 M, strips ~2.235 M, sheets by alloy 65b 3.10 M / 70b 3.25 M), so they are loaded as Toman/kg. 102 file products were on the site already (18 pipes, 55 rods, 14 strips, 15 sheets: slugs of 00053).
      No history for: the site's 11 square strips (7x7 … 40x40) and 9 sheets (65b/70b, 1–5 mm) that the file lacks; they stay as they are. Script: history-import-scripts/brass_gen.py. Cast iron intermediates (4 on the site) still have no file.
- [ ] Lead intermediate products history (client's file «lead_products_history.xlsx», owner 2026-12-05; Toman/kg ×10 = Rial/kg): migration 00202 (3 existing series: lead sheet 1 mm, 2 mm, workshop ingot; one price per day 2021-11-29..2026-12-02, 4,815 prices equal to the file ×10; tested twice on Postgres, not on staging yet).
      The file's 4th row (workshop ingot «تومن/تن») has exactly the per-kg numbers (a duplicate with a wrong label): not loaded. Sheets 1 mm and 2 mm have identical prices in the file. Script: history-import-scripts/lead_gen.py. File's «Metal Elasticity (Pb)»: 0.3 sheets, 0.5 ingots (for the relationship model later).
- [ ] Cast iron ingots history (client's file «cast_iron_products_history.xlsx», owner 2026-12-05; Toman/kg ×10 = Rial/kg): migration 00219 (4 existing series of 00055/00056: gray, ductile, raw, blast furnace; one price per day 2021-11-29..2026-12-02, 6,420 prices; last day = the file's «Today Price» ×10; tested twice on Postgres, not on staging yet).
      Raw and blast-furnace ingots had no price before, so they only appear on the site now. File's «Metal Elasticity (Iron)»: 0.4 for all four (for the relationship model later). Script: history-import-scripts/cast_iron_gen.py. This was the last metal's intermediate file (aluminium, copper, zinc, lead, brass, cast iron, iron all given).
- [ ] Aluminium tubes + angles and brass strips + sheets history, and cleanup (client's files «aluminum_tubes/aluminum_angles/brass_strips_extra/brass_sheets_extra_history_long_en», owner 2026-12-05; Toman/kg ×10 = Rial/kg; the file's «Price (Toman)» is the history, the angles' price_low/high/midpoint are only today's range): migrations 00220 (cleanup), 00221 (261 new tubes = 87 sizes × alloys 6000/6061/6063 in 3 groups by alloy; length does not matter: 3 m and 6 m have identical prices) and 00222–00258 (321 series, 418,905 tube + 65,805 angle + 30,495 brass prices, one per day 2021-11-29..2026-12-02; equal to the files; tested twice on Postgres, not on staging yet).
      Cleanup (owner): aluminium box sections («قوطی», same thing as profiles) removed from the site (56), the 3 aluminium sheets (1200/3105/1050 thin) and the 15 brandless copper pipes hidden, the 88 old brandless tubes replaced by the file's tubes and hidden. Angles: all 41 on the site (4 ribbed). Brass: only the 10 squares (7x7 … 40x40) and the 9 sheets (65b/70b 1–5 mm) get history; the file's other 14 strips already have the first brass file's. Brass sheets are loaded per kg like the rest of brass (file says Toman/sheet; prices grow with thickness like the copper pipes: ask the client). Script: history-import-scripts/alu_brass2_gen.py.
      Still without file: the rest of aluminium intermediates the owner will send later (the profiles came with 00261–00263).
- [ ] Aluminium ingots history + hemisphere removed (client's file «aluminum_ingots_history.xlsx», owner 2026-12-05; Toman/kg ×10 = Rial/kg): migration 00259 (the 7 ingot grades of the group «شمش آلومینیوم», one price per day 2021-11-29..2026-12-02, 11,235 prices; last day = the file's price, e.g. 96 % iron >1.1 = 660,000 Toman) and 00260 (hemisphere «نیمکره خلوص 96%» removed: no price source). The file has ONLY ingots, no profiles. Tested twice on Postgres, not on staging yet. Script: history-import-scripts/aluminum_ingots_gen.py.
- [ ] Aluminium profiles, mesh and sheets history (client's file «aluminum_profiles_sheets_history.xlsx», owner 2026-12-05; Toman/kg ×10 = Rial/kg): migrations 00261 (4 new products: «پروفیل اختصاصی استاندارد», «توری پلیسه تبدیلی», «ورق سفید», «ورق آبکاری») and 00262–00263 (13 series, 1,605 days each = 20,865 prices; the 9 placeholder profiles' «demo» prices are rejected; last day = the file's «Today Price», e.g. white convert profile 702,500 Toman). Tested twice on Postgres (the local copy has no demo points), not on staging yet. Script: history-import-scripts/aluminum_profiles_gen.py.
- [ ] Pre-launch mode (owner, 2026-12-05): the owner will post that the site launches on 21 Azar 1405 (2026-12-12) and that everyone who registers and completes their profile before then gets 2 weeks of free Gold. Visitors must be able to browse the whole real site (menu, pages, product lists, chart picker),
      but every price, chart and exchange number shows a badge «از ۲۱ آذر» instead (server-side, a config switch: nothing real reaches the browser; the dotted chart is a picture). Slim dark top bar with countdown + «ثبت‌نام»; lock card with a register button on the chart; a register bar on phones. Mock-ups shown in the chat (browsable site version chosen over a landing page).
      Owner must decide first (plans/money): does the 2 weeks start at sign-up or at launch (proposal: launch day), and what «complete the profile» means (which fields). Content pages (analyses, FAQ, calculator) stay open unless the owner says otherwise. Not built yet.
- [ ] Staging check before production: the owner wants to check ALL staging changes together (iron, aluminium, copper, zinc/galvanized, lead, brass, cast iron, speed work) and then give one «بفرست روی سایت اصلی». Still to reconfirm before publishing: prices and charts against the source files; the 9 aluminium placeholder profiles now get real prices (00262: «demo» points rejected): check no «demo» price is left on staging or production.
- [ ] Copper intermediate products history (client's CSV «copper_products_history_long_en», 129 products, owner 2026-12-05: «load all per kg»; the file's units say branch/m/sheet but the owner says Toman/kg, so ×10 = Rial/kg as the file's numbers):
      migrations 00176 (65 new products: 6 cables, 6 sheets, 53 branded pipes Mehr Asl / Bahner / Babak) and 00177–00191 (129 series, one price per day 2021-11-29..2026-12-02, 207,045 prices equal to the file; tested twice on Postgres, not on staging yet).
      64 file products are already on the site (47 cables, 7 strips, 10 sheets: slugs of 00042/00044) and only get history; the 15 brandless pipes of 00042 get none (not the same as the branded ones). Script: history-import-scripts/copper_gen.py.
      Open: pipe and cable prices grow with size, which looks like price per piece/metre rather than per kg (owner decided per kg anyway; ask the client to confirm). Production waits for the one «بفرست روی سایت اصلی».
      Still no history for the intermediates of zinc, lead, brass, cast iron (only a handful on the site).
- [ ] Other iron intermediate products history (client's CSV «extra_products_history_long_en», 568 products, Toman/kg ×10 = Rial/kg; owner decided 2026-12-04): products matched by NAME to the site (history-import-scripts/extra_match3.py, extra_pairs.json: 256 pairs,
      sheets/pipes/angles matched by a heuristic, check them): migrations 00146 (hides 354 site products that have no match or no usable price, among them the 16 alloy rebars «شفت» the owner wants off the site)
      and 00147–00163 (225 series, one price per day 2021-11-29..2026-12-02, 361,125 prices equal to the file; tested twice on Postgres, not yet on staging). 31 matched series are priced PER BRANCH in the file with no weight (27 pipes, 4 beams): hidden, not loaded.
      35 beams per branch with the weight in the name («155kg») are divided to Rial/kg. Not added: 312 file-only products (sheet thicknesses/grade variants, pipes, angles). Production waits until ALL iron intermediate products are done and the owner says «بفرست روی سایت اصلی» (ribbed rebar is on staging, not production).
      Speed (branch feat/rebar-ribbed-history, not shipped yet): the /chart page was 3.0 MB of HTML because its four compare slots each listed every product (0.9 MB of options, twice more in the flight data).
      The slots (SlotSelect) now render only the chosen product and load the full list from /api/chart-options after the page is up: HTML 3.0 → 0.8 MB (dev). Still open: the layout puts the whole
      Speed, part 2: the price bar and the live provider now get only what they need (lib/ticker.ts: compact members per entry) instead of the whole 809-row base list (508 KB) in EVERY page:
      bar text identical to staging; home 877 → 393 KB, /prices 1.54 → 0.86 MB, /chart 769 → 274 KB (dev, uncompressed). Next ideas: a lighter API list for /prices (still 0.86 MB), gzip for /api responses behind the proxy.
- [ ] Ribbed rebar history (client's CSV «rebar_price_history_long_en», 2026-12-04, found by the owner): migrations 00124 (9 new Rohina A3 factory products, sizes 10–28, HIDDEN: owner may add them to the site later)
      and 00125–00145 (287 series: 278 existing «میلگرد آجدار» + 9 Rohina; one price per calendar day 2021-11-29 to 2026-12-02, Rial/kg, 460,635 prices equal to the file; tested twice on Postgres). Not yet on staging.
      Left: the plain («ساده») and alloy rebars (client will send the files). Then continue the Redis/speed work (lighter list endpoint for the price list/chart picker, gzip, /chart ~2.5 s).
- [ ] Iron raw-material history (Excel «تاریخچه مواد معدنی آهن», 2026-12-04, from the owner's friend, confirmed by the owner): migrations 00117 (hides 3 pellets with no price: بافت, شادگان, ارفع)
      and 00118–00121 on staging for the owner to check (49 products: 11 pellets, 20 ore and concentrate, 18 more ore/concentrate and sponge iron per the file; daily 1402/01/05 to 1405/09/13, Toman/ton ×10 = Rial/ton, 66,199 prices equal to the file).
      The file itself says its prices are REBUILT from a base price, the world iron-ore index and the dollar (not posted trades) and asks for an «تخمینی» label on the site: loaded without a label as the owner decided;
      tell the owner again and ask whether to add the label. The file's second «صبانور» concentrate row (different prices) has no site product and is not loaded: ask whether to add one.
      The old (fake) prices of the 49 series are rejected (as for the other metals). Then «بفرست روی سایت اصلی».
- [ ] (in staging, owner's real prices came 2026-12-05: migrations 00261–00263 reject the «demo» points and load the real history; tick when seen on staging) **Delete the placeholder prices of the nine new aluminium profiles when the client's real prices come** (owner, 2026-12-04: «keep them until I give you the real prices, then delete these»): 00123 put one fake price each (3.1–3.9 million Rial/kg, source «demo») on **staging and on production** (production has a «demo» price source row too, so it was not staging only as first said; owner knows and chose to keep them). Then reject the points of these nine series whose source is «demo» (like 00065 did for the world series) and load the real ones.
- [ ] Client to test the idle sign-out (3 hours untouched → «ورود دوباره» asks for the password or code).

## Next (no one else needed)
- [ ] Staging disk is 23 GB and fills up with old images: grow it in the Arvan panel (owner) or prune images on a
      schedule. Also add the journald 300 MB cap to `deploy/server/bootstrap.sh` (set by hand on staging 2026-11-20).
- [ ] Monitoring, part 2: `/metrics` in the Go API (per route; prices freshness, SMS, payments, sign-ups) with alerts
      (SourceStale, PaymentFailures, SmsBudget), user events (sign-up, checkout, payment, feature use) and a business
      dashboard; then GlitchTip, an outside uptime check, traces.
- [ ] Search: a `q` parameter on `/v1/articles` (and FAQ) so `/search` finds older articles too (today: newest 50).
- [ ] **Backups on the Barman Cloud Plugin** before CloudNativePG 1.31 (runs 1.30.1): 1.31 removes the built-in
      `barmanObjectStore` backups the data chart uses (warning seen 2026-10-28). Don't upgrade CNPG until then.
- [ ] SEO: Lighthouse check (icons and the share image are done).
- [ ] Windows without Ubuntu: `.gitattributes` (LF line endings) and test the setup on a real Windows machine.
- [ ] Deploys **during an internet shutdown**: build images inside Iran and push to the servers' git copies (DEPLOYMENT §8).

## Waiting on the owner

- [ ] **Video upload: test it** (ADR-0030): buckets `alanfelez-media-staging` / `alanfelez-media`, a machine user with
      a Bucket Policy on just those two, its key sealed as `alanfelez-media-s3` and `storage` in both values (2026-11-08).
      Left: upload and play a video on staging, then publish.
- [ ] Client: the phone number and address, email info@alanfelez.ir, and the Telegram, WhatsApp, Bale and Eitaa links;
      entered in the admin's Settings (production), no code change. Instagram is set.
- [ ] Give the developer **GitHub write access**; check **claude.ai/code** works on their
      Claude account and can connect to the repo.
- [ ] **Save the Sealed Secrets key offline** (password manager): `bootstrap.sh backup-key` (REBUILD.md).
- [ ] **A fixed outgoing IP for the production server** (sms.ir only accepts listed IPs; it changed once, 2026-11-15).
- [ ] Delete the **old server** `85.198.55.189` and the **old registry** `registry-808c2160fb…` (old ArvanCloud account).
- [ ] Wording of the **home page title/description** (SEO).
- [ ] **GitHub Pro** (or public repo) to enforce "pull requests only" on `main` (branch protection).

## Waiting on the client (docs/product/OPEN_QUESTIONS.md)
- [ ] **Price history, next** (client, 2026-11-20; all 7 metals' products are done): the client sends the history files and
      we go section by section: world prices first, then IME, raw materials, intermediate products, scrap. **When it
      starts, clear every test price first** (the fake prices uploaded on staging and the main site; owner OK given
      2026-11-20), then import the real history. Check each file's unit (IME files say «تن» but the numbers are Rial/kg).
- [ ] **Later (client, 2026-11-20):** show the dollar rate somewhere on the site; talk it over with the client first. Owner 2026-12-06: date (Jalali + Gregorian) and time are built as a «امروز» card at the top of the side column of /prices (server clock, Tehran time, no manual entry; `TodayCard`). Dollar rate built (branch feat/dollar-rate, owner 2026-12-06): staff type it once a day in admin → «قیمت دلار» (editor/admin), stored as the `usd_rate` site setting (Rial, replaced each time, NO history by the owner's choice), shown as a row on the card with source «ثبت‌شده توسط الان‌فلز» and the update time; first value 290 000 Toman (migration 00266). Left: the home-page line under the «به‌روزرسانی لحظه‌ای» badge (mockup approved by the owner in chat).
- [ ] **Last, after the history is right:** the Word guide for the daily Excel price upload, with screenshots (client).
- [ ] **Products, then history, then prices** (client, 2026-11-18), in this order: (1) the client sends the product
      lists of all 7 metals (all done 2026-11-20); (2) **when all 7 are in, remind the client to send the price-history file**
      (don't use the IME rows of the aluminium Excel as history); (3) then clear the test/demo prices and import that
      history (a data-changing step: the owner's OK first); (4) then the daily prices.
      Each metal done the aluminium/copper way (IME rows per producer in groups, `is_base` true) joins the price ticker
      by itself: its world price, one average per IME group, loose IME rows one by one, mixed with the other metals. The aluminium redesign and products
      wait on staging for the client's OK before the next publish.
- [ ] **Daily price Excel files, one per metal** (owner 2026-12-06): `docs/product/daily-price-files/قیمت-روزانه-<فلز>.xlsx` (7 files, 1,529 rows without the IME series: world price, raw materials, intermediates, scrap), in the admin's «ورود گروهی (اکسل)» format (columns `series` + `قیمت جدید`; checked with the admin's own reader `xlsx.ts`). They list the products visible on 2026-12-06: after products are added or hidden, rebuild them (script: build from `/v1/prices?metal=<slug>` items + lockedSeries). The admin's «دانلود فایل قیمت‌های فعلی» also gives one file with every price. Untracked, not committed.
- [ ] **Analyses of December 2026** (owner's Word file + pasted rebar text, 2026-12-06): 7 analyses (zinc, iron ore, China steel technical; zinc, iron ore, China PMI fundamental; rebar SHFE) in `config/seed/reference/67-analyses-dec-2026.yaml` with charts and photos in `apps/web/public/analysis/`, fa + en, on branch `feat/analyses-dec-2026` with migration 00264 (deletes the 15 `demo-*` articles). Open: the owner confirms the rebar chart (it shows the contract RBV2024 and a 4-hour frame, the text said one-hour, December 2026; that analysis is a DRAFT until then), the photos are third-party news photos (licence?), the owner sends the text and chart files of the two analyses he showed as pictures (zinc «شکست حمایت کوتاه‌مدت», iron ore «روند نزولی میان‌مدت»), the auctions file (replaces the demo auctions), the promo videos (upload in the admin, ADR-0030), then the pre-launch mode (owner postponed it until the videos are done, 2026-12-06).
- [ ] **Technical and fundamental analyses listed apart** (owner 2026-12-06): new nullable column `app.articles.analysis_kind` (`technical` | `fundamental`, migration 00265, API field/filter `analysisKind`, admin form field «نوع تحلیل»); `/analysis` shows the technical ones first, then the fundamental ones (empty kind = with the technical). The 7 analyses of December 2026 are sorted by their content (rebar SHFE technical, PMI fundamental). Waits on staging for the owner's check; then publish together with the analyses.
- [ ] **Device limit noticed within 30 s** (owner 2026-12-06: with 3 phones on one account on production none was signed out): the 2-device limit is in Keycloak's browser flow, but a signed-out device only learns at its next token renewal (tokens lived 300 s, renewed only on a request). Built on branch `feat/session-watch`: staging access tokens 30 s (profile job + `keycloak.accessTokenLifespanSeconds`), renewal 15 s before the end, `/api/session/ping` every 10 s from `SessionWatch`. Owner tests on staging with 3 phones (a device should drop out in ~25 s). If NONE drops out even then, the limiter itself is missing on that realm: check Keycloak admin → Authentication → «alanfelez forms» for «User Session Limits» (limit 2, terminate oldest). After the owner's OK: set `accessTokenLifespanSeconds: 30` in `deploy/environments/production/values.yaml` (ask first, it touches sign-in).
- [ ] **SEO / GEO / AEO project** (owner 2026-12-06, "do everything you can"; report: docs/seo/AUDIT-PHASE-1.md). Phase 1 audit done. Phase 3/4/5 first part is on branch `feat/seo-metal-pages` (metal pages: intro, price factors, FAQ + FAQPage schema, related articles; longer meta descriptions for about/terms/privacy/faq/contact; Article `publisher`; `/llms.txt`). Left: heavy pages (`/analysis` 1.6 MB, `/prices` 0.9 MB), HTML caching, sitemap dates, links from articles to price pages, Search Console/Bing/GA4 (owner: DNS TXT + accounts), AI-crawler policy (owner), English on/off decision (it is ON in production, `englishSite: true`), launch-day `SITE_INDEXABLE=true`.
- [ ] **SEO, part 2**: Google Search Console + Bing (DNS TXT on alanfelez.ir), then `indexable: true` at launch; track the
      real searches there and in the admin's «جست‌وجوهای سایت», and adjust the titles; one article per approved
      search, drafted by Claude and approved by the client (the first two are live).
- [ ] **Remind the client before indexing** (`indexable: true`): delete the demo articles, auctions and placeholder
      prices in the admin first (client asked to be reminded, 2026-11-08).
- [ ] **A source for the global prices** (all 7 metals; iron, brass, cast iron sit in «بازار جهانی», migration 00008,
  entered by hand for now): the client will send the sources. Ask them again; then see whether it can be automatic.
- [ ] **F13 payment gateway: Zibal** (owner 2026-12-28): live on production (v0.123.0), server IP registered in Zibal. Buying is open during the launch gift and starts after it (owner 2026-12-28). 2026-12-28: the first real purchase failed to start; the admin card now shows Zibal's result code. Left: owner saves the merchant code in the production admin, turns sales on, makes one small real purchase. Also update LAUNCH.md §3 when the rest of test mode is switched.
- [ ] **F7 SMS provider** (account, sender number, approved templates). Sign-up needs it.
- [ ] F11 scope sign-off · F8 legal review (terms, privacy, refunds) · F14 content edits · F4 English review.
- [ ] F3 vector logo · F5 price sources · F16 IME data · F12 product list.

## Before launch (docs/guides/LAUNCH.md)
- [ ] Switch production out of test mode (LAUNCH §3): `env: production`, real providers, `seedProfiles: reference`,
      `indexable: true`, `consoleAllowed: false`.
- [ ] **New production secrets** (`bootstrap.sh reseal` on the production server); today it shares staging's.
      Include `alanfelez-sms` (sms.ir key), copied from staging on 2026-10-24.
- [ ] Postgres: second instance and storage size plan; Keycloak 2 replicas.
- [ ] First staff accounts on production (with TOTP); disable the Keycloak bootstrap admin. **First** give the
      keycloak-profile job its own service account (it logs in with the bootstrap admin today), or sign-up field
      changes silently stop reaching Keycloak.
- [ ] A penetration test by someone else.
- [ ] Google Search Console + Bing: verify the domain (DNS TXT), submit the sitemap.

## Done (last 30 days)
- 2026-12-31 SEO: the four scrap type pages got a comparison table, a pre-sale checklist, what happens after the sale and more questions, fa+en (owner; own words, no prices).
- 2026-12-31 SEO: 41 long article and analysis titles have a shorter title for Google only (`seoTitles` messages; the page keeps the full one; an edited article title wins) (owner).
- 2026-12-31 SEO scrap step 2 (owner): own pages for bright cable copper, armature copper, soft and hard aluminium scrap (`/prices/<metal>/scrap/<type>`, fa+en, FAQ markup, sitemap, llms.txt); «روغنی» and «برنج سفید بار» texts corrected (owner). Daily SEO check: 250 addresses answer 200, canonical and H1 fine, no broken links; many article titles are over 65 characters and /licenses has a very short description (owner to decide).
- 2026-12-30 Exchange prices of 9 Dey (migration 00343): 58 IME prices from the owner's steel, copper and aluminium files.
- 2026-12-30 SEO scrap keywords, step 1 (owner OK): the 6 scrap price pages explain all 43 scrap types (fa+en) with common questions (FAQ markup), sharper titles, links from «قیمت ضایعات», llms.txt, and a new zinc scrap guide. Owner to read the texts, especially «روغنی» and «برنج سفید بار». Step 2 (own pages for the most searched types) not started.
- 2026-12-30 Locked prices (owner): every hidden product is named on the metal's price page, and its 30-day average (at least 3 days of prices) is open to everyone, in the locked row and in a «قیمت … (میانگین ماهانه)» list for search engines. The current price, its time and sellers stay locked.
- 2026-12-30 SEO: the beam/angle/channel and steel sheet guides link to the price pages they explain (and those price pages list the matching guide first). Tested locally, fa and en, phone width.
- 2026-12-30 Eight English pages that showed Persian now have English text (migration 00340, owner OK): two scrap articles in full; title, summary and keywords of six analyses made in the admin. Their bodies and the Persian pictures are not translated.
- 2026-12-30 `/prices` is faster: the overview reads product counts (`GET /v1/prices/summary`) instead of the 1 MB price list (owner OK). On staging; production only on his word.
- 2026-12-30 Welcome gift (owner): after the launch gift (end of 11 Dey), a first-time sign-up with a mobile gets 7 days of Gold (flag `welcome.gold`, off by default, migration 00341); guests see it in the header. SMS metals stay paid. **Owner: after publishing, switch «هدیه‌ی اولین ثبت‌نام» on in admin → «قابلیت‌ها» on the main site** (without it new users get nothing after 11 Dey).
- 2026-12-29 IME prices of 8 Dey (migration 00339, owner's four exchange files, 49 prices). Four Zob Ahan beams count only the trades above the base price; symbols with no trade for over two weeks show no change.
- 2026-12-29 «بیشترین رشد/کاهش» is the same for every visitor: all products, name and percent only, no price (owner OK; new public `GET /v1/prices/movers`). The lists refresh on page reload, no longer live. Tested locally; not on staging yet.
- 2026-12-29 Fixed a live bug: two `chart.source` message keys, so the chart page and the home world-price card showed «منبع قیمت» without the source name and update time. Tested locally; not on staging yet.
- 2026-12-29 Three SEO articles on raw materials (bauxite to aluminium, copper ore and concentrate, zinc and lead ores; seed file 73). Released v0.129.0 (owner OK).
- 2026-12-29 Economic news «Guinea ratifies Nimba Mining's bauxite agreement» (fa + en, seed file 72, new cover), owner's request. A news body is for Silver/Gold. Scrap guides now link to their metal's scrap price page (from the 29 Dec SEO check).
- 2026-12-29 Released v0.128.0 (Guinea bauxite news, scrap price links). Production now shows the 154 auctions that v0.127.0 had not brought (checked after the release).
- 2026-12-26 Two articles added (steel chain; world price to Toman), seed file 71. Sent to staging for the owner to read.
- 2026-12-26 Exchange prices of 5 Dey 1405 entered from the owner's two files (00330, 52 symbols). Four long-untraded symbols show no change. Released v0.118.0.
- 2026-12-26 World brass history replaced with the owner's corrected file (migration 00328: 2021-11-29 to 2026-12-02; it was up to 43 % low from October 2024). The low staff-entered values of 3–23 December were taken off too (00329, owner's yes). Released v0.117.0.
- 2026-12-26 The VAT switch stays on across pages and visits (kept in the browser). SEO check of all 109 sitemap pages (no errors, no broken links, no duplicate titles): meta descriptions clipped to ~160 characters, fuller ones on the world-price pages, breadcrumb data on /plans, /contact, /terms, /privacy. Released v0.117.0. Still open: the long flat price lists (about 900 KB of HTML, up to 3.6 s).
- 2026-12-25 Price tables got a VAT switch (+10% on Toman prices only; PDF/Excel stay without VAT). SEO: VAT question in the metal pages' FAQ, three new guides beside the product-type pages, breadcrumb data on /prices, /chart, /analysis, /articles, /auctions, /methodology, /about, RSS at /feed.xml, llms.txt updated. Also a loading indicator on every link and links between neighbouring articles. Released v0.115.0 (with the brsapi world prices, closing-price charts and 3 Dey articles already in v0.114.0).
- 2026-12-24 Charts from 1 month up show one point a day, the closing price; automatic world prices show «قیمت جهانی (LME)». On staging; not published.
- 2026-12-24 Automatic world prices from brsapi.ir (source «LME», 4 metals, every 5 min). The admin saves the key himself on «منابع قیمت» (role admin, write-only). On staging; not published.
- 2026-12-24 Three articles (aluminium dross/chips, ingot vs billet vs slab, how scrap is priced) and six analyses (copper ×2, aluminium ×2, zinc, lead) with the owner's charts: `config/seed/reference/70-articles-3-dey.yaml`. On staging for the owner to read; not published.
- 2026-12-08 Broken image after garbage collection (owner): the registry's garbage collection ran while Release pushed,
  so `api:sha-f6e62fd96622` lost its config blob; staging's migration job couldn't pull it and 00266–00267 waited a day.
  Fixed by a new Release. Release now checks every pushed image can be pulled before it bumps staging
  (`deploy/ci/verify_image.py`), and OPERATIONS.md R8 is the garbage-collection runbook (no Release running, restart
  the registry pod after).
- 2026-12-07 Registry cleanup (owner): the ArvanCloud registry filled up on 2026-12-06 (~265 builds per image, nothing
  deleted), so Releases 298–300 couldn't push. *Registry cleanup* now deletes old tags after each Release and daily,
  keeping the tags in use, the newest 15 `sha-…` and 10 `v…` (`deploy/ci/registry_cleanup.py`). Whether the space comes
  back depends on ArvanCloud's garbage collection: check the used space in the panel after the first run.
- 2026-12-06 Real auctions of 14 Azar 1405 (owner's Word file, «مزایدات ستاد ایران») added to STAGING through the demo seed `config/seed/demo/31-auctions-14-azar-1405.yaml` (13 notices; notice/party numbers, deposit and prices are in the Gold details text because the table has no such columns). Left out: two notices with no quantity (Shahrud 1105003309000010, Semnan 1105003309000009). Deadlines (owner): the 8 Anjirak notices end 6 Dey 1405 12:00 (from the picture in the file), the other 5 end 18 Azar 1405; status stays «در حال برگزاری». Deposit/base price stay as text (owner: no new columns). The 4 «(نمونه)» demo auctions are deleted (migration 00267 + their seed file removed). Production: the owner enters auctions in the admin himself.
- 2026-12-08 Real auctions of 15 and 16 Azar 1405 (owner's two Word files) added to STAGING the same way: `config/seed/demo/32-auctions-15-16-azar-1405.yaml`, 18 notices (11 + 7). Each notice's own end date («تا …») is its deadline (26 Azar … 6 Dey 1405, end of the day, Tehran). A quantity with no unit is read as kg (base price × quantity matches the total); the 11 t notice is 11 000 kg; transformers and meters are in pieces. Metals are guesses (transformers → copper, meters → aluminium, the Isfahan university and Zanjan multi-item notices → iron with all lines in the details). Production: the owner enters them himself.
- 2026-12-12 «مس کابلی سیاه» (copper scrap) was hidden by accident on 2026-12-08: 00270 hid every product with slug `copper-cable-%` and the scrap product matched. Migration 00297 shows it again (history was kept).
- 2026-12-12 Production `web.indexable` set to true (owner said yes): robots.txt allows crawling, noindex gone. Owner next: Search Console + Bing (DNS TXT, submit /sitemap.xml). Found while there: production still runs `api.paymentGateway: mock` and `global.env: staging` (test mode) — the mock gateway activates a plan without paying, so `payments.enabled` must stay OFF until the real gateway (F13); a direct /checkout URL is the way around the buttons.
- 2026-12-13 The 1-day chart range is gone from the chart page (owner: it says nothing). Web only: `RANGES` in `chart/page.tsx`; the API still accepts `1D`, and an old `?range=1D` link shows 1M.
- 2026-12-13 No «0 %» after a price is saved again (owner): for WORLD and IME series, when the latest price equals its previous close, the lists/stream snapshot (`ListLatestPrices`, new column `step_prev_close_minor`, `listedPrevClose` in `internal/api/prices.go`) measure the change from the last DIFFERENT published price of the last 14 days. Other markets unchanged; the price SMS and alerts still use the stored previous close (no repeat SMS on a re-save). No Go test added (no local Go): CI only. Known gap: the live (SSE) event right after a re-save still carries the plain previous close until the page reloads.
- 2026-12-13 «Gold badge but a page says it needs a Gold plan» again on the main site (owner): parallel renewals on 2 web pods race for the one-time refresh token. Owner OK: Keycloak `revokeRefreshToken` false, set by the profile job from `keycloak.revokeRefreshToken` (values; staging `"false"` first). Checked on staging by the owner; production set the same (`revokeRefreshToken: "false"`) on 2026-12-13.
- 2026-12-14 Free price-SMS metals on the launch gift (owner): a gift holder chooses metals for free until the gift ends (30 Azar): `POST /v1/me/sms-settings/gift-metals`, `SmsSettings.giftFree`, no order; account form shows «افزودن رایگان». Released v0.85.0. After the gift ends the metals stop with it; a paid plan needs a new choice.
- 2026-12-14 IME prices of 23 Azar 1405 (owner's four exchange files: iron/steel, aluminium, copper, iron ore), migration 00307: 39 weighted-average prices for 39 symbols, all products the site already has; same rules as 00304. Generator: `history-import-scripts/ime_day_23.py`. Open (owner, 2026-12-14): «Gold badge but locked page» still seen after the 12-13 Keycloak fix; asked for page and timing.
- 2026-12-15 Up to 5 phone numbers with labels (owner): `contact.phones` in the site settings (`ContactPhone`: number + label ceo / executive / support / sales, or none), `phone` mirrors the first number (older readers and the JSON-LD keep working); the admin «تنظیمات» has an add/remove list, the footer, the contact page and the static pages' contact block show every number with its label. A save that sends only `phone` still works (one number). Social links stay one per network (owner: not needed now; if needed later, same pattern). Built on staging for the owner to try; not looked at in a browser by Claude.
- 2026-12-15 Auctions of 23 Azar 1405 (owner's Word file «مزایدات 23 آذر», «مزایدات ستاد ایران»), migration 00309: 5 metal notices (iron ×2, copper ×2, aluminium ×1; ids b061–b065), same shape as 00306. Left out, owner decides: notice 1 (Lorestan silos, no metal named) and notice 6 (scrap batteries). Notice 2 names iron, aluminium, pipes and wood together and is added as iron (its end date is written «9/10/140» in the file; 1405 meant). Owner then said notice 6 are lead batteries: migration 00310 adds it with the metal lead (26 pieces, id b066). Notice 1 (Lorestan silos) is still left out.
- 2026-12-15 Buying closed = nothing to buy on the site (owner): the production flag `payments.enabled` was ON with the mock gateway (anyone could «pay» for free); the owner turned it off 2026-12-15 (API `purchasable:false` checked). Web: no renewal banner and no price/pay form in the SMS-metals card while it is off (`lib/plans.ts` `paymentsOpen`); a gift holder's metals stay free while buying is closed even if a longer plan is current (`smsSettings`). **Before launch:** real gateway first, then the flag (the admin refuses to turn it on while the gateway is the mock). Check the orders list for any mock order.
- [ ] Price-alert SMS for long product names (owner, 2026-12-14): sms.ir refuses a parameter over 25 characters (status 114), so every ±10 % alert of an IME product was refused («هشدار تغییر ۱۰٪», 6 lost on 23 Azar). Built on staging: `alerts.ProductParams` cuts the name at word boundaries into 2 or 4 pieces (templates `price_alert_2`: PRODUCT1 PRODUCT2 PRICE CHANGE, `price_alert_4`: PRODUCT1..PRODUCT4 PRICE CHANGE), `FitParam` shortens PRICE/CHANGE (threshold alerts say «بیش از/کمتر از»), and a temporary sms.ir failure (unreachable, 5xx, 429, no credit) is retried up to 3 times, 10 minutes apart (`NotificationTries`, rows `<key>#tryN`). **Owner next:** create the two templates in the sms.ir panel and give me the ids; then add `price_alert_2=<id>,price_alert_4=<id>` to `smsir.templates` (staging, then production: owner OK). Until then long-name alerts wait (no failed row; retried for 36 h). Personal alerts (above/below) with long names are skipped the same way and stay armed. Migration 00308 lets the 23 Azar IME load send the «updated» SMS (00304/00307 kept loads out of the SMS; from now on exchange loads send it, owner's decision). 22 Azar IME load never sent an SMS for that reason. 2026-12-15: owner created the templates (ids price_alert_2=351984, price_alert_4=644369, set in the staging and production values); check on production that a long-name ±10 % alert is delivered, then tick this.
- 2026-12-13 IME prices of 21 and 22 Azar 1405 (owner's four exchange files: aluminium, iron/steel, copper, iron ore), migration 00304: 46 weighted-average prices (value / volume, Rial per kg) for 43 symbols, all products the site already has; same rules as 00282 (10-day rule for the daily change, out of the price SMS). Released v0.82.0. The owner's «save again at the current price» upload of that day was later than the trade day's noon and kept the old price as the latest, so migration 00305 saves each symbol's last trade price again as a price of now (only where the latest differs). Lesson: load exchange prices BEFORE the owner's re-save upload, or save the last trade at the load time. Open (owner, 2026-12-13): «Gold badge but a page says it needs a Gold plan» came back on the main site; see the 2026-12-08 line below (several web pods race on the token renewal).
- 2026-12-13 Owner's three fixes: (1) the admin showed a fall as «+3.33%»: the API's `jumpBp` was the ABSOLUTE move (used by the outlier gate), now `prices.SignedJumpBp` is what staff see (bulk preview, price entry, quarantine, point list); the gate still uses the absolute one; SMS alerts were already signed (`ChangeFrom` + `FormatBp`, tested). (2) Compare chart draws the real PRICE when all lines share one unit (switch to % change; different units stay %). (3) Home page on phones: plan cards, «چرا الان‌فلز»، latest auctions and analyses slide sideways (scroll-snap). Checked on staging only.
- 2026-12-13 Chart page, compare tab: the slots («+ افزودن کالا», «نمودار N») have a search box like the single chart's product field (owner): `SlotSelect` is now a button + search list over the grouped products (same `/api/chart-options` list), the Persian normalisation moved to `apps/web/src/lib/search-norm.ts`. Checked on staging only (no local stack).
- 2026-12-13 The auctions of 21 Azar 1405 (owner's Word file «مزایدات 21 آذر»): migration 00303, 3 notices (copper wire scrap 40 t, two iron). Left out and asked: notice 2 (power-plant furnace residue and ash, not a metal); the file's notice 5 is an empty template.
- 2026-12-13 Two aluminium IME groups renamed (owner; migration 00302): «شمش آلومینیوم بورس کالا» → «شمش خالص آلومینیوم بورس کالا», «آلیاژ آلومینیوم بورس کالا» → «شمش های آلیاژی بورس کالا». Only the group name; series slugs unchanged. The «گروه» column of the bulk Excel files (history-import-scripts/bulk_excel_public.py) shows the new names after a regeneration.
- 2026-12-13 The 6 auctions of 18 Azar 1405 (owner's Word file «مزایدات 18 آذر»): migration 00301 (staging + production, ids b044–b049, deadline = each notice's «تا» date, created_at = its start date). Metals read plainly: galvanized pressed scrap = iron (owner may change it), notice 1 (Alborz education, quantity 1) = one lot (piece). The 21 Azar file comes next.
- 2026-12-13 The four factory beams «تیرآهن 18/20/24/30 ذوب آهن کیلوگرمی 12 متری کارخانه» are per KILO (the names say so, and the owner's 21 Azar file gives per-kg numbers): migration 00300 puts them back to «kg» and divides their bar-scale history by the 12 m bar weight (226 / 270 / 370 / 510 kg; 18 uses 18.8 kg/m, not in the owner's list) so the chart keeps its shape. The other per-bar rows (copper pipes, Fayco beams) were checked against the 21 Azar files: no unit mismatch. Owner: confirm the 18 kg weight if he knows it.
- 2026-12-12 Plan buttons: production's `/v1/plans` says `purchasable: true`, so v0.77.0 still sent a click on «خرید» to the checkout. While the launch gift is on (flag `launch.gold`), the paid plans' buttons now always show the gift note (guest: «ثبت‌نام تا ۳۰ آذر رایگان»; holder: «اشتراک طلایی شما … فعال شد») and never open the checkout. When the gateway is connected, switch the flag off in admin → «قابلیت‌ها».
- 2026-12-12 Prices table, third time (owner, signed in, 1917 px screen + sidebar: the box is only ~1180 px and full dates made it overflow): the daily-change amount column shows only from 2200 px, dates may wrap. The % column stays. Still to decide: whether to bring the amount back (e.g. in the group row / on hover).
- 2026-12-12 Prices table again (owner, 1257 px screen still scrolled): the daily-change amount column now shows only from `2xl` (1536 px), `xl` padding smaller. Plan buttons: the launch-gift holder is told «اشتراک طلایی شما تا … فعال شد» instead of being sent to pay.
- 2026-12-12 Prices table (owner screenshot): on a laptop width the 8-column table was wider than its box and had to be scrolled; cell padding is smaller below `xl`, the 760 px minimum width is gone and the «تغییر روزانه» amount column shows only from `xl` up (the % column stays).
- 2026-12-12 A metal's price table (owner): the «مواد اولیه معدنی» part is gone; its free-market products (iron: pellets, ores, sponge iron …) sit under «بازار آزاد» with the others; aluminium's three loose raw products form a card titled «مواد اولیه معدنی» (was «بازار»). IME raw products stay under «قیمت جهانی و بورس کالا».
- 2026-12-12 Chart page filters (owner): after the metal, «دسته» = مواد اولیه معدنی / محصولات / ضایعات and a new «منبع قیمت» = جهانی / بورس کالا / بازار (`kindOf`, `sourceOf` in `lib/chart-picker.ts`, URL `cat` + `src`; the compare slots keep the old grouping). The plan buttons, while paying is closed and the launch gift is on, show «ثبت‌نام تا ۳۰ آذر رایگان» on click (`GiftNote`). The owner wrote 31 Azar; Azar has 30 days, so 30 Azar (as the gift).
- 2026-12-12 The 13 held rows of 21 Azar written as in the owner's files (00299; the 4 beams per bar carry per-kg-looking numbers, he chose to keep them: ask for the per-bar prices). Plans tabs on phones (badge wrapped inside the tab) and the free plan's «۰» (looked like a dot) fixed.
- 2026-12-12 Bulk price preview (owner: the panel «reads prices wrong»): checked the Excel reader against openpyxl on all 56 of the owner's files (136,714 cells, 0 differences) and the plan step on 3 days of files (0 mismatches). Real causes found and fixed: dollar amounts were shown rounded to whole dollars (90.74 looked like 91) — now exact in the bulk preview, price list, history and quarantine pages (`exactAmount`); a series twice in one file showed the last price but saved the first — now skipped and listed; the preview row number is now the file's row. Still open: a real failing example (screenshot of the preview next to the Excel row) if «previous» still looks wrong.
- 2026-12-12 Launch gift (owner): free Gold until the end of 30 Azar 1405 (22 Dec 2026 00:00 Tehran) for every account with a mobile number and no running plan, because the payment gateway isn't connected yet. Migration 00296 (unique index + flag `launch.gold`, on), `subscription.Resolver` gives a manual `launch-gift` subscription the first time it sees such a free account (existing users too), `/v1/site` `launchGold`, a bar under the header (guests: offer + sign-up button; gift holders: «فعال شد تا …»), switch in admin → «قابلیت‌ها». Left: after 30 Azar switch the flag off / remove the bar; when the gateway is real, decide what happens to gift holders who buy (their Gold would queue after the gift).
- 2026-12-11 Go 1.27.5 (six standard-library advisories: encoding/json GO-2026-7038, net/http and mime/multipart GO-2026-7037 and others; govulncheck failed every change until then). Dockerfile `GO_VERSION`, `go.mod`, `mise.toml`.
  Same change: react-router 7.18.5 (CVE-2026-139995, -139996), source-map-js 1.3.0 (CVE-2026-93749) and klauspost/compress 1.20.2 (CVE-2026-116591) for the trivy scan.
- 2026-12-11 Three admin watchers (owner): (1) «گزارش کار کارمندان» page (admin only, settings group): the audit log with day range, staff-name and action-prefix filters, paging 100, a details fold-out of each entry's data (`/v1/admin/audit-log`); (2) dashboard banner when a price source is stale (reuses `/v1/admin/sources` `stale`); (3) dashboard card with the sms.ir credit (`/v1/admin/sms-credit`, `SmsIr.Credit` = GET {base}/credit, cached 1 min, shown only when SMS_PROVIDER=smsir with a key; turns red at 0). Not verified against the real sms.ir: that the key may read `/credit` and in what unit `data` comes. Left: a low-credit threshold the owner picks, an Excel export of the audit log.
- 2026-12-10 «گزارش دوره‌ای» (owner: pick a period by hand, see who bought with which plan and what was looked at most, as Excel): admin → تجارت و فروش → گزارش دوره‌ای. Two date pickers; cards for sign-ups, buyers (each once), paid orders, revenue, refunds; a table of purchases per plan and kind (new / renewal / upgrade / downgrade / SMS metal); bars of the most seen metals and sections (from «تحلیل بازدید»). «خروجی اکسل (xlsx)» is a real .xlsx (Go `internal/platform/xlsx`, no library) with sheets summary, plans, buyers (name, mobile, plan, amount), sign-ups (with «has bought»), metals, sections, products, traffic; audited `periodreport.export`. Endpoints `/v1/admin/period-report` and `/export`. No migration. Left: the call list and the users export are still CSV (could move to this xlsx writer).
- 2026-12-10 «لیست تماس» (owner's CRM step 1, admin → کاربران و فروش): three tabs (new buyers N days ago, plan ending in N days, signed up N days ago and never bought), a day picker, CSV export for Excel (audited `calllist.export`), «کپی همهٔ موبایل‌ها», and a call result (answered / no answer / will renew / won't renew / call back) plus the customer's opinion saved as a customer note (00295 adds `customer_notes.outcome`). Friday has no list: Thursday's list also holds Friday's people (marked «از لیست جمعه»). Endpoints `/v1/admin/call-list` and `/export`. Left: a real .xlsx (the export is CSV like the users export); CRM steps 2-3 (customer file page, tasks with owner, tags, per-staff report) wait for the owner's answers on the sales team.
- 2026-12-10 Iron / cast iron holes (owner: use the site's own history): 00294 fills 1,636 days of «آهن سوپر ویژه», «فله حلب نو» and the 5 cast iron scrap series (holes > 31 days, 2024-02 to 2026-01) with another iron price times a ratio (client's 2026-12-01 rule); holes where no other iron price exists (2023-12, 2024-02..04, 2024-05..06) stay. Alloy iron / nail turnings: history is real (Tahmasebi list, alloy 58,000 on 2026-12-01; alloy/special ratio .77-.92); the owner's 17 Azar prices (72,000 / 73,600) are +24/+31 % and were kept as he said today's prices are right.
- 2026-12-10 Scrap history re-check against the 11 Word files (owner, migration 00293): copper pipe history was the Sakhavat «رادیات لوله مسی» (0.48 of cable copper for 4 years); now real pipe quotes (99 days, Hoveida table + Rangin file) and cable x 0.925 elsewhere (567 days, the client's ratio rule); aluminium soft/dry turnings 2026-11-22..30 = Rangin quotes, 2026-12-01 rejected; iron light 221 days and doors 36 days filled from the Hoveida file (existing days stay). Alloy iron (58,000 on 2026-12-01 in Tahmasebi's list) and nail turnings are real: the owner's 17 Azar prices (72,000 / 73,600) are +24 / +31 % above the last file quotes. Still open: cast iron and iron super special/special/oily/galvanized/tin gaps (2024-09..2025-06 and 2025-09..2026-01) have no file with those names.
- 2026-12-10 Bulk price files in site order (owner): the admin's download and the 7 per-metal Excel files (bulk_excel_by_metal/, made by history-import-scripts/bulk_excel_gen.py) now go per metal: world price, minerals, intermediate products (IME boxes, then market boxes in the site's group order, so every rebar/sheet/beam block is together), scrap last; new columns «دسته» and «گروه»; the upload still reads «series» and «قیمت جدید» by title. API: AdminSeries has category, categorySort, group, groupSort, seriesSort. The preview now shows the new price as it will be saved with its unit. Round trip checked on all 2,154 active rows (typed 700000 in 4 spellings -> 7,000,000 Rial / 70,000,000 cents).
- 2026-12-10 Owner: hide Asm Iran (0023), Fakour (0038) and Mahan sized (0016) iron-ore raw rows until their 17 Azar prices are checked (00292, inactive; staff can show them in the admin). Dip in the Ghadir sponge chart on 17 Aban 1405 (430,701 Rial/kg on 15,250 t, base 420,551) is real data from the owner's IME file.
- 2026-12-10 Sponge iron 17 Azar prices were the IME BASE prices (قیمت پایه), not trades (owner confirmed with his file): 00291 sets 8 rows (0039,0043-0047,0049,0052) to the last trade price (61-67M Toman/ton); 0040, 0041, 0042, 0048, 0050, 0051 unchanged.
- 2026-12-10 Sponge iron raw rows' history (owner's IME file tableExport (8), migration 00290): 12 of the 14 rows (0039, 0042-0052) now have the IME history; 0040 (three IME symbols) and 0041 (13 days) keep the old rebuilt history. OPEN (asked the owner): the 17 Azar sponge prices (~44M Toman) are 0.66-0.72x the exchange (61-67M) and the old rebuilt history was ~80M, so the rows show -28..-46 % today; same question for Asm Iran 0023 / Fakour 0038 / Mahan sized 0016 (17 Azar price 0.5-0.65x the exchange).
- 2026-12-10 Iron «مواد اولیه» rows' history (owner: «همین فایل را برای تاریخچه استفاده کن», migration 00289): the old history of the 49 raw rows was about 2x the exchange. 17 rows (10 pellets, 7 concentrate) with an IME symbol of >= 20 priced days and a 17 Azar price within 20% of the exchange now have the IME history (Rial/kg x 1000) before 17 Azar; the 17 Azar prices stay. NOT changed (still the old, ~2x history): sponge iron x14, no-IME-symbol rows, sparse symbols (Ardakan, Sabanoor lump, Sepahan, Zarrin Gohar, Aria Jonoub, Mayar), ambiguous rows (organisation lump/sized, Yazd 0015, Kavir 0035), and Mahan sized 0016 / Asm Iran 0023 / Fakour 0038 whose 17 Azar price is 0.5-0.65x the exchange. Open: ask the owner what to do with those.
- 2026-12-10 Iron ore IME history (owner's file «تاریخچه سنگ آهن», migration 00288): 2,456 weighted-average prices (2021-04 to 2026-12-08) for 70 symbols; 53 new products in the box «سنگ آهن بورس کالا» (29 shown, 24 hidden: no trade since 2025-12-01). Finding for the owner (open question): the market rows «iron-raw» (the 49 raw-material rows) had a history about 2.05 times the IME price (1.7-3.0 by month, e.g. Chadormalu concentrate 31 M Toman/ton on 2 Dec against 15 M on the IME), and his 17 Azar prices are at the IME level (14.8 M): a steady ratio over two years means it is not a unit slip, so nothing was rescaled; waiting for his decision (keep the history, or rescale, or his 17 Azar entry is the odd one).
- 2026-12-10 Auctions page: numbered pages (first, last, two each side of the current one, «…» for gaps; owner: «not just next page»). Released v0.70.0 on production (all of 00282-00287 and the typed date filter); the numbered pages follow on staging first.
- 2026-12-10 Owner answers: the iron-ore IME box stays under the iron IME rows; beam 27 «کارخانه» is per KILO at 147,270 Toman (00287 puts it back to «kg», history ÷ 440). Open: the owner will send the history files of the 49 «iron-raw» rows (ours is ~2.2 times the staging prices since Nov: 31 M vs 14 M Toman/ton for the Chadormalu concentrate, the IME price is 15 M) and of the scrap rows that jumped (copper pipe scrap 1.58 M → 2.9 M, aluminium turnings, iron turnings); then compare with this week's IME ore file and fix the history.
- 2026-12-10 IME changes of +199 % / +144 % (owner): 00282 rebuilt the previous close without the 10-day rule of 00099; 00286 applies it again to every IME row. Lesson: any migration that rebuilds `price_latest` for IME series must null `prev_close_minor` when the previous trade is more than 10 days older. Left to ask the owner: the 49 «iron-raw» rows (his staging prices are 45-54 % lower than the earlier history, which looks twice too high), the scrap rows up 44-83 % (copper pipe scrap, aluminium turnings) and the IME rows whose previous trade of 7 days earlier was a different contract type (spot vs forward, -17 %).
- 2026-12-09 Owner's staging review (migrations 00283-00285, auctions page): (1) the 31 auctions of 14-16 Azar were only on staging (demo seed): 00283 puts them on production with their real publish day (created_at from «تاریخ مزایده»); (2) /auctions got a search box (`q`: title for everyone, place and details for Gold only) and a «تاریخ انتشار» day filter (`date`, Tehran day, chips of the last 14 days); (3) 00284 loads the owner's staging prices of 17 Azar (the 15:35 admin upload from his daily Excel files: 762 market rows) on production, where only 335 prices of his chat lists had gone: his Excel wins (17 aluminium sheets and a pipe differed, iron ore was twice too high, scrap/brass/profiles/angles had no 17 Azar price); (4) 00285: an iron row whose latest price is ≥ 2 million Toman under the unit «kg» (the owner's file gives per-bar prices for 12 m «کارخانه» beams 18-30) becomes a per-bar series and its per-kg history is multiplied by the bar weight (12 m beam: 14 = 155 kg, 16 = 190, 20 = 270, 22 = 320, 24 = 370, 27 = 440, 30 = 510; others by the price ratio); lone price spikes since 2026-09-01 (>12 % from both neighbours that agree within 10 %) are rejected (the 45 mm sheet dip to 121,200). Left: the owner to check the beam charts and the 27 and 30 «کارخانه» prices (both 89,545,450 in his file); an admin auctions search; a check of the staging export of 15:35 against any later uploads.
- 2026-12-09 IME week 14-18 Azar 1405 (owner's six exchange files, migration 00282): 234 weighted-average prices (value / volume, Rial per kg) for 206 symbols (aluminium, zinc, copper, iron, sponge iron); 3 new products (a beam, an angle, a copper cathode) and the iron ore (17 symbols: pellets, concentrate, lump, sized) in a new box «سنگ آهن بورس کالا» under the iron IME rows; a symbol that traded again is shown again. Staging first; production only when the owner says so. Lead and cast iron had no file this week. Left: the owner may want the iron ore under the raw materials instead.
- 2026-12-09 Owner decisions (migration 00281): the irrigation-tape auction is removed (not wanted; the seed file 34 is deleted and the row deleted by id); the «کارخانه» 50 mm sheet (iron-mkt-0074) takes the owner's file history (ends 200 400 Toman, matches today's 200 430) plus 3-7 Dec at the 2 Dec price. All of the above approved by the owner for production ('بفرست روی سایت اصلی').
- 2026-12-09 Gap 3-7 Dec (12-16 Azar, migration 00280): the owner's history files end on 2 Dec and the price did not change until 17 Azar, so the 31 series loaded by 00276/00279 (30 beams + the 50 mm sheet «بنگاه تهران») get the 2 Dec price on 3-7 Dec (owner asked). The «نوار آبیاری» auction (Hormozgan water company, 750, base 85 100 000, total 63 825 000 000, 17/9-13/10/1405) was left out as not a metal; add it if the owner wants.
- 2026-12-09 Owner's file `black_sheet_50mm_oxin_history.xlsx` (migration 00279, production too): real daily history of the 50 mm black sheet «اکسین اهواز 12000*2000 فابریک بنگاه تهران» (iron-mkt-0075). It replaces what 00276 put there (that file's sheet column was the «کارخانه» one); the «کارخانه» product (iron-mkt-0074) keeps its older history, which differs from the owner's file column (92 900 vs 103 000 at the start): ask the owner if he wants that one replaced too. The 7 per-metal bulk-entry Excel files (current prices, the new list) are in `bulk_excel_by_metal/` (not committed).
- 2026-12-09 PRODUCTION data of 17 Azar 1405 through git (owner approved explicitly: «خودت روی سایت اصلی بگذار»; migration 00278, not gated): today's 335 prices (same numbers as 00271/00273/00275, manual + published, source «بازار»), the 11 auctions of 17 Azar (fixed ids, safe to run twice) and the dollar 293 000 Toman. Not entered through the admin, so there is no audit row for them; the CSV `production_bulk_prices_17_azar.csv` is no longer needed. The dollar integration test now starts from 293 000.
- 2026-12-09 Owner's history file `ibeam_sheet_history.xlsx` loaded (migration 00276, real data, production too): daily history 29 Nov 2021 – 2 Dec 2026 (1605 days) for the 29 per-bar beams and the 50 mm black sheet; it replaces the estimate of 00274 for the beams (points before 8 Dec). The file says the sheet is «فابریک کارخانه»; it went to the «… فابریک بنگاه تهران» product (the «کارخانه» one already had history). 3 days after 2 Dec to 7 Dec have no point (the file ends 2 Dec). Auctions of 17 Azar 1405 (12 notices, owner's Word file) on STAGING via `config/seed/demo/33-auctions-17-azar-1405.yaml` (11 loaded; the drip-irrigation tape notice is not a metal and left out; Alborz battery lot = lead, 1 lot; Jooybar multi-item = iron with the lines in the details). Dollar 293 000 Toman on staging (00277); on production the owner types it. Production: the owner enters the auctions himself.
- 2026-12-09 Owner feedback on the restructure (migrations 00274, staging prices 00275): new unit «متر» (`meter`) for cables; the 53 «کابل افشان N*A» sizes are back (per metre, today's prices on staging; the single «کابل افشان» is undone, the per-kg note is no longer open); aluminium tubes are ONE group «لوله آلومینیوم» with the 3 alloys inside; the 29 per-bar beams without history got the Zob Ahan per-kg history × the bar weight of the owner's list (3 weights not in the list use a size default: Aryan 24, Ahvaz 14, Yazd 24). Owner will give the history of the 50 mm Oksin Ahvaz sheet. The calculator is for scrap only and is not on production yet.
- 2026-12-08 Product restructure, part 2 (iron; migration 00272, staging prices 00273): black sheets in one group per thickness («ورق سیاه N میل», the owner's 118 rows; the 4 Atiyeh 12000*1500 rows with price 15,910 are left out), beams one group per factory (9 factories, 46 rows: per bar «شاخه» or per kg), rebar grouped by factory («میلگرد <کارخانه>», 32 groups). Histories: products that already had one keep it; the others get a copy of the history of the closest-priced product only when within 10 % (81 of the sheets, 7 of the 36 new beams); the rest start with today's price (per-kg beam histories cannot serve per-bar prices; converting them with the bar weights from the owner's list is possible if the owner agrees). **Open:** the same by-factory grouping for «نبشی / ناودانی / ورق / تیرآهن / میلگرد بورس کالا» (ask the owner); the cable «کابل افشان» per-kg price; the production bulk Excel (the owner uploads it after the publish).
- 2026-12-08 Product restructure, part 1 (aluminium + copper; migration 00270, staging prices 00271): 3 aluminium tubes (alloy 6000/6061/6063; the other 258 tubes hidden), one «نبشی آلومینیوم ساده», «پروفیل اختصاصی استاندارد» in «پروفیل آلومینیوم», «توری پلیسه تبدیلی» hidden, aluminium sheets = the owner's 64 (other sheets hidden: wood pattern, anodized, 1100, 5052, 7075 …), copper pipes per bar (unit «شاخه», length in the name; one new pipe Babak 0.81 7/8" 6 m with the history of the closest-priced pipe), one «کابل افشان» (history of 3*70+120; **its price is still the old per-metre number: the owner enters the per-kg price**). Nothing deleted (hidden only). The prices of 17 Azar are on STAGING only (00271 writes only where the demo seed ran); production: the owner uploads «ورود گروهی». **Next:** iron (sheets by thickness without the Atiyeh 15,910 row, beams by factory per bar / per kg, rebar by factory), then the production Excel.
- 2026-12-08 New price unit «شاخه» (`bar`, migration 00269; OpenAPI `Unit`, Go labels, web table/ticker/chart/hero, admin catalog/prices/bulk): for copper pipes and iron beams priced per bar (owner). Never converted to kg or ton, no weights; the calculator skips these products; price alerts work per bar. **Next (separate ships):** aluminium (3 tubes, profile, no mesh, one angle, sheets), copper pipes per bar + one «کابل افشان», iron (sheets by thickness, beams and rebar by factory), today's prices, then the production bulk Excel.
- 2026-12-08 Owner's site fixes, part 1 (staging): the price filters «محصولات میانی / ضایعات / مواد اولیه» no longer list world prices (they show only under «همه»); the compare chart starts empty (no 4 default metals) and its «افزودن کالا» select no longer widens the page on phones; the whole analysis card opens the analysis, not only «مطالعه»; «آهن سنگین» hidden from iron scrap (migration 00268, history kept). **Open, waiting for the owner's answers (2026-12-08):** aluminium tubes → 3 products (alloy 6000/6061/6063), «پروفیل اختصاصی استاندارد» into «پروفیل آلومینیوم», delete «توری پلیسه تبدیلی», one «نبشی آلومینیوم ساده», new aluminium sheet list; copper pipes in Toman per branch with branch length, one «کابل افشان»; iron: sheets by thickness (list from the owner), rebar/sheet/beam grouped by factory (needs a factory level), beam per branch with length; today's prices of these on staging; the «Gold badge but locked content after ~5 min» session bug (auth: look first, owner OK before changing). Questions sent in chat.
- 2026-12-08 «Gold badge but locked pages after ~5 minutes» (owner): likely cause = at token end (5 min on the main site, 30 s on staging) a page's parallel requests all renew the same Keycloak refresh token (it works once), the losers render the guest view. Fix on staging first (1 web pod): `refreshTokens` in `apps/web/src/lib/session-refresh.ts` now shares one renewal per refresh token on a server for a minute. **Open:** the main site runs 2-6 web pods, so requests on different pods still race: if staging confirms the cause, add session affinity on the web ingress or a shared store for the renewal (auth/deploy: owner OK). Check `/api/session/ping` (`detail`) right after it happens.
- 2026-12-06 20 SEO articles for the «مقالات» section (config/seed/reference/66-articles-metals.yaml, written by Claude at the owner's request; no price numbers, links to the live price pages): alloys, ingot purity, price factors (aluminium, copper, dollar, LME, IME), brass/zinc/lead/cast-iron/iron scrap and grades, rebar, safety, chart reading, scrap checklist, density and melting points. Each has a drawn cover (apps/web/public/articles/<slug>/cover.jpg, made by history-import-scripts/article_covers.cjs) and an English version (title_en, body_en). Later: the owner reads them (they are ordinary articles after the first deploy: the seed never overwrites edits, so a fix = admin or a migration), English is still switched off on the main site, a second batch.
- 2026-12-06 Released v0.63.0 to production: all intermediate-product histories (00164-00263), the /prices crash fix, API gzip. The staging rollout had been stuck ~15 h because migration 00202 reached main after 00203-00219 (goose skips a lower number); the programmer ran it by hand. Rule: a new migration number must be above main's highest. Production checked: 36 pages 200 (fa/en, phone/tablet/desktop), 2,331 series as on staging.
- 2026-12-06 «Biggest gainers/losers» on /prices (Movers.tsx) now rank only the products priced on the latest day that has prices IN THEIR MARKET (Tehran time): the list stays (even for days) until staff enter new prices, then it shows those (owner). Per market so that daily world prices do not push out the hand-entered domestic ones. A weekly IME product joins on its trading day only.

- 2026-12-05 /prices (all metals) crashed with a 500 on staging since the compact price-bar feed (#239): a row that is also a bar entry (world and IME rows) had a live value without the change amount and `formatChangeValue` threw. Fixed in #249 (the live value takes the change from the page's own row; the table shows a dash when no amount is known). Found by running the web app locally against the staging API. Lesson: after a change to what feeds `useLive`, open /prices (no metal, no filter) and /prices?category=scrap, not only one metal's page.
- 2026-12-04 Nine more aluminium profile products (owner, names from the client): «پروفیل سفید تبدیلی», «تبدیلی توری خور», «سفید تبدیلی داخل رنگ», «سفید تبدیلی لیبلدار», «اختصاصی تبدیلی», «آبکاری تبدیلی», «سفید استاندارد», «آبکاری استاندارد», «سفید استاندارد لیبلدار» in the group «پروفیل آلومینیوم» (00122, market «بازار», per kg). They show on the site once they have a price: waiting for the prices.
- 2026-12-04 Alloy note looks like a note (owner): the «brass and cast iron have no minerals» line is now a soft gold box with an info mark (EmptyNote in PricesView), and the world price (LME, scope global) is no longer listed under the category «مواد اولیه معدنی» for any metal (it was filed there in the data; brass showed it). Seen locally against staging data; check on staging.
- 2026-12-04 Brass and cast iron «مواد اولیه» (owner): both are alloys with no mineral raw materials, so choosing them with the category «مواد اولیه معدنی» on /prices shows «{metal} آلیاژ است و ماده معدنی ندارد؛ …» instead of the plain «no price» line (PricesView, message alloyNoMinerals fa/en). All the raw-material histories are loaded (aluminium, copper, zinc, lead, iron).
- 2026-12-04 Chart dates in Persian read right (owner): the hover tip and the bottom axis of the price charts showed «آذر ۱۷ ۱۴۰۲» because the chart runs left to right; the date is now isolated as right-to-left, so it reads «۱۷ آذر ۱۴۰۲» (AreaChart and CompareChart; every chart).
- 2026-12-05 gzip for API JSON answers (internal/api/routes.go, not the SSE stream): the price list is 1.1 MB and took ~30 s to download from outside (first byte 1.2 s, the query itself 15 ms). Compressed it is about a tenth. Check on staging after the rollout works: `curl -H 'Accept-Encoding: gzip' -w '%{size_download}'` on /v1/prices.
- 2026-12-04 Faster /prices and /chart (owner: they took 3–5 s on staging): the API caches the price list (10 s) and the chart history (30 s) in Redis (internal/platform/respcache; every price write renews it, access checks still run before the cache, refund-rule usage still counted); the web page /prices reads the list once instead of twice and /chart loads the main chart and the compare charts at the same time. Measure on staging before and after (before: /prices 3 s, /chart 5 s to first byte). The /chart page also loads the related articles at the same time as the history now. Next if still slow: a lighter list endpoint (the list is 1.1 MB JSON, no gzip).
- 2026-12-03 Integration tests were over CI's 10 minute limit (every test ran all 7.6 MB of migrations and the seed; found by running CI's `go test -race` locally in Docker): testdb now builds one migrated and seeded template database per migrations+seed hash and copies it for each test (internal/testdb); the API tests take 50 s instead of over 10 minutes. Old `it_tpl_*` template databases in a dev Postgres can be dropped by hand.
- 2026-12-03 Released v0.57.0 (owner checked on staging; every price re-checked against the Excel files: 4,047 aluminium and 36,423 copper prices equal): copper raw-material history (client's Excel): 00104 and 00105 (two files, 2 MB in one broke the integration tests) reject the earlier prices of the 27 oxide ore, cement and sulphide concentrate series and writes 36,423 real daily prices (1,349 days each), latest prices rebuilt, no price SMS. Generator: history-import-scripts/copper_minerals_gen.py. Tested twice on Postgres 16.
- 2026-12-03 Released v0.56.0 (owner checked on staging): aluminium raw-material history (client's Excel; still ask the client the source of the fractional values): 00103 rejects the fake prices the owner had typed on bauxite, alumina and aluminium fluoride and writes 4,047 real daily prices (1,349 days each, 2023-03-25 to 2026-12-02), latest prices rebuilt, no price SMS. Generator: history-import-scripts/aluminum_minerals_gen.py. Tested twice on Postgres 16 (idempotent).
- 2026-12-02 IME rows hidden (client): the two copper cathode rows whose producer is «تماس» (nobody knows who it is) and the 26 old IME rows that are in none of the client's files and have no price (00102; inactive, so staff can show them again in the admin). Still to ask the exchange who «تماس» (TMS) is.
- 2026-12-02 Icons metal by metal, second round (client): copper (melting mould, slag ladle, milled copper as powder, sheets as a stack), zinc (soil heap, rocks for lumps, sheets), lead (crumpled soft scrap, strips and curls for hard scrap, dry battery and motorcycle battery), brass (perforated clippings, yellow brass bars and tube, white brass tap, pipe and rod, mixed), cast iron (small and large scrap, small and large ductile, turnings, Ni-Hard liner), iron (bloom, plain rod, heavy, special, super special, galvanized, alloy, wool and chip turnings, oily sheet, light, tinplate, windows). Every sheet (aluminium too) is now a stack of flat sheets. Milled copper: a mound of fine powder grains (client chose option A).
- 2026-12-02 Home price cards (client, approved mock-up): the dark metal card with the periodic-table style tile (metal colour, dark outline, atomic number, symbol), the price, unit, change, source and time, a halo and a bar in the metal's line colour; the «به‌زودی» card matches (PriceCard, MetalCardTile, cardLook). No sparkline yet (the mock-up had one; the home rows carry no history).
- 2026-12-02 Chart dash styles fixed (client's proposal): exchange charts are drawn dashed and scrap charts dotted (the first version still drew them solid)
- 2026-12-02 Icons and chart colours (client): every product row gets a simple line icon of what it is (rebar, beam, ingot, battery … 25 shapes, ProductIcon + product-kind.ts; a product no rule fits keeps the metal's ingot); every metal chart (home, chart page, sub-categories) draws in the metal's colour (metal-colors.ts `chart`); the comparison chart keeps its slot colours. The proposal's look is built too: price tag and halo on the last point, rings on the high and low, the selected range in the metal colour, exchange charts dashed and scrap charts dotted; world-price and ingot rows use the coloured ingot icon. Flat bar (تسمه), ore and concentrate, special iron scrap and copper/brass scrap now have their own icons: only the bare metal names keep the coloured ingot. Aluminium done metal by metal (client, 2026-12-02): own icons for billet, billet and wire rod, sheet coil, profile, soft and dry scrap mixes, beverage can, utensils, profile and branch, soft and dry turnings, piston and cylinder head; next metals in the client's order. Chart-colour proposal picture: docs/design/proposals/
- 2026-12-02 Prices and checkout (client): the «انتخاب فلز پیامک» block on the checkout page stands out (gold frame, dark hint line); with one metal chosen the top gainers/losers are that metal's, and a sort by change orders the products inside each box instead of flattening the list (apps/web PricesView, PriceTable, checkout)
- 2026-12-01 English names of the IME products fixed by hand (00101: 199 names such as «Smelting and Rolling», «Iron and Steel», «Sponge Iron») and the prices page sidebar can shrink on phones (a long product name widened the page to 687 px on a 375 px phone).
- 2026-12-02 Chart page (client): «بورس کالای ایران» is a category of its own in the metal → category → product picker (every metal with exchange products, brass has none), and an exchange chart whose asked range has no trade shows the next wider range with a note instead of «no history yet» (the aluminium oxide chart was empty on 1M).
- 2026-12-01 Chart history of the world and IME prices is open to every plan (client's decision, owner OK 2026-12-02, changes the tier matrix of 2026-10-28): the free plan and anonymous visitors see every range (1D to MAX) of world and exchange series; the history of market prices («بازار»: scrap, intermediate products, raw materials) stays Silver (chart.full). access.OpenHistory decides; chart.history_days is unlimited for all plans; the plans page says «نمودار قیمت جهانی و بورس کالا». SCOPE §5 updated.
- 2026-12-01 Iron IME rows from the client's eleven steel export files (1400-01-08 to 1405-09-10): 00096 adds 1,283 products (367 shown, 916 hidden as not traded since 2025-12-01) to the existing iron IME boxes (rebar, bloom, beam, angle, sheet, channel, slab) and a new box «ریل آهن بورس کالا»; 00097 and 00098 reject the test prices of every iron IME series except the sponge iron, write 33,470 real prices (value / volume per symbol and day, Rial per kg) and rebuild the latest prices, no price SMS. 42 older iron IME products have no trade in the files and stay without a price. 00099: an IME price whose previous trade is more than 10 days older shows no daily change (the top gainers showed +857 % against trades of years before). 00100: English names («type (producer)») for 1,873 IME products, translated word by word with the producers' head words at the end; the live status shows «Reconnecting…» only after a real connection error.
- 2026-12-01 IME history (client's export files, 1400-01-08 to 1405-09-10): 00094 makes every symbol that ever had a priced trade a product with its IME series (242 new next to the 77 the site had; 89 shown, 153 created hidden because they have not traded since 2025-12-01; lead, zinc ore and cast iron always shown), in few boxes that open into the products (aluminium: ingot, alloy, billet and wire rod, oxide and hydroxide; zinc: ingot and the new «خاک روی بورس کالا»; lead: one box with the six export symbols, the deposit certificate removed; copper: cathode, wire rod, wire and rod, slab and billet, slag; cast iron one box; sponge iron its box with 15 more symbols). 00095 rejects the test prices of those IME series and writes 10,754 real prices (weighted average per symbol and day = value / volume, Rial per kg), latest prices rebuilt, no price SMS. Brass: choosing «بورس کالای ایران» on the brass prices shows that no brass product is offered on the IME (brass is an alloy). Left: IME rebar and billet series (iron) are untouched; the hidden products can be shown in the admin if the client wants old symbols.
- 2026-12-01 Lone scrap spikes (client saw the «چدن ریز بار» chart dip to 23,000 on staging): 00093 rejects, in every scrap series, a price more than 15 % from the median of its two previous and two next prices (within 10 days; real steps stay), rebuilds the latest prices, no price SMS. It works on whatever data each site holds, since staging and the main site have prices of their own that my rebuilt test database did not.
- 2026-12-01 Red cable copper's last days as the client gave them (1405-09-07 to 09-10: 2,800,000 / 2,900,000 / 2,980,000 / 3,030,000 Toman): 00092 replaces what the series had on those days (the last day was 3,050,000 from a channel file) and recomputes «مس کابلی سیاه» (red - 0.67 %) for them; no price SMS.
- 2026-12-01 Two brass scrap products removed for good (client: no price source): 00091 deletes «ته میل برنجی» and «شیرآلات برنجی» (hides them instead if they ever got a price). The seed file 45-product-list.yaml still lists brass-fittings (insert_missing, loaded once; editing it would bring back products staff deleted).
- 2026-12-01 Scrap chart spikes (client: «a price that changes by more than 10 % in one day is wrong; use the other scrap of the same metal and a ratio»): 00090 keeps, per scrap series, the largest set of days without a jump over 10 % (the series' main source file counts four times, so one metal's series agree where two files disagree, e.g. Parseh and Hoveida in April–May 2025), replaces the other days (1,294) with the ratio estimate from the same metal's clean series and rejects those with no clean reference (886); plus a generic rule for a lone spike (a day more than 10 % from both neighbours). Checked on a rebuilt database: no jump over the limit remains. 00089: the IME aluminium oxide and hydroxide move from «مواد اولیه معدنی» to the IME rows on top, and the boxes «آلومینیوم نرم/خشک» become «ضایعات آلومینیوم نرم/خشک». Client allowed shipping and publishing this without further OK. Left: the IME copper low-grade slag (سرباره) is still under «مواد اولیه معدنی»; the same move is a one-line change if the client wants it.
- 2026-12-01 Chart page filters (client): the «محصول» list opens only the products of the chosen category (scrap shows only scrap products); the search stays, inside that category (it used to span every category, 2026-11-20).
- 2026-12-01 No SMS when the scrap history goes to the main site (client): 00088, last in the release, sets the scrap series' latest-price updated_at to three days ago and moves the price-update cursors up to it, so neither the «updated» SMS nor the ±10 % alert fires for the imported prices. Run it again after any later migration that loads prices into scrap series.
- 2026-12-01 Cast iron family by the client's ratios and thin scrap series completed (client): 00087 builds ductile large/small, small, turnings and ni-hard as the large cast iron x 0.94216 / 1.07893 / 0.99129 / 0.85316 / 2.17305 (the client's prices of one day), and completes the iron scrap, the copper armature and pipe scrap, the aluminium turnings and radiator from the steadiest product of the same metal (local ratio over 45 days; estimates before the first real price). The large cast iron stays at the files' level (73,000 Toman; the client's 65,806 is 11 % lower), so the others sit about 11 % above the prices the client quoted, by the client's decision. Owner OK needed before the main site.
- 2026-12-01 «ضایعات چدن درشت بار» (client: 66,000 to 72,000 Toman today): 00086 loads the eleventh file's «چدن» (239 days, 2023-01-01 to 2026-12-01; November 66,000 to 73,000). Owner OK needed before the main site.
- 2026-12-01 Scrap holes filled by relations (client: all scrap of one metal is tied by a percentage): 00085 fills every hole longer than 30 days from the steadiest product of the same metal (ratio from the days both have a price around the hole, moved in a straight line), only on days the reference has a real price; the aluminium turnings are extended back to 2022-10 (soft = 0.72 x can, dry = 0.818 x dry scrap, ±12-14 %). Holes with no reference price stay (the shared 2026-02-28..04-16 one; 2024-09..2025-06 and 2025-09..2026-01 of the iron files mostly). Owner OK needed before the main site.
- 2026-12-01 Scrap history follow-up (client answers): 00084 builds «مس کابلی سیاه» = red cable copper − 0.67 % where no post exists, puts the eleventh file's «سنگین» in both «آهن سنگین» and «درب و پنجره آهنی», replaces «فله حلب نو» with the eleventh file's «حلب نو (شرکتی)» (the old prices are rejected, 151 rows kept as rejected) and loads cast iron «ریز بار» (tenth file) and «سوفاله چدن» (eleventh file). Owner OK needed before the main site.
- 2026-12-01 Scrap history, tenth and eleventh files: 00082 fills the thin series from files 10 and the others (yellow and mixed brass, armature, black and telecom copper, red copper 2023, profile aluminium, hard lead, brass turnings) and builds «دم قیچی برنجی» = yellow brass + 10 % and «مس آسیابی» = melted copper + 1.85 % where no post exists (client's rule; the files' own ratios are 1.107 and 1.049); 00083 loads the iron scrap from the eleventh file (daily since 2023-01-01) and the tenth file's iron table. Owner OK needed before the main site.
- 2026-12-01 Lead scrap is four products (client): «ضایعات سرب نرم», «ضایعات سرب خشک», «باتری خشک», «باتری موتوری» (00080 shows the two battery products again and hides «ضایعات باتری سربی» and «ضایعات لوله و ورق سربی»; owner OK needed before the main site). Scrap history, ninth file («فلزات رنگی مهدی دانش») and the batteries from all files: 00081 adds 2,350 prices for 18 series (batteries: 643 and 621 days since 2022-11 from the Parseh file, the other channels only where they agree).
- 2026-12-01 Scrap history, eighth file («قیمت ضایعات فلزی هویدا», owner of the channel agreed by phone): migration 00079 adds 1,865 prices (2025-03-18 to 2026-12-01, 10 series: red and melted copper, soft/dry aluminium, can, piston, ring, brass radiator, white brass, soft lead) on days that had no price; one digit typo corrected, far-off prices left out.
- 2026-11-20 Raw materials priced per ton (client + owner): migration 00059 moves every Toman series of a raw-materials
  product (market and IME) to Rial/ton, its stored prices, previous closes and alert thresholds ×1000. The site and the
  admin show each series in its own unit («تومان/تن»); the chart opens per ton for them; the daily Excel file's «واحد»
  column says so.
- 2026-11-20 Staging deploys stuck (sync failed 5 times): its disk filled up, the kubelet deleted the unused pause
  image, and docker.io can't be reached from Iran, so no new pod started. Copied it back from production, capped the
  journal at 300 MB, re-synced (migrations 00057–00058 applied). k3s system images are now in `deploy/mirror-images.txt`.
- 2026-11-20 The client's iron list (Excel), every producer its own row (client): 00057 adds 52 raw rows (گندله, سنگ آهن و
  کنسانتره, آهن اسفنجی), 857 intermediate rows in eleven groups (rows the file repeats word for word once: 22) and 289 IME
  products, one per symbol, in seven groups. 00058 (owner OK before the main site): scrap named as in the file; four
  scrap rows not in the file and the nine generic rows hidden. The admin's Excel upload now sends files over 500 rows in
  parts (the API takes 500 per call; iron alone is 1,211 and every metal's daily file is more).
- 2026-11-20 The client's cast iron list (Excel): a group «شمش چدن» (خاکستری and داکتیل renamed from the existing rows,
  خام and کوره بلند new) and the IME «شمش چدن (ذوب آهن اصفهان)», the one symbol in a year of trades (00055). 00056 (owner
  OK before the main site): scrap named as in the file; the generic «شمش چدن» and «ورق چدن» hidden.
- 2026-11-20 Keycloak 26.8.2 (image 26.8.2-3): its OpenJDK 21.0.13.1 fixes CVE-2026-114938 ("Java4Shell", CRITICAL, remote
  code execution), which made Trivy stop every release (owner OK).
- 2026-11-20 Chart page: the product field has a search over all the metal's products (client: too many to scroll).
- 2026-11-19 The client's brass list (Excel): no raw materials and no IME (an alloy; client). Migration 00053 adds 121
  market products in «لوله برنجی» (18), «ورق برنجی» (24, «… ضخامت 0.3 میلیمتر با ابعاد 660*2000 آلیاژ 70b به صورت شیت»),
  «میلگرد برنجی» (55, «… قطر 30 میلیمتر»), «تسمه برنجی» (24, «تسمه برنجی 25*25») and the scrap row «ته میل برنجی». 00054
  (owner OK before the main site): scrap named as in the file; «لوستر برنجی» and the four generic rows hidden.
- 2026-11-19 The client's lead list (Excel): migration 00051 adds «کلوخه سرب اکسیدی/سولفیدی» (3–10 %), «کنسانتره سرب
  اکسیدی» (45–70 %), «شمش سرب کارگاهی», «ورق سربی» 1 and 2 mm, two scrap rows, and on the IME «گواهی سپرده شمش سرب»
  (lead ingot has no IME trades; the deposit certificate trades daily, client OK). 00052 (owner OK before the main
  site): scrap named as in the file; «باتری خشک», «باتری موتور», the generic «ورق سرب» and IME «شمش سرب» hidden.
- 2026-11-19 Zinc ingot in «بازار» (client): «شمش روی با خلوص 99.97%» and «99.98%» in a group «شمش روی» (00050).
- 2026-11-19 The client's zinc list (Excel): migration 00048 adds «کلوخه روی اکسیدی» and «کلوخه روی سولفیدی» (16 grades
  each; the file's one «اکسیدی ۸%» row inside the sulphide list added as sulphide), «ورق گالوانیزه» (22, thickness and
  width) and 31 IME ingots, one per traded symbol, in «شمش روی بورس کالا». 00049 (owner OK before the main site): scrap
  named as in the file; the generic «سنگ معدن روی» and IME «شمش روی» rows hidden (the world price stays).
- 2026-11-18 Ticker mixed for real (client): each metal's entries spread evenly over the bar, never two of one metal side
  by side (also across the loop), unless one metal is all there is.
- 2026-11-18 Signed out after ~30 minutes instead of 3 hours (client): parallel requests of one page refreshed the same
  (single-use) refresh token; the losers saved a "signed out" cookie over the winner's. Now only Keycloak saying the
  session is over signs out; a reused token or an unreachable Keycloak leaves the cookie alone (owner OK by phone).
- 2026-11-18 Ticker slower (8 s per entry) and mixed (the metals take turns). Migration 00047 hides the market «مس کاتد»
  and the generic IME «شمش آلومینیوم» (replaced by the client's lists; their world prices stay; owner OK by phone).
- 2026-11-18 The price ticker shows each IME group as one average («شمش آلومینیوم بورس کالا میانگین …», client), world
  price first per metal; IME rows without a group one by one, without the producer. Migration 00046 splits aluminium's
  IME «شمش و آلیاژ» into «شمش آلومینیوم بورس کالا» and «آلیاژ آلومینیوم بورس کالا», and puts the IME copper cathode
  with the IME rows on top.
- 2026-11-18 Copper names as the client wrote them (00044): «لوله مسی ضخامت … سایز … اینچ», «تسمه مسی سایز … ضخامت … با
  خلوص 99.9%», «کابل افشان 1*16»; «ورق مسی» by thickness and size (10, new group); «شمش مس», «بیلت مس» (= the strips)
  and the generic «ورق مسی» hidden, and (00045) the market's «مفتول مسی» (owner OK before the main site). A metal's price table gets a third part,
  «مواد اولیه معدنی» (any market but world prices), between «قیمت جهانی و بورس کالا» and «بازار آزاد».
- 2026-11-18 The client's copper list (Excel): migration 00042 adds 96 «بازار» products in six groups (کلوخه مس اکسیدی،
  سمانته مس، کنسانتره مس سولفیدی؛ لوله مسی by size and thickness، تسمه مسی، کابل مسی) and 21 IME products, one per traded
  symbol (مس مفتول and سیم و مفتول مسی groups; cathode and low-grade slag in raw materials). 00043 (owner OK before the main
  site): scrap in the file's order, «لوله مسی» scrap named «لوله مس», the generic «لوله مسی» hidden (its sizes replace it).
- 2026-11-18 A metal's price groups all start closed (client): the reader opens what they want, or «باز کردن همه».
- 2026-11-18 The admin's «ورود گروهی (اکسل)» takes the Excel file itself (.xlsx) as well as CSV: read in the browser
  (`apps/admin/src/pages/xlsx.ts`, no library; checked against the client's own Excel file cell by cell).
- 2026-11-18 A metal's price table as separate group cards (client approved the mock-up): an open group has a dark
  header with a gold arrow, a closed one a white header with a down arrow; one look for every group (the alternating
  colours are gone), the market as a small label, «باز کردن همه / بستن همه», and «قیمت جهانی و بورس کالا» / «بازار آزاد».
- 2026-11-17 Every box of a metal's table folds (client): small groups like «بیلت و مفتول» too; world prices and IME
  start open, the rest closed until clicked (categories show their count, an average only for a group's sizes).
- 2026-11-17 A metal's price table (client): world prices first, then the IME boxes, then the rest; the boxes and folded
  groups take turns in cream, blue and grey so neighbours are told apart.
- 2026-11-17 Price SMS never twice (client: the IME "updated" SMS came twice): one alerts run at a time (a Postgres
  advisory lock, so a slow run and the next minute's can't both send), and the "updated" SMS is keyed by the phone, so
  two accounts with one number get one.
- 2026-11-17 ±10 % SMS once per price entered (client): a move against the previous close stays on a price nobody
  updates, and the alert went out again every morning at 08:00 (keyed by day). Now keyed by the price point, and only
  for prices written in the last 36 hours, so old moves never go out when a subscriber or this rule is new.
- 2026-11-17 Staff accounts kept out of the website (client): the admin panel and the website share the Keycloak
  session, so «ورود» on the site signed a staff account in silently and it could buy Gold and SMS metals with no phone
  to send to. Now such a sign-in shows «این حساب مخصوص پنل مدیریت است…» with a button that ends that session, and the
  API refuses SMS metals for an account without a mobile number (409 PHONE_REQUIRED) before any payment.
- 2026-11-17 Go 1.27.4 (GO-2026-6859, net/http MaxBytesReader; govulncheck failed every change until then).
- 2026-11-17 The client's aluminium list (Excel): migration 00040 adds 222 «بازار» products in seven groups (شمش، بیلت، ورق،
  پروفیل، نبشی، لوله، قوطی; repeated rows once) and 19 IME rows, one per symbol with its producer (two IME groups),
  additive only. On the prices page a group of 5 or more folds into one row with the average, lowest–highest and average
  change, opened with a click. Migration 00041 (changes existing rows: **owner OK needed before production**): scrap
  names exactly as in the file and in its order, «پیستون» + «سرسیلندر» → one row «ضایعات پیستون و سرسیلندر», and the
  older generic «بیلت/اسلب/میلگرد آلومینیوم» and «سرسیلندر» hidden (inactive, history kept).
- 2026-11-15 Daily prices from one Excel file (client): «دانلود فایل قیمت‌های فعلی» in «ورود گروهی (اکسل)» gives every
  active row with its current price; only changed prices are written in «قیمت جدید», and an empty cell saves the current
  price again for today (site: updated today, 0 %). Files from Persian Excel (Windows-1256) are read too. No "prices
  updated" SMS for a price that equals the previous day's close (MetalPriceChanges).
- 2026-11-15 Site review before pricing (client): no error where no price exists yet (home «قیمت جهانی فلزات» shows each
  metal's «به‌زودی» card, the chart page a calm note, «بیشترین رشد/کاهش» say so); search lists educational articles
  under «مقالات»; the plans comparison fits a phone. SMS stopped on production (sms.ir refused the server's new outgoing
  IP): the client added it in sms.ir; runbook R4b.
- 2026-11-08 The first two «مقالات» (written by Claude, approved by the client): «فرق آلومینیوم نرم و خشک» and
  «انواع ضایعات مس», with our own illustrations (static files under `apps/web/public/articles/`), linked to the metals'
  price pages and a «سؤال‌های رایج» section; added once by the reference seed `65-articles.yaml` (insert_missing),
  then edited in the admin.
- 2026-11-08 Date ranges in the admin (client): the dashboard has «یک روز» / «بازه‌ی تاریخ» (visitors and signed-in
  users summed over the days, sign-ups, metals viewed and the charts for the range, compared with as many days
  before; plans as of the last day); «آمار بازدید» lists any from–to range (up to 366 days) and everyone signed in
  who came in it (days visited, last visit), or one day's users when a day is clicked.
- 2026-11-08 SEO titles and descriptions (client approved the searches: قیمت روز / نرخ روز فلزات و ضایعات, قیمت شمش
  آلومینیوم, کاتد مس, ضایعات آهن…): home, prices, each of the 7 metals (their best-known products), chart, auctions,
  analysis, articles, plans (`seo.*` messages; visible headings unchanged); organization structured data with the
  social links and phone from Settings; the metal pages' breadcrumbs carry the CSP nonce.
- 2026-11-08 Production loads reference data only (owner OK): with the demo profile, each change to a demo seed
  file overwrote the contact details the client set in the admin (last on 2026-11-01). The client confirmed the
  renewal and end-of-plan SMS arrive; alanfelez.com already redirects to alanfelez.ir.
- 2026-11-07 ArvanCloud MCP for Claude in the browser (owner): `https://api.alanfelez.ir/mcp` proxies to `mcp.arvancloud.ir`,
  renaming the caller's `api-key` header to `Arvancloud-Api-Key`; no key stored on our side (ADR-0031, `internal/mcpproxy`).
- 2026-11-05 Admin analytics and sales tools (client, owner OK by phone): «تحلیل بازدید» (products and metals seen by
  audience, section map, sales funnel and the page a plan was opened from, traffic sources with UTM campaigns, devices,
  provinces, site searches; migration 00038, a line in the privacy policy); «گزارش فروش» (revenue by plan and SMS
  metals, monthly revenue now, renewals, plans ending soon) and 30-day charts on the dashboard; users list segments
  for bulk SMS (SMS metal, plan ending within N days, joined, source) in the Excel export; sales notes with a
  follow-up date on each customer (migration 00039) and due follow-ups on the dashboard; «کار کارکنان» (admin only,
  from the audit log); global search (Ctrl+K: users, orders, articles); phone cards for users and tickets.
- 2026-11-04 Staff accounts from the admin («کارکنان», client and owner OK): create with a username and a temporary
  password (first sign-in: own password + TOTP), change the role (view only for sales, support, editor, admin), new
  temporary password, turn off (signs out). Through the API's Keycloak service account (now also query-users and
  view-realm); admin only, audited, never one's own account, never a customer. A new privacy policy written for the
  client (F19: usage records, paid SMS metals, greetings; migration 00037; a lawyer's review stays F8), and
  «مواد اولیه معدنی» in every page and FAQ text. Production got the sms.ir templates for the IME update, welcome and
  thanks; v0.32.0 published.
- 2026-11-04 Paid SMS metals (client, owner OK): 100,000 Toman per metal per month of the Gold plan, chosen on the
  checkout page with a live total; tied to the subscription (00035), never changed or refunded; more can be added
  during the plan at the full price of its length (`sms_addon` orders, `/v1/checkout/sms-metals`). Per-member daily SMS
  limit 50,000 Toman, both limits editable in the admin's Settings. «مقالات»: a free article type (00034, `/articles`,
  footer, sitemap). Article videos uploaded to ArvanCloud Object Storage (ADR-0030, 00036; on once the bucket exists).
  sms.ir templates for the IME update, welcome and thanks on staging.
- 2026-11-04 Gold SMS by metal (client, owner OK): several SMS metals instead of one main metal (migration 00031,
  `app.sms_metals`); three SMS: IME updated (sign-up metals and SMS metals), market updated and ±10 % alerts (SMS
  metals only); no 3-a-day cap (the daily budget stays); the old main metal is not carried over. A «choose your SMS
  metals» bar for 7 days after buying Gold.
  Welcome SMS once per mobile number ever (00032, hashed numbers) and a thank-you SMS per plan bought or granted. Articles: an
  uploaded picture (00033, Postgres like post images) and an Aparat video link shown as the picture with a play
  button (CSP frame-src Aparat only). Home page plans with the 1/3/12-month tabs; «مواد اولیه معدنی» everywhere (00030);
  «اخبار و تحلیل‌های بنیادی» instead of «فاندامنتال»; the admin SMS log shows the last 1000.
- 2026-11-03 Admin (client, owner OK by phone): a real **dashboard** for any day (visitors with the change on the day before,
  sign-ups, Silver/Gold held, plans ending in 7 days, what waits for staff, domestic prices not entered that day, which
  metals visitors viewed); **«رفتار کاربران»**: each signed-in user's days, time on the site, sections and metals for any
  date range (Jalali picker), a profile per user (metals, top products, sections, a bar per day, the pages of a chosen
  day, a hint for the sales staff) and Excel (CSV) exports, audited; **users** list filters (plan, sign-up metal,
  activity, province), paging and export; menu badges for members' analyses/comments and the price queue; a fold-out
  menu on phones. Website: `VisitBeacon` sends a view id and the seconds in view (only metal/price-row query keys).
  Migration 00029 (page views 1 year, daily summary 2 years, totals kept). All staff roles can read it.
- 2026-11-02 Where the calculator is off (main site), the CMS texts that name it are edited on the way to the page
  (`lib/hide-calculator.ts`: FAQ answers, About, Terms §7 dropped and renumbered); staging shows them whole.
- 2026-11-02 Bulk void per price row (admin price history: all prices, or a date range; audited once;
  `POST /v1/admin/series/{slug}/void`), e.g. for the placeholder world prices.
- 2026-11-02 Home: the world prices block and the world chart tabs list all seven metals («قیمت جهانی به‌زودی» /
  «به‌زودی» until a metal's world price is entered in the admin).
- 2026-11-02 Members' analyses wait for review in the admin («تحلیل کاربران» → «در انتظار تأیید», publish/reject) and
  their author sees them marked pending; star ratings (1–5) and comments on members' analyses (Silver, Gold, staff) and
  on the experts' articles (by the article's own plan: analyses Gold); members' comments are reviewed too (admin tab
  «نظرها»), staff comments go live at once under «الان‌فلز». Migration 00027, `/v1/discussions/*`, `/v1/admin/comments`.
- 2026-11-02 Home and About (client): hero chart with all seven metals («به‌زودی» until a metal has a world price), each in
  its own colour, sliding in with a progress bar; world-chart tabs with separators and a bold active metal; plans by
  tier (visitors/free: three cards; Silver: what Gold adds with the upgrade button; Gold: nothing); the strategy map on
  /about (wording: Alan Felez informs and later introduces buyers and sellers, never a party to a trade); a glowing
  «تحلیل خودت را بگذار» button that free visitors see too (it points to the plans).
- 2026-11-02 Calculator hidden on the main site, kept on staging (`FEATURE_CALCULATOR`, web.extraEnv in staging/local):
  no menu/footer link, no page (404), no plan row, no «چرا الان‌فلز؟» card, no FAQ category. «چرا الان‌فلز؟» in plan
  order (2 free, 2 Silver, then Gold). Compare chart's third colour pink instead of violet.
- 2026-11-02 All seven metals everywhere, in the client's order (آلومینیوم، مس، روی، سرب، برنج، چدن، آهن; migration 00026):
  the prices page, chart picker (a metal without prices is listed, disabled), calculator (works with a typed price) and
  auctions filter list every metal, not only those with prices.
- 2026-11-01 Sign-up form (client, owner OK): the sign-in details (phone, password, repeat) in their own box, «مشخصات شما»
  under a gold divider; full name (no longer "or company") and a separate optional company name; «توزیع و پخش» no
  longer offered; at least one specialty metal required (tick boxes); password minimum 4 (was 10), set on running
  realms by the keycloak-profile job. The company name reaches the admin users list (token mapper `company` →
  `app.users.company`, migration 00025).
- 2026-11-01 Prices page (client): product groups as boxes inside a metal's category (`market.product_groups`, migration
  00024 with «آلومینیوم نرم»/«آلومینیوم خشک»; admin: add/rename/reorder/delete, a group menu per product); the three
  filters numbered one under the other (metal → category → market); the Toman/Rial and kg/ton switch removed; the ticker
  says which market (بورس کالا / جهانی) and unit each price is.
- 2026-11-01 Old sample products retired (migration 00023, owner OK): «آلومینیوم نرم», «مس کابلی قرمز», «شمش آلومینیوم» in
  intermediate; «مس کابلی», «ضایعات برنج», «ورق ۴ آهن» and the day-price rows of «برنج زرد», «میلگرد ۱۶», «ضایعات چدن»
  deleted with their history (those three now only carry the world price, named برنج, آهن, چدن).
- 2026-11-01 The client's product list (85 products, 7 metals, each with a «بازار» Toman/kg row) loaded from
  `config/seed/reference/45-product-list.yaml`; a row shows on the site (prices, metal page, charts, calculator)
  once it has its first price, so new products and metals from the admin appear by themselves.
- 2026-11-01 Product list per metal in the admin («فلزات و محصولات», client): pick a metal, add a product in one step
  (its «بازار» Toman/kg row is created with it, id made automatically), rename a metal or product, move a product to
  another category, delete one that has no prices yet (otherwise deactivate). New endpoints PUT/DELETE
  `/v1/admin/metals/{slug}`, `/v1/admin/products/{slug}`, DELETE `/v1/admin/series/{slug}`, all audited.
- 2026-11-01 Logo (client): no dark square, larger on phones (the language switch moved into the phone menu), and
  sharp at any size: `components/Logo.tsx` draws the mark as vector shapes traced from docs/design/brand/logo-alanfelez.png
  (the only file, 215 px) and the name as text in Vazirmatn. Replace with the designer's vector file when it comes (F3).
- 2026-11-01 Calculator (client): weight, price and shipping are grouped with commas as they're typed (3,000,000).
- 2026-10-31 **Production outage 07:56–10:19 UTC found:** not monitoring. cloud-init's network hotplug handler re-ran
  DHCP on eth0 for each pod's virtual device (23,979 times since 2026-10-18); one renewal failed and the server lost its
  IP. Turned off on staging; `bootstrap.sh base` now turns it off on new servers. Production: owner runs the same.
- 2026-10-31 Monitoring **turned off on production** too: the production server stopped answering (no ping, no SSH)
  after it ran for two days; staging had failed the same way. Back only after the cause is found in the server's
  logs and with lighter settings (deploy/observability stays in git; the Argo CD apps are removed).
- 2026-10-31 Idle sign-out is 3 hours on staging and production (client; was 1 hour).
- 2026-10-31 Auctions page (client): «… روز مانده» / «آخرین روز» on open auctions (Gold), a count per status,
  only metals with auctions, one-line filters on phones, a short lock banner for free users, and Gold details folded
  behind «جزئیات بیشتر» on phones. Counts come from the latest 100 auctions (enough for now).
- 2026-10-31 «گزارش» on members' analyses (client): Silver and Gold flag someone else's post once (migration 00022);
  the admin lists reported posts first with a count and a «گزارش‌شده» filter.
- 2026-10-30 Members' analyses («تحلیل کاربران», client + owner, ADR-0028): Silver and Gold post and read them (title,
  text, metal, view, one chart image re-encoded into Postgres), with the team's analyses newest first, blue «تحلیل توسط
  <name>» vs gold for the team; 3 a day, promises refused, staff hide in the admin (audited), disclaimers on the page.
- 2026-10-30 Article keywords (client): a «کلمات کلیدی» field in the admin (migration 00020, `keywords` in the API),
  shown as #tags under a locked title instead of the summary (metal, category and type when empty); locked news says
  «ویژه‌ی مشترکان نقره‌ای و طلایی». Demo articles now follow their seed file (upsert) and carry keywords.
- 2026-10-30 Fundamental news is Silver (client + owner): `news.read` → Silver in the tier matrix; Free sees news and
  analysis titles only (no summary or outlook on locked cards and pages, nor in search); plan table row «اخبار فاندامنتال»,
  «تحلیل تکنیکال» for Gold.
- 2026-10-30 «پیش‌بینی و تحلیل» (client): tabs «همه / تحلیل‌های تکنیکال / اخبار فاندامنتال», analyses before news,
  «تحلیل توسط تحلیل‌گران الان‌فلز» on analyses, filters only for metals/topics with articles (one scrolling line on
  phones), no empty cover, market indicators with their own market and unit and locked for free users, phone sidebar
  after the articles; article page: related articles, share buttons, larger back link. More demo news and analyses.
- 2026-10-30 Signed out after 1 hour without activity on staging and production (client + owner): Keycloak `ssoSessionIdleTimeout`
  3600 s (was 7 days), applied to the running realm by the profile job; the 2-device limit stays.
- 2026-10-30 Monitoring removed from **staging** (sign-in broke there: its 8 GB server ran short of memory); production
  keeps it. Staging is for checking changes, the server watched is production.
- 2026-10-29 Staging rollouts wait 10 min (was 3) for new pods: a brief DNS failure while pulling the image aborted
  one (2026-10-28; the owner retried it). If it happens again: `kubectl argo rollouts -n alanfelez retry rollout alanfelez-web`.
- 2026-10-29 Header (client): the name and plan badge open an account menu (account, plan & renewal, tickets, log out);
  a reminder under the header when a paid plan ends within 7 days with no renewal queued, × hides it until the next
  sign-in (session cookie the login and logout actions delete). Search: suggestions while typing (`/api/search`), the
  search button kept, and when nothing matches exactly the closest names are shown as «شاید منظورتان…» (typos).
- 2026-10-29 **Monitoring** (ADR-0015) on staging and production: Grafana at `<admin host>/grafana` with Keycloak sign-in,
  dashboard «Alan Felez» (site, traffic/errors, deploys, server, database/backups, logs/events), Prometheus (30 d), Loki +
  Alloy (pod logs and Kubernetes events, 30 d), blackbox checks, alert rules → Bale (OPERATIONS §1).
- 2026-10-28 Header (client): stays at the top while scrolling and slims down; the plan badge (رایگان/نقره‌ای/طلایی)
  next to the user's name, «ارتقا» for free users; a magnifier opening `/search` (products, metals, analyses, FAQ
  questions, pages; read anonymously, noindex). Articles: the newest 50 only, since `/v1/articles` has no text search.
- 2026-10-28 The archived IME offerings are dropped (00019), after production's first backup (15:12 UTC) held them.
- 2026-10-28 Header shows the page you're on (client): bold, white, gold underline in the desktop menu (the phone menu
  and bottom bar already did). Chart page on phones (client): metal and category side by side, high/low/average under
  the chart so it starts higher, range buttons 40 px tall, the four compare cards behind «نمایش نمودارهای مقایسه»
  (remembered for the tab). Desktop unchanged.
- 2026-10-28 Free plan charts world prices only (client chose option B, owner OK'd): IME and market history need Silver
  (`chart.full`, ListSeriesPoints), so free users can't rebuild day-by-day domestic prices. The chart page opens on a
  world price for them, marks the rest «ویژه‌ی نقره‌ای» and says the history (not the price) is locked.
- 2026-10-28 An ended sign-in (Keycloak session over, e.g. another device took its place under the 2-device limit)
  kept the user's name in the header while every page showed guest data (a Gold user saw locked history). The header
  now offers «ورود دوباره» with a notice. Checked the API tier matrix for free/silver/gold: all correct.
- 2026-10-28 Chart compare: comparing world and IME prices is free; the other products are offered too, marked
  «ویژه‌ی نقره‌ای», and show as 🔒 (no line, link to /plans), with a line under the chart saying so (client).
- 2026-10-28 Chart page «مقایسه‌ی کالاها» (client): the side panel's four products on one chart as % change over the
  range (?view=compare), colored chips with each one's change, remove (×) and «+ افزودن کالا», a crosshair with every
  product's change. The four small charts on the side stay and drive the same selection.
- 2026-10-28 Chart page: the «تحلیل پیشرفته بازار» box promised technical analysis and AI that don't exist; it is
  replaced by «تحلیل‌های {metal}» (the 3 newest analyses of that metal, hidden when none). The product picker lists the
  products a plan doesn't include («ویژه‌ی نقره‌ای»), and picking one shows it locked instead of another product.
- 2026-10-28 Prices page, second pass (client approved all five): phone layout (filters are one sideways-scrolling
  line each, the units switch moves under the list; first price at 431 px instead of 596 on a 375 px phone); "last
  updated" says «دیروز ۱۲:۱۷» or the date when a price isn't today's; rows and phone cards open the chart (chart icon);
  product search (ی/ي and ک/ك match) and a sort by daily change (dropdown, and the column header on desktop).
- 2026-10-28 Database backups on **production**. Restore drill on staging passed: last night's backup restored into a
  temporary cluster, row counts identical (users, orders, subscriptions, 377,492 price points, audit log, Keycloak users).
- 2026-10-28 The price source shown everywhere is the market (one of the three), never the feed name such as the demo
  «داده‌ی نمایشی»; «منابع داده» on /prices lists all three, «قیمت جهانی» included.
- 2026-10-28 Three price sources (client; owner OK'd by phone): «بورس کالای ایران», «بازار», «قیمت جهانی».
  Migration 00018 moves LME series into «قیمت جهانی» and Iran Iron Market series into «بازار» (history stays with the
  series; slugs unchanged) and removes the two empty markets; the reference seed matches.
- 2026-10-28 Prices page review (client approved all): the unit column says the full unit («تومان/کیلوگرم», «دلار/تن»)
  instead of a fixed «تومان/kg» header; a market filter; the products a plan doesn't include are listed as 🔒 rows (name,
  market, unit; `PriceList.lockedSeries`, never a price; at most 10, the line below counts all); a Toman/Rial and
  per-kg/per-ton switch for Iran prices (?cur=rial, ?per=ton; SCOPE §14).
- 2026-10-27 Auction cards: «ارتقا برای مشاهده‌ی جزئیات» for non-Gold (home and /auctions); the home preview is compact
  and Gold readers get «مشاهده‌ی جزئیات», a link to that card on /auctions.
- 2026-10-27 Four demo auctions in the `demo` seed (config/seed/demo/30-auctions.yaml, «(نمونه)» in the title) so the
  home and /auctions show them on staging and test-mode production; the client deletes them in the admin.
- 2026-10-27 Home: links «قیمت … امروز» to each metal's page under the live prices, and «تازه‌ترین تحلیل‌ها» (3 newest
  analyses/forecasts, same card as /analysis) after the auctions.
- 2026-10-27 The client: `alanfelez.ir` had no email or website before the DNS move (alanfelez.com is ours too).
- 2026-10-27 Production sends the reminder and Gold price SMS through sms.ir (the client checked all four on staging).
- 2026-10-27 A price page per metal for search engines: /prices/copper «قیمت مس امروز» (title, description, canonical,
  breadcrumbs JSON-LD, in the sitemap); same look as /prices, whose metal tabs now link there (old ?metal= links redirect).
- 2026-10-27 Price SMS: a product whose ±10 % alert went out isn't counted again in «قیمت‌ها به‌روزرسانی شد»; no
  other change = no second SMS (client chose option B). Released v0.14.0 (flags screen, Gold price SMS, SMS log, icons).
- 2026-10-27 **Delete a user** from the admin users list (admin only, confirm, audited): Keycloak account and sessions
  deleted through the API's service account `alanfelez-api-admin` (manage-users + view-users only, created by the
  keycloak-profile job from the sealed `alanfelez-keycloak-api-admin`); personal details and the user's own data removed,
  orders/payments/tickets kept without a name (00017). Staff and self refused.
- 2026-10-27 Database backups on **staging**: ArvanCloud Object Storage bucket `alanfelez-backups` (owner), keys sealed
  with `seal-backup-keys.sh` for both clusters, WAL archiving + nightly backup on.
- 2026-10-27 Sign-up answers (activity, metals, province) in the admin users list: web-client token mappers (added to running
  realms by the keycloak-profile job), `app.users` columns (00016), `AdminUser` fields. Device limit: 2 signed-in devices
  per account, the oldest is signed out (all accounts, owner OK). The unused IME offerings left the app (00015 moves the
  table and its rows to the `archive` schema). Backups: `deploy/server/seal-backup-keys.sh` for the bucket keys.
- 2026-10-27 Admin «پیامک‌های ارسال‌شده» (SMS log: sent/failed and sms.ir's reason); the SMS settings show the number
  SMS go to, or warn that the account has none. Footer icons: Instagram, Telegram, WhatsApp (new setting), Bale, Eitaa,
  LinkedIn and email; each shows once its link is set in the admin.
- 2026-10-27 Admin «قابلیت‌ها» (feature flags): payments, English site, licences page; admin only, audited. Payments
  can't be switched on while the test gateway is in use.
- 2026-10-27 Gold price SMS (owner OK'd): the user picks a main metal (payment result page, account); «قیمت‌ها
  به‌روزرسانی شد» per batch of domestic/IME changes (15 min quiet, ≤ 3/day, none 22–08) and an alert on ±10 % against
  the previous day (once per product and day). The manual alerts UI is gone (their rows and API stay unused).
- 2026-10-27 SMS from the API/worker through sms.ir (verify templates; same key as the OTP): renewal reminders 7, 3, 1 days
  before and on the day a plan ends (owner OK'd), price alerts as one template. Off until the template ids are set.
- 2026-10-27 Admin «آمار بازدید»: daily unique visitors, signed-in users and page views (30 days), and the signed-in
  visitors of a day by name, mobile and plan. Cookieless: anonymous visitors are a one-way daily id (no IP stored),
  robots ignored, 90-day retention in the nightly cleanup (migration 00012).
- 2026-10-27 admin.alanfelez.ir no longer asks for the shared password; staff sign-in protects it. At launch: TOTP for
  every staff account (or an IP allowlist for the admin).
- 2026-10-27 Content review (client): terms gain subscription/renewal/refund rules and lose the marketplace leftovers,
  brand «الان‌فلز»; privacy covers the sign-up form, password login and the visitor count; about and FAQ follow the plan
  table and the metal auctions; new FAQ «بازگشت وجه». Migration 00011 (old text kept as page revisions).
- 2026-10-27 Footer in four columns: about + social icons, quick links, company links, contact (phone, e-mail, address,
  hours from the admin's Settings, each only when set; the contact form always), the eNamad seal; bottom bar with the
  Jalali year (automatic), terms, privacy and «صرفاً جهت اطلاع». Released v0.12.0 before it (metal auctions, closing CTA).
- 2026-10-26 Home: closing call to action «بازار را قبل از معامله بشناسید» after the latest auctions (sign-up / plans).
- 2026-10-26 Metal auctions («مزایدات», SCOPE §7) replace the IME offerings page: admin CRUD with status and a PDF notice
  (in Postgres, ADR-0027), site page with filters, Gold-only deadline/place/organiser/details/PDF, home «تازه‌ترین مزایدات».
- 2026-10-26 Home: «چرا الان‌فلز؟» after the plans: the client's subtitle, 7 benefits (each links to its page and shows
  its plan) and «شروع رایگان» for signed-out visitors. Released v0.10.0 before it (plan table, «ورود» = password page).
- 2026-10-26 Sign-up form: the verified mobile number is shown as the username («نام کاربری (شماره موبایل)»).
- 2026-10-26 Released v0.9.0: home plan cards, full sign-up form after the SMS code, clearer charts.
- 2026-10-26 «ورود» opens the username + password page (username = mobile number, Persian digits accepted); «امتحان
  روش‌های دیگر» there is the SMS code, «ثبت‌نام» still starts with the SMS code. Forgot password: number → code → the
  username shown read-only + new password and repeat. Owner and client OK'd; no realm change.
- 2026-10-26 The client's plan table (owner OK'd by phone): Free = global and IME prices and charts; the domestic day
  prices (free market, Iran iron market) are Silver and Gold (migration 00009; new series are free only in global
  markets and on the IME). Discounts −5 % / −15 % (versioned prices). Plan cards list the table's rows. Closes F2, F6.
- 2026-10-26 Home: the plan cards after the global chart (same component as /plans); cards list every feature, the missing ones greyed out.
- 2026-10-26 Full sign-up form after the SMS code (client, 2026-10-25), on staging; the user profile is applied by a
  PreSync job before each deploy.
- 2026-10-26 Charts drawn at real size (readable on phones, taller there), round gridline values, the latest price marked, page scroll works over charts on touch, tooltip kept inside.
- 2026-10-26 Home: «نمودار قیمت جهانی فلزات» section under the global prices, a full 1-month chart per metal in turn (8 s, tabs, pauses on hover).
- 2026-10-26 Released v0.8.0: global prices free (7 metals), home global block and rotating chart card, chart page picker and compare panel, forgot password by SMS (owner tested on staging).
- 2026-10-25 Global prices for all 7 metals: «بازار جهانی» market with rebar, yellow brass and cast-iron scrap in USD/ton
  (free, like LME; any new series in a global market is free). Home shows all 7. Chart page picker: metal → category
  (قیمت جهانی، محصولات میانی، ضایعات، مواد اولیه) → product; global charts in $/ton, the others Toman/kg by default.
- 2026-10-25 Home hero card: the global prices' 1-month charts in turn (every 6 s, pauses on hover, none with reduced
  motion). Chart page: product list grouped «فلز · دسته», and a side panel comparing up to 4 charts (c1–c4 in the URL).
- 2026-10-25 Home page «قیمت لحظه‌ای فلزات» block shows the global (LME) prices only (client); the hero card stays on domestic copper.
- 2026-10-25 Global (LME) prices are free for everyone (client's written OK in the chat, owner asked for it): migration
  00007, and new LME series added in the admin are free too. Global series exist for copper, aluminum, zinc and lead;
  iron, cast iron and brass have none yet (the client knows a source: add them in the admin, market LME).
- 2026-10-25 «فراموشی رمز عبور» by SMS code (owner OK): password page link → phone → code (same 5/hour limit) → new password. Existing accounts only. On staging first; the owner tests it with his number before publishing.
- 2026-10-25 Production: the demo price generator is off (owner OK), so prices entered in the admin stay; the owner made the client's production staff account.
- 2026-10-25 Site icons (favicon from the logo's mark, app icons from the whole logo) and a 1200×630 share picture per
  language for Telegram/WhatsApp previews, on every page. Failed sign-ins land on a Persian/English page
  (`/auth-error`) instead of Auth.js's English "Server error".
- 2026-10-24 Sign-in codes stay valid 5 minutes (was 2), since SMS can take a minute; a new code after 120 s as before.
- 2026-10-24 Fixed the sign-in code limit (5 per phone per hour) never resetting: updating the counter dropped its
  one-hour expiry. On production after the next publish.
- 2026-10-24 Sign-in codes: the connection to sms.ir is opened while the user types the number, and the code page no
  longer waits for a slow send (at most 2.5 s). Codes still took 30–60 s to reach phones: the client asked sms.ir support.
- 2026-10-24 Production (alanfelez.ir) sends sign-in codes by real SMS through sms.ir, like staging.
- 2026-10-24 Staging sends sign-in codes by real SMS (sms.ir verify, template 972517); key sealed in `alanfelez-sms`.
  `OTP_SMS_PROVIDER` now overrides the realm's stored provider (the realm import had frozen "console").
- 2026-10-24 Keycloak 26.8.1: its image ships the fixed `ca-certificates` (CVE-2026-114406, CRITICAL), which had
  blocked every Release (and so staging) since 2026-10-23.
- 2026-10-24 eNamad seal in the footer and on the licenses page (id 8262525, set by migration 00006, editable in
  admin → Site settings). It loads on its own and stays hidden unless eNamad's image actually loads. eNamad only
  verifies it on alanfelez.ir, so the check happens after publishing to production.
- 2026-10-23 Next.js 16.3.6 → 16.4.1 (two critical RCE advisories, GHSA-2464-fhr4-w9xw and GHSA-673q-mjm6-r5xr, blocked the release scan).
- 2026-10-23 Back-dated price entry: a Jalali date + Tehran time picker in the admin (single and table entry, with
  "price on that date" from `GET /v1/admin/prices/at`). A back-dated quote goes into history and the charts, is gated
  against the price around that time, and never moves the latest price or sends SMS. Staging demo prices turned off.
- 2026-10-23 Price management in the admin: search/metal filter, phone cards, table entry (check, then save),
  per-row history (who, when, from → to) with **void** for a wrong price (kept as rejected; the previous price
  becomes the latest again), and a «فلزات و محصولات» page to add metals/products/price rows and deactivate them.
  Persian guide: `docs/guides/PRICE_ADMIN.fa.md`.
- 2026-10-23 Released v0.3.0 to production: metal icons with chemical symbols on the home cards and the price table.
- 2026-10-21 Go 1.27.3 (GO-2026-6809, crypto/x509; govulncheck failed every change until then).
- 2026-10-20 Released v0.1.0 to production: larger header logo, header fits on phones.
- 2026-10-20 Ship and publish from the chat without GitHub (ADR-0026): `ship/*` branches merge when CI is green and deploy
  staging; `publish/production` promotes staging's images as `vX.Y.Z`; `rollback/*` branches roll back.
- 2026-10-19 GitHub Actions may open pull requests (releases can propose production); staging has no shared password.
- 2026-10-19 Developer guide rewritten for the browser-only flow (claude.ai/code → PR → staging → release), as a web page
  and a Google Doc; `ONBOARDING.md`, the `release-to-production` recipe, and "people merge, Claude doesn't" in CLAUDE.md.
- 2026-10-19 Staging live on `37.32.39.49` (staging.alanfelez.ir, password on site and admin), resized to 4 CPU / 8 GB:
  at 2 CPU / 4 GB k3s kept crashing under load (CPU steal + memory). Every merge to main now deploys there.
- 2026-10-19 Two environments: production on `188.121.120.201` (alanfelez.ir, test mode until launch), staging
  on `37.32.39.49`; live switch without downtime.
- 2026-10-19 `deploy/server/bootstrap.sh` + `REBUILD.md`: everything rebuildable from GitHub in about an hour.
- 2026-10-19 Developer guide (Persian RTL + English) published as a page.
- 2026-10-18 Moved to the new ArvanCloud account and server; alanfelez.com and www redirect to alanfelez.ir;
  website public, admin password-protected.
- 2026-10-18 Security updates: kin-openapi v0.151.0; earlier Go 1.27.2 and Keycloak 26.8.0.
- 2026-10-13 First staging online; registry mirror, vendored charts and in-Iran git copy (servers work without the
  international internet).
- 2026-10-12 Sign-up name step («تکمیل ثبت‌نام»); fixed "Server error" when signing in from another host name.

- [ ] **Owner asks 2026-12-19, waiting for plan OK:** (a) PDF/Excel export per product group with logo, phone and logo background; (b) one big-move SMS per metal listing the products (needs a new sms.ir template). Averages removed from the site and "updated" SMS count only real changes: done on `feat/remove-average`.

- [x] 2026-12-22: the temporary zinc/iron big-move SMS mute (`mutedMoves`) is removed (it had no effect after 21 Dec 20:00).

- [x] 2026-12-19: Next.js 16.4.1 → 16.5.3 and `qs` pinned to >=6.16.1 (pnpm audit: no known vulnerabilities). Owner approved; on staging, publish waits for his OK.

- [x] 2026-12-19: HSTS header on the API (`api.alanfelez.ir`). Still open from the security list: Keycloak master console is public (ingress; auth/deploy, ask owner first).
- [x] 2026-12-19: plain `/prices` is now a per-metal summary (owner OK); movers no longer carry every row into the browser (972 KB → 329 KB, 2.8 s → ~0.4 s locally). Filtered pages list rows as before.
- [ ] 2026-12-20: PDF + Excel download per product group (Silver+Gold, feature `prices.export`) built on branch feat/price-export, not yet on staging. Route `/api/prices-export` (apps/web), PDF via @react-pdf/renderer with Vazirmatn, Excel via exceljs, faded logo watermark. To check on staging: signed-in Silver/Gold gets the files, Free gets 403, buttons in each group box of `/prices/<metal>`, Persian and English, phone numbers from admin settings.

- [x] 2026-12-20: picture (site's world aluminium chart) added to the aluminium sheet guide by migration 00315 (seed is insert-only). Footer «قیمت‌های پرجستجو» published v0.102.0. Still open: Keycloak master console, PDF/Excel export, sms.ir list templates (owner), remove the zinc/iron mute on 2026-12-22.
- [x] 2026-12-20: 7 auction notices of 28 Azar (migration 00316, ids b081-b087). To confirm with owner: notice 1 end date typed «13/9/1405» (read as 13/10), its shifted deposit/phone lines; notice 5 (iron + 500 kg non-ferrous) counted as iron.
- [x] 2026-12-20: the Release of the 28 Azar auctions failed at the registry login (transient); re-run by this docs-only change.
- [ ] 2026-12-20: Release failed twice at «Log in to the registry» (ArvanCloud registry answers 401 as normal from here); staging stays on sha-3665e9b9006b, so the 28 Azar auctions (00316) are merged but not deployed yet. Check REGISTRY_USERNAME/PASSWORD secrets if it keeps failing.
- [x] 2026-12-20: IME trades of 28 and 29 Azar (migration 00317): 72 prices for 70 symbols, 2 new products (aluminium ingot 1000P-99 IRALCO, coil rebar 7-RST34_2 Sahand Azar Asia).
- [x] 2026-12-21 daily SEO: product-type price pages (`/prices/<metal>/<type>`) now link to their related guide articles (apps/web/src/lib/related-guides.ts, 8 pages, fa+en). Also: PDF/Excel export uses the transparent logo mark (no navy background). Not shipped: the Release workflow fails at the registry login (see 2026-12-20).
- [x] 2026-12-21 FIX: since v0.103.0 every static file of the web app (favicon, logo, og images, article and analysis covers) answered 404: the price export reads public/export-assets, so the standalone output holds that folder and `cp -r public /out/.../public` nested the real public folder one level down. Dockerfile now copies the CONTENTS (`public/.`). Check after deploy: /logo.png, /favicon.ico, an article cover.
- [x] 2026-12-21: IME price rule (owner): when a symbol traded at base price and above it the same day, only the trades above base count. Migration 00318 corrects 3 aluminium ingot prices of 29 Azar; apply the rule to every new IME day.
- [x] 2026-12-21: covers for the 3 articles that had none (aluminium sheet guide, steel sheet guide, iron beam/angle/channel guide) by migration 00319 + pictures in apps/web/public/articles/<slug>/cover.png. Ship AFTER 00318 (goose skips a lower number).
- [x] 2026-12-21: 10 auction notices of 29 Azar (migration 00320, ids b088-b097). To confirm with owner: notice 4 (dry cable, metal not named) added as copper; notice 6 (stainless 304L plate) as scrap iron; start dates «29/8» read as 29/9; notice 6 deposit/VAT lines swapped in the file.
- [x] 2026-12-21: IME prices of 30 Azar 1405 (migration 00321, 16 symbols; every trade at base price). Owner tests the «prices updated» SMS with it (account: his own).
- [ ] 2026-12-21: the owner's «save again at the current price» upload (30 Azar, 12:59) hid the IME loads 00317/00318/00321 behind old prices again (as before 00305) and so no «prices updated» SMS: migration 00322 re-saves the last trade prices as prices of now. It will happen again whenever that upload runs after an IME load: make the upload skip a series whose latest trade-day price is newer than the sheet's value, or tell the owner to upload it BEFORE the IME load.
- [x] 2026-12-22: launch gift extended by one day (owner): `LaunchGoldEnds` = end of 1 Dey (22 Dec 20:30 UTC), migration 00323 moves existing launch-gift subscriptions, texts say «پایان ۱ دی». After that the flag `launch.gold` should go off and the banner/gift code be removed once the gateway is real.
- [ ] 2026-12-22 daily SEO check (read-only): all public pages answer 200, `/prices` first byte 1.2 s. Found: an article whose author field is the team name («تحریریه الان‌فلز») is sent to Google as a `Person` (apps/web/src/components/content/ArticleView.tsx:61); a team should be `Organization`. Also article titles run long (copper cathode chart article: 84 chars, Google shows ~60). Idea, not built: treat a «تحریریه…» author as the site Organization, and a shorter SEO title for long article titles. Owner to decide.
- [x] 2026-12-21 daily SEO 2: the other 8 iron product-type pages (beam, sheet, angle, channel, billet, slab, sponge iron, ore) also link to general guides (chart reading, dollar effect, how the IME works).
- [x] 2026-12-22: launch gift extended again, to the end of 11 Dey (owner): `LaunchGoldEnds` = 2027-01-01 20:30 UTC, migration 00324 moves existing gifts (members do nothing), texts say «پایان ۱۱ دی». Then flag `launch.gold` off.
- [x] 2026-12-22: 18 auction notices of 30 Azar (migration 00325, ids b098-b115). To confirm with owner: mixed lots filed under the metal of all lines (11-13), power-plant «ضایعات فلزی» (15) and iron+copper scrap (18) as scrap iron, no deposit written for notice 7 (the file showed the phone number there).
- [x] 2026-12-22: one list template for the jump SMS (owner, sms.ir id 540917 `price_alert_list`: METAL, COUNT, LINE1..LINE3, three biggest moves, dash for a missing line); 4-piece template 644369 deleted by the owner, so names needing more than 2 pieces go out as 2 pieces (`packTwo`). **Owner next, after the publish:** check one list SMS arrives on a real jump; `price_alert` (146260) and `price_alert_2` (351984) are STILL USED: do not delete them.
- [x] 2026-12-24 (tested by the owner, off again): price SMS on STAGING switched on for the owner's test of template 540917: set `smsProvider: none` again in deploy/environments/staging/values.yaml after the test.
- [ ] 2026-12-24 daily SEO check (read-only): all 100 sitemap addresses answer 200; canonical, hreflang, og and JSON-LD fine. New: none of the 12 analysis pages has a link to a price page in its body, because the «قیمت امروز …» link is shown only when the article is not locked (`a.metal && !a.locked`, apps/web/src/components/content/ArticleView.tsx:113) and visitors see all analyses locked. Idea, not built: show that link on locked analyses that have a metal too (it reveals nothing locked). Also: iron price pages start slower (first byte ~1.1 s, other metals ~0.4 s). Owner to decide.
- [ ] 2026-12-24 daily SEO check, second run (read-only): 8 pages under `/en` show Persian content to Google as English (self-canonical, hreflang `en`; seen on production). Articles `copper-scrap-types` and `soft-vs-hard-aluminum-scrap` (title and body); analyses `aluminum-technical-analysis`, `copper-ichimoku-technical-analysis`, `zinc-technical-analysis`, `central-banks-fed-policy-metals`, `treasury-yields-real-rates-gold`, `us-inflation-jobs-fed-metals` (title at least). The other 33 articles and analyses have an English title. Idea, not built: translate the two articles first. Owner to decide.
- [x] 2026-12-24 SEO (owner asked for the day's work): locked analyses with a metal link to its price page; the team byline is sent to Google as the Organization, not a Person; headlines over 48 characters drop the « | الان‌فلز» suffix in the page title.
- [x] 2026-12-27: 11 auction notices of 5 Dey (migration 00334, ids b122-b132). To confirm with owner: mixed lot 2 filed as scrap iron (25,900 kg); notices 9 and 11 give no unit, stored as kg.
- [ ] Jump SMS shows `#` around values (owner, 2026-12-27): the sms.ir template text has `##X##` where sms.ir wants `#X#`. Owner fixes the template in the sms.ir panel; no code change.
- [ ] Exchange symbols that had not traded for months show their first new trade as a one-day jump (old price was re-saved daily). Owner asked 2026-12-27: not to be changed for now.
- [x] 2026-12-24: 6 auction notices of 1 Dey (migration 00326, ids b116-b121). To confirm with owner: mixed lots 3 and 6 filed as scrap iron (8,000 kg and 23,000 kg).
- [ ] 2026-12-24 (owner): «دکمه‌ی ارزش افزوده» (a value-added-tax button). Waiting for the owner to say what he wants; do not build before that.
- [ ] 2026-12-24 (owner, do not forget): no real list jump SMS seen on PRODUCTION yet; check the first one with the owner.
- [x] 2026-12-24: shorter product names in the jump SMS (`alerts/compact.go`, golden list in testdata; whole-percent changes), names approved by the owner.
- [ ] 2026-12-24: SEO brief and audit round 2 done (notes kept on the owner's computer, not in the repository). Next: the audit's small fixes.
- [x] 2026-12-24 SEO small fixes: about page links to /prices/<metal> (no 308), space in the home H1, long titles without the brand suffix on every page. Still open (breadcrumbs and article links done 2026-12-25): price page speed (TTFB up to 3.8 s).
- [x] 2026-12-26 a locked analysis card's title links to its public teaser page (the gold button still goes to `/plans`); «بیشترین رشد/کاهش» skips a change measured against a price more than 7 days older (`PriceRow.previousAt`). Both approved by the owner; released v0.116.0.
- [ ] 2026-12-28 daily SEO check (read-only): all 119 sitemap addresses answer 200; titles, descriptions, canonical, hreflang, og and JSON-LD fine. New: (1) no other article links to `/articles/brass-scrap-types` (only the brass price pages do); idea, not built: link to it from `copper-brass-bronze-difference`. (2) On a phone (375x812) the first price on `/prices/copper` starts at about 940 px, below the first screen (gift banner, three filter rows, product types and the VAT box come first). Price pages are still slow (`/prices` first byte 1.5–2.0 s). Owner to decide.
- [ ] 2026-12-29 daily SEO check (read-only): all 119 sitemap addresses answer 200; canonical, hreflang, og and JSON-LD fine, no duplicate titles. New: none of the 9 articles about scrap (e.g. `copper-scrap-types`, `iron-scrap-types`, `brass-scrap-types`) links to its metal's scrap price page (`/prices/<metal>/scrap`); they link to `/prices/<metal>` or `/prices` only, while the copper, iron and brass scrap pages do link to the articles. Idea, not built: one link from each article to its scrap price page. Still slow: `/prices` first byte 1.8–2.1 s, `/prices?category=raw` 3.5 s. Owner to decide.
- [x] 2026-12-29 auction notices of 7 Dey (10) from the owner's Word file (00338).
