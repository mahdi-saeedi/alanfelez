-- +goose Up
-- IME trades of the week 1405/09/14 to 1405/09/18 (2026-12-05 to 2026-12-09) from the owner's six exchange files (aluminium, zinc, copper,
-- iron, sponge iron, iron ore). Same rule as the earlier IME history: the price of a symbol and day is the weighted average of its
-- priced contracts (sum of the trade values / sum of the volumes, Rial per kg); rows with no trade are not used. 234 prices for
-- 206 symbols. Symbols the site has get the new days (a price of the same day is replaced); 20 symbols are new products
-- «name (producer)» in their IME box: 2 beams/angles and 1 copper cathode, plus the iron ore (pellets, concentrate, lump and sized ore),
-- which the site had no IME rows for, in a new box «سنگ آهن بورس کالا» under the iron IME rows. A product that traded again is
-- shown again. Latest prices are rebuilt and kept out of the price SMS, like the earlier IME loads.
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, 'سنگ آهن بورس کالا', 'IME iron ore', 23
FROM market.metals m JOIN market.product_categories c ON c.slug = 'intermediate'
WHERE m.slug = 'iron'
ON CONFLICT (metal_id, category_id, name_fa) DO NOTHING;

WITH n (slug, metal, name_fa, group_fa, sort) AS (VALUES
  ('copper-ime-meco-oaccaal', 'copper', 'مس کاتد 2 (گسترش و نوسازی معادن خاور میانه)', 'مس کاتد بورس کالا', 920),
  ('iron-ime-wsc-mbnen03e-00', 'iron', 'تیرآهن متوسط 16 (مجتمع جهان فولاد غرب)', 'تیرآهن بورس کالا', 921),
  ('iron-ime-ssse-ea014000-00', 'iron', 'نبشی 9 (مجتمع ذوب و نورد صبا فولاد سمنان)', 'نبشی بورس کالا', 922),
  ('iron-ime-smo-pell-00', 'iron', 'گندله سنگ آهن (صنعتی و معدنی اپال پارسیان سنگان)', 'سنگ آهن بورس کالا', 923),
  ('iron-ime-dkpc-oaioc-00', 'iron', 'کنسانتره سنگ آهن (دلکن کاوان پاسارگاد)', 'سنگ آهن بورس کالا', 924),
  ('iron-ime-snd-oaioc-00', 'iron', 'کنسانتره سنگ آهن (توسعه معدنی و صنعتی صبانور)', 'سنگ آهن بورس کالا', 925),
  ('iron-ime-nimi-pell-00', 'iron', 'گندله سنگ آهن (صنعتی و معدنی توسعه فراگیر سناباد (صنعتی و معدنی توسعه ملی))', 'سنگ آهن بورس کالا', 926),
  ('iron-ime-golg-pell-00', 'iron', 'گندله سنگ آهن (معدنی و صنعتی گل گهر)', 'سنگ آهن بورس کالا', 927),
  ('iron-ime-chmi-oaioc-00', 'iron', 'کنسانتره سنگ آهن (شرکت معدنی وصنعتی چادرملو)', 'سنگ آهن بورس کالا', 928),
  ('iron-ime-ghz-pell-00', 'iron', 'گندله سنگ آهن (معدنی و صنعتی گهر زمین (سنگ آهن گهر زمین))', 'سنگ آهن بورس کالا', 929),
  ('iron-ime-ssmi-pell-00', 'iron', 'گندله سنگ آهن (صنایع معدنی فولاد سنگان خراسان)', 'سنگ آهن بورس کالا', 930),
  ('iron-ime-kave-oaioc-00', 'iron', 'کنسانتره سنگ آهن (فولاد شرق کاوه)', 'سنگ آهن بورس کالا', 931),
  ('iron-ime-ghir-pell-00', 'iron', 'گندله سنگ آهن (آهن و فولاد غدیر ایرانیان)', 'سنگ آهن بورس کالا', 932),
  ('iron-ime-eitc-oaioc-00', 'iron', 'کنسانتره سنگ آهن (بین‌المللی اسم ایران)', 'سنگ آهن بورس کالا', 933),
  ('iron-ime-chmi-pell-00', 'iron', 'گندله سنگ آهن (شرکت معدنی وصنعتی چادرملو)', 'سنگ آهن بورس کالا', 934),
  ('iron-ime-bisc-pell-00', 'iron', 'گندله سنگ آهن (فولاد بوتیای ایرانیان)', 'سنگ آهن بورس کالا', 935),
  ('iron-ime-snd-pell-00', 'iron', 'گندله سنگ آهن (توسعه معدنی و صنعتی صبانور)', 'سنگ آهن بورس کالا', 936),
  ('iron-ime-mso-oaiomfv-00', 'iron', 'سنگ آهن دانه بندی (توسعه فرآوری صنایع و معادن ماهان سیرجان)', 'سنگ آهن بورس کالا', 937),
  ('iron-ime-fzi-pell-00', 'iron', 'گندله سنگ آهن (شرکت فولاد زرند ایرانیان)', 'سنگ آهن بورس کالا', 938),
  ('iron-ime-mso-oaiol-00', 'iron', 'سنگ آهن کلوخه (توسعه فرآوری صنایع و معادن ماهان سیرجان)', 'سنگ آهن بورس کالا', 939)),
p AS (
  INSERT INTO market.products (slug, metal_id, category_id, name_fa, sort, group_id, active)
  SELECT n.slug, m.id, c.id, n.name_fa, n.sort, g.id, true
  FROM n
  JOIN market.metals m ON m.slug = n.metal
  JOIN market.product_categories c ON c.slug = 'intermediate'
  LEFT JOIN market.product_groups g ON g.metal_id = m.id AND g.category_id = c.id AND g.name_fa = n.group_fa
  ON CONFLICT (slug) DO NOTHING
  RETURNING id, slug
)
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, sort, active)
SELECT n.slug || '-ime', p.id, mk.id, 'IRR', 'kg', true, n.sort, true
FROM n
JOIN p ON p.slug = n.slug
JOIN market.markets mk ON mk.slug = 'ime'
ON CONFLICT DO NOTHING;

-- +goose StatementBegin
DO $wk$
BEGIN
CREATE TEMP TABLE wk_ime (series text, d text, price bigint) ON COMMIT DROP;
INSERT INTO wk_ime VALUES
  ('aluminum-ime-ialc-alox-ime', '2026-12-06', 1390572),
  ('aluminum-ime-ialc-alox-ime', '2026-12-07', 1389606),
  ('aluminum-ime-alm-ap10201-ime', '2026-12-06', 7797841),
  ('aluminum-ime-alm-ap10151-ime', '2026-12-06', 7817433),
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-06', 1203119),
  ('aluminum-ime-ialc-alhyd-ime', '2026-12-07', 1181165),
  ('aluminum-ime-alsu-ap06101-ime', '2026-12-06', 7837026),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-06', 7719471),
  ('aluminum-ime-iac-ap15351-ime', '2026-12-07', 7719471),
  ('aluminum-ime-alsu-ap0610a1-ime', '2026-12-06', 8061780),
  ('aluminum-ime-iac-ap13001-ime', '2026-12-06', 7641100),
  ('aluminum-ime-alm-ap06101-ime', '2026-12-06', 8395684),
  ('aluminum-ime-alm-apab991-ime', '2026-12-06', 7326282),
  ('aluminum-ime-ialc-ap10201-ime', '2026-12-06', 8054616),
  ('aluminum-ime-akz-ar9-5aa-ime', '2026-12-08', 8222461),
  ('aluminum-ime-iac-ab6063bc-ime', '2026-12-08', 8861974),
  ('aluminum-ime-spal-aps9u32-ime', '2026-12-08', 7100000),
  ('aluminum-ime-srsc-ar9-5aa-ime', '2026-12-08', 8622461),
  ('zinc-ime-zrb-zie1-ime', '2026-12-06', 7216771),
  ('zinc-ime-znk-zii1-ime', '2026-12-06', 7290411),
  ('zinc-ime-rpz-zii1-ime', '2026-12-06', 7273587),
  ('zinc-ime-sri-zie1-ime', '2026-12-06', 7216771),
  ('zinc-ime-zzki-zii1-ime', '2026-12-06', 7290411),
  ('zinc-ime-zrb-zif1-ime', '2026-12-06', 7143453),
  ('zinc-ime-szc-zii1-ime', '2026-12-06', 7290411),
  ('zinc-ime-izs-zie1-ime', '2026-12-06', 7216771),
  ('zinc-ime-snrz-zie1-000-ime', '2026-12-06', 7216771),
  ('zinc-ime-zrgh-zic1-ime', '2026-12-06', 6955999),
  ('zinc-ime-rtz-zii1-ime', '2026-12-06', 7215478),
  ('zinc-ime-srja-zie1-ime', '2026-12-06', 7388700),
  ('zinc-ime-ptz-zii1-ime', '2026-12-06', 7395800),
  ('zinc-ime-tsk-zii1-ime', '2026-12-06', 7355342),
  ('zinc-ime-ptz-zif1-ime', '2026-12-06', 7402466),
  ('zinc-ime-imco-zie1-ime', '2026-12-06', 7236174),
  ('zinc-ime-brco-zif1-ime', '2026-12-06', 6867032),
  ('zinc-ime-imco-zif1-ime', '2026-12-06', 7207424),
  ('zinc-ime-ize-zii1-ime', '2026-12-06', 7362933),
  ('zinc-ime-tsk-zie1-ime', '2026-12-06', 7421260),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-05', 31683514),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-07', 31586923),
  ('copper-ime-srbk-cr08ab-ime', '2026-12-09', 31586923),
  ('copper-ime-meco-oaccaal-ime', '2026-12-06', 25110056),
  ('copper-ime-nci-slg-ime', '2026-12-06', 42735),
  ('copper-ime-nci-oaccaal-ime', '2026-12-06', 31003582),
  ('copper-ime-nci-oaccaa-ime', '2026-12-06', 30666916),
  ('copper-ime-nci-cr08ab-ime', '2026-12-07', 31586923),
  ('copper-ime-nci-cr08ab-ime', '2026-12-08', 31586923),
  ('copper-ime-nci-cr08ab-ime', '2026-12-09', 31586923),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-07', 31586923),
  ('copper-ime-cwd-cr08ab-ime', '2026-12-09', 31586923),
  ('copper-ime-jsnw-cr08ab-ime', '2026-12-07', 31586923),
  ('copper-ime-cwd-cr018oo-ime', '2026-12-08', 31846922),
  ('copper-ime-cwd-cr018oo-ime', '2026-12-09', 31846922),
  ('copper-ime-znkm-cr018oo-ime', '2026-12-08', 32534531),
  ('copper-ime-asf-cr08ab-000-ime', '2026-12-09', 31586923),
  ('copper-ime-kzc-cr08ab-ime', '2026-12-09', 31586923),
  ('iron-ime-haal-ps10000-00-ime', '2026-12-05', 2162337),
  ('iron-ime-haal-ps10000-00-ime', '2026-12-08', 2162337),
  ('iron-ime-ssc-lrnena1a-00-ime', '2026-12-05', 1268008),
  ('iron-ime-ssc-lrnena1a-00-ime', '2026-12-06', 1268008),
  ('iron-ime-alis-sbne03e-00-ime', '2026-12-05', 1275203),
  ('iron-ime-aisc-bso824x-00-ime', '2026-12-05', 1002415),
  ('iron-ime-alis-sben03e-00-ime', '2026-12-05', 1275220),
  ('iron-ime-esc-sbee03e-00-ime', '2026-12-05', 1399700),
  ('iron-ime-esc-sbne03e-00-ime', '2026-12-05', 1458028),
  ('iron-ime-esc-sben03e-00-ime', '2026-12-05', 1455306),
  ('iron-ime-esc-hbeee03e-00-ime', '2026-12-05', 1371924),
  ('iron-ime-alco-ar10b38a-00-ime', '2026-12-05', 1644960),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-05', 1343560),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-07', 1343560),
  ('iron-ime-alco-arck45b-00-ime', '2026-12-08', 1343560),
  ('iron-ime-alco-bso384x-00-ime', '2026-12-05', 1129860),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-05', 1253640),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-06', 1253640),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-07', 1253640),
  ('iron-ime-alco-arck15b-00-ime', '2026-12-08', 1253640),
  ('iron-ime-ssc-lrenn52a1a-00-ime', '2026-12-05', 1268008),
  ('iron-ime-ssc-lrenn52a1a-00-ime', '2026-12-06', 1268008),
  ('iron-ime-alco-arc15ca-00-ime', '2026-12-05', 1387980),
  ('iron-ime-alco-arc15ca-00-ime', '2026-12-07', 1387980),
  ('iron-ime-ftsh-bsg194x-00-ime', '2026-12-07', 924175),
  ('iron-ime-ngfa-bsg194x-00-ime', '2026-12-07', 944828),
  ('iron-ime-kbl-bsg194x-00-ime', '2026-12-07', 791698),
  ('iron-ime-sjs-bsg194x-00-ime', '2026-12-07', 942895),
  ('iron-ime-smac-bsg017oo-00-ime', '2026-12-07', 782818),
  ('iron-ime-anf-bsg194x-00-ime', '2026-12-07', 942999),
  ('iron-ime-sis-bsg324x-00-ime', '2026-12-07', 938168),
  ('iron-ime-ftsh-bsg00oo-00-ime', '2026-12-07', 923949),
  ('iron-ime-pzb-bsg324x-00-ime', '2026-12-07', 928569),
  ('iron-ime-pbig-bsg194x-00-ime', '2026-12-07', 827097),
  ('iron-ime-msc-hs40009-00-ime', '2026-12-07', 1371451),
  ('iron-ime-sks-bsg324x-00-ime', '2026-12-07', 890707),
  ('iron-ime-ksc-bsg194x-00-ime', '2026-12-07', 935682),
  ('iron-ime-sks-bsg194x-00-ime', '2026-12-07', 939764),
  ('iron-ime-lae-ea009000-00-ime', '2026-12-08', 1113236),
  ('iron-ime-esc-mbnee03e-00-ime', '2026-12-08', 1126643),
  ('iron-ime-bsrc-ea003000-00-ime', '2026-12-08', 1143508),
  ('iron-ime-esc-mbeen03e-00-ime', '2026-12-08', 1127314),
  ('iron-ime-ant-ea007000-00-ime', '2026-12-08', 1159564),
  ('iron-ime-wsc-mbnen03e-00-ime', '2026-12-08', 1039952),
  ('iron-ime-esc-mbene03e-00-ime', '2026-12-08', 1125372),
  ('iron-ime-esc-mbeee03e-00-ime', '2026-12-08', 1122021),
  ('iron-ime-lae-ea007000-00-ime', '2026-12-08', 1113236),
  ('iron-ime-fnt-ea011000-00-ime', '2026-12-08', 1132859),
  ('iron-ime-fnt-ea007000-00-ime', '2026-12-08', 1132859),
  ('iron-ime-wsc-mbenn03e-00-ime', '2026-12-08', 1039952),
  ('iron-ime-psm-ptfooo000-00-ime', '2026-12-08', 1124947),
  ('iron-ime-bsrc-ea005000-00-ime', '2026-12-08', 1143508),
  ('iron-ime-alis-mbnne03e-00-ime', '2026-12-08', 1047531),
  ('iron-ime-yas-ptfooo000-00-ime', '2026-12-08', 1174820),
  ('iron-ime-zysf-ptfooo000-00-ime', '2026-12-08', 1097097),
  ('iron-ime-ysc-mbnne03e-00-ime', '2026-12-08', 1083999),
  ('iron-ime-ssse-ea014000-00-ime', '2026-12-08', 1147000),
  ('iron-ime-rss-ea009000-00-ime', '2026-12-08', 1198428),
  ('iron-ime-ssse-ea015000-00-ime', '2026-12-08', 1126433),
  ('iron-ime-ksfn-mbenn03e-00-ime', '2026-12-08', 1141999),
  ('iron-ime-nmfc-ea005000-00-ime', '2026-12-08', 1202252),
  ('iron-ime-spsg-mbenn03e-00-ime', '2026-12-08', 1061000),
  ('iron-ime-nfk-ptfooo000-00-ime', '2026-12-08', 1215864),
  ('iron-ime-esc-mbeee03en-00-ime', '2026-12-08', 1213911),
  ('iron-ime-kabs-ea003000-00-ime', '2026-12-08', 1203326),
  ('iron-ime-yas-ea013000-00-ime', '2026-12-08', 1265879),
  ('iron-ime-ksc-ssg09xroa-00-ime', '2026-12-05', 1155854),
  ('iron-ime-ksc-ssg09xroa-00-ime', '2026-12-09', 1049087),
  ('iron-ime-zbs-mreenna3b-00-ime', '2026-12-09', 1109161),
  ('iron-ime-esc-mrnenna3b-00-ime', '2026-12-09', 1103265),
  ('iron-ime-esc-mrnnena3b-00-ime', '2026-12-09', 1103265),
  ('iron-ime-esc-mrnnnea3b-00-ime', '2026-12-09', 1103265),
  ('iron-ime-fatc-hreenna3b-00-ime', '2026-12-09', 1103470),
  ('iron-ime-stpa-hreeeea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-esc-hrennna3b-00-ime', '2026-12-09', 1103265),
  ('iron-ime-drg-gs00101-00-ime', '2026-12-09', 2239107),
  ('iron-ime-ksco-hreeeea3bn-00-ime', '2026-12-09', 1077867),
  ('iron-ime-hssc-lrenna2b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-asc-mreeeea3b-00-ime', '2026-12-09', 1144688),
  ('iron-ime-khs-hs00000-00-ime', '2026-12-09', 1410910),
  ('iron-ime-dota-mreeeea3b-00-ime', '2026-12-09', 1100607),
  ('iron-ime-kso-mreeeea3b-00-ime', '2026-12-09', 1082138),
  ('iron-ime-hssc-lrnnea3b-00-ime', '2026-12-05', 1125990),
  ('iron-ime-hssc-lrnnea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-shs-mreeeea3b-00-ime', '2026-12-07', 1125990),
  ('iron-ime-shs-mreeeea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-ysc-mreeeea3b-00-ime', '2026-12-09', 1109003),
  ('iron-ime-rsp-hs00000-00-ime', '2026-12-09', 1443514),
  ('iron-ime-kas-hs00000-00-ime', '2026-12-09', 1423459),
  ('iron-ime-esme-hs00000-00-ime', '2026-12-09', 1350363),
  ('iron-ime-fsic-lrenna2b-00-ime', '2026-12-09', 1143664),
  ('iron-ime-azf-mreeeea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-nsic-lrnnea3b-00-ime', '2026-12-09', 1111527),
  ('iron-ime-aaim-lrnena2b-00-ime', '2026-12-09', 1111410),
  ('iron-ime-aws-cs21101-00-ime', '2026-12-09', 2078373),
  ('iron-ime-froj-mreeeea3b-00-ime', '2026-12-09', 1196437),
  ('iron-ime-ssc-mreeeea3b-00-ime', '2026-12-09', 1196488),
  ('iron-ime-sjs-lrnnea3b-00-ime', '2026-12-09', 1260232),
  ('iron-ime-sjs-hreeeea3b-00-ime', '2026-12-09', 1205388),
  ('iron-ime-sjs-mreeeea3b-00-ime', '2026-12-09', 1282901),
  ('iron-ime-osc-hs00000-00-ime', '2026-12-09', 1543015),
  ('iron-ime-tida-mreeeea3b-00-ime', '2026-12-09', 1100978),
  ('iron-ime-chg-gs00101-00-ime', '2026-12-09', 2296199),
  ('iron-ime-aksc-gs00101-00-ime', '2026-12-09', 2288213),
  ('iron-ime-stpa-mreeeea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-dts-mreeeea3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-hssc-lrnena3b-00-ime', '2026-12-09', 1111203),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-05', 1155854),
  ('iron-ime-hstc-ssg09xroa-00-ime', '2026-12-09', 1049087),
  ('iron-ime-msc-cs21101-00-ime', '2026-12-08', 1905623),
  ('iron-ime-snh-ptgooo000-00-ime', '2026-12-08', 1142767),
  ('iron-ime-nghs-bsg194x-00-ime', '2026-12-07', 978637),
  ('iron-ime-aisc-bsg194x-00-ime', '2026-12-07', 971405),
  ('iron-ime-zai-bso3220x-00-ime', '2026-12-07', 951041),
  ('iron-ime-srm-bsg017oo-00-ime', '2026-12-07', 943712),
  ('iron-ime-mbsi-bsg194x-00-ime', '2026-12-07', 831663),
  ('iron-ime-chmi-bsg194x-00-ime', '2026-12-07', 891771),
  ('iron-ime-mfni-bsg194x-00-ime', '2026-12-07', 942170),
  ('iron-ime-atsc-bsg017oo-00-ime', '2026-12-07', 937112),
  ('iron-ime-psa-bsg00oo-00-ime', '2026-12-07', 942797),
  ('iron-ime-sjs-bsg324x-00-ime', '2026-12-07', 948033),
  ('iron-ime-sis-bsg194x-00-ime', '2026-12-07', 942130),
  ('iron-ime-fgfk-bsg017oo-00-ime', '2026-12-07', 963999),
  ('iron-ime-sskc-bsg00oo-00-ime', '2026-12-07', 929038),
  ('iron-ime-fpgy-bsg324x-00-ime', '2026-12-07', 824649),
  ('iron-ime-gmb-bsg017oo-00-ime', '2026-12-07', 948789),
  ('iron-ime-znz-bso323x-00-ime', '2026-12-07', 797226),
  ('iron-ime-pbsc-bso1720x-00-ime', '2026-12-07', 869791),
  ('iron-ime-kdsc-bsg194x-00-ime', '2026-12-07', 983252),
  ('iron-ime-esc-hbenn03e-00-ime', '2026-12-05', 1407737),
  ('iron-ime-esc-hbnen03e-00-ime', '2026-12-05', 1428533),
  ('iron-ime-esc-hbnne03e-00-ime', '2026-12-05', 1470223),
  ('iron-ime-nfo-sw5549-00-ime', '2026-12-05', 1318737),
  ('iron-ime-alis-hbenn03e-00-ime', '2026-12-05', 1275203),
  ('iron-ime-froj-arck45b-00-ime', '2026-12-05', 1364000),
  ('iron-ime-froj-arck15b-00-ime', '2026-12-05', 1265000),
  ('iron-ime-asco-hbenn03e-00-ime', '2026-12-05', 1250000),
  ('iron-ime-pzb-sw5532-00-ime', '2026-12-05', 1190000),
  ('iron-ime-ksc-bso494x-00-ime', '2026-12-05', 1065126),
  ('iron-ime-froj-ar70cr2b-00-ime', '2026-12-05', 1430000),
  ('iron-ime-bisc-bso494x-00-ime', '2026-12-05', 1040000),
  ('iron-ime-rak-gs00101-00-ime', '2026-12-09', 2239107),
  ('iron-ime-ptfa-lrnena3b-00-ime', '2026-12-09', 1086333),
  ('iron-ime-ksrc-lrnnea3b-00-ime', '2026-12-09', 1104573),
  ('iron-ime-bmis-mreneea3b-00-ime', '2026-12-09', 1184393),
  ('iron-ime-msc-gs00101-00-ime', '2026-12-09', 2244813),
  ('iron-ime-ghir-dri-00-ime', '2026-12-06', 615806),
  ('iron-ime-imid-dri-616-ime', '2026-12-06', 555862),
  ('iron-ime-imid-dri-271-ime', '2026-12-06', 589034),
  ('iron-ime-bsc-dri-00-ime', '2026-12-06', 641472),
  ('iron-ime-spsc-dri-00-ime', '2026-12-06', 664785),
  ('iron-ime-sjs-dri-00-ime', '2026-12-06', 635087),
  ('iron-ime-gisd-dri-00-ime', '2026-12-06', 672986),
  ('iron-ime-khss-dribri-00-ime', '2026-12-06', 685886),
  ('iron-ime-bmis-dri-00-ime', '2026-12-06', 613788),
  ('iron-ime-smo-pell-00-ime', '2026-12-06', 231285),
  ('iron-ime-dkpc-oaioc-00-ime', '2026-12-06', 141867),
  ('iron-ime-snd-oaioc-00-ime', '2026-12-06', 138852),
  ('iron-ime-nimi-pell-00-ime', '2026-12-06', 225233),
  ('iron-ime-golg-pell-00-ime', '2026-12-06', 243612),
  ('iron-ime-golg-pell-00-ime', '2026-12-07', 243612),
  ('iron-ime-golg-pell-00-ime', '2026-12-08', 243612),
  ('iron-ime-chmi-oaioc-00-ime', '2026-12-06', 150034),
  ('iron-ime-ghz-pell-00-ime', '2026-12-06', 243612),
  ('iron-ime-ssmi-pell-00-ime', '2026-12-06', 231285),
  ('iron-ime-kave-oaioc-00-ime', '2026-12-06', 146508),
  ('iron-ime-kave-oaioc-00-ime', '2026-12-07', 146508),
  ('iron-ime-ghir-pell-00-ime', '2026-12-06', 231285),
  ('iron-ime-ghir-pell-00-ime', '2026-12-07', 231285),
  ('iron-ime-eitc-oaioc-00-ime', '2026-12-06', 162295),
  ('iron-ime-chmi-pell-00-ime', '2026-12-06', 225233),
  ('iron-ime-chmi-pell-00-ime', '2026-12-07', 225233),
  ('iron-ime-bisc-pell-00-ime', '2026-12-06', 237448),
  ('iron-ime-snd-pell-00-ime', '2026-12-06', 231285),
  ('iron-ime-snd-pell-00-ime', '2026-12-07', 231285),
  ('iron-ime-mso-oaiomfv-00-ime', '2026-12-06', 85000),
  ('iron-ime-fzi-pell-00-ime', '2026-12-06', 231285),
  ('iron-ime-mso-oaiol-00-ime', '2026-12-06', 85000);

INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual)
SELECT s.id, (w.d::date + time '12:00') AT TIME ZONE 'Asia/Tehran', w.price,
       COALESCE((SELECT id FROM market.sources WHERE name_fa = 'بورس کالای ایران' ORDER BY id LIMIT 1),
                (SELECT id FROM market.sources WHERE slug = 'manual')), true
FROM wk_ime w
JOIN market.price_series s ON s.slug = w.series
ON CONFLICT (series_id, observed_at) DO UPDATE
SET price_minor = EXCLUDED.price_minor, source_id = EXCLUDED.source_id, status = 'published', reviewed_at = NULL, is_manual = true;

-- A symbol that traded this week is shown (its product and series).
UPDATE market.price_series s SET active = true, updated_at = now()
FROM wk_ime w WHERE s.slug = w.series AND NOT s.active;
UPDATE market.products p SET active = true, updated_at = now()
FROM market.price_series s, wk_ime w WHERE s.product_id = p.id AND s.slug = w.series AND NOT p.active;

INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor)
SELECT DISTINCT ON (p.series_id) p.series_id, p.id, p.price_minor, p.observed_at, p.source_id,
       (SELECT q.price_minor FROM market.price_points q
        WHERE q.series_id = p.series_id AND q.status = 'published' AND q.observed_at < p.observed_at - interval '12 hours'
        ORDER BY q.observed_at DESC LIMIT 1)
FROM market.price_points p
JOIN market.price_series s ON s.id = p.series_id
WHERE p.status = 'published' AND s.slug IN (SELECT series FROM wk_ime)
ORDER BY p.series_id, p.observed_at DESC
ON CONFLICT (series_id) DO UPDATE
SET point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
    source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

UPDATE market.price_latest l SET updated_at = now() - interval '3 days'
WHERE l.series_id IN (SELECT s.id FROM market.price_series s WHERE s.slug IN (SELECT series FROM wk_ime));
UPDATE app.price_update_cursor
SET notified_through = now() - interval '3 days' + interval '1 second'
WHERE notified_through < now() - interval '3 days' + interval '1 second';
END
$wk$;
-- +goose StatementEnd

-- +goose Down
-- Nothing: staff can void or correct any price in the admin.
SELECT 1;
