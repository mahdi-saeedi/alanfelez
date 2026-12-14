-- +goose Up
-- The IME prices of 23 Azar 1405 (00307) were loaded like the earlier IME loads, kept out of the «prices updated» SMS (their latest
-- price was dated 3 days back). The owner wants the SMS for exchange loads too (2026-12-14), so the 39 symbols of 00307 are marked as
-- changed now: the IME «updated» SMS per metal goes out 15 minutes later, between 08:00 and 22:00 Tehran time, to the Gold members
-- who chose that metal. Only symbols whose price differs from the previous close count (the rule of 00099). Safe to run twice.
UPDATE market.price_latest l SET updated_at = now()
FROM market.price_series s
WHERE s.id = l.series_id AND s.slug IN (
  'aluminum-ime-alsu-ap0610a1-ime',
  'aluminum-ime-iac-ap15351-ime',
  'copper-ime-cwd-cr08ab-ime',
  'copper-ime-jsnw-cr08ab-ime',
  'copper-ime-nci-cr08ab-ime',
  'copper-ime-srbk-cr08ab-ime',
  'iron-ime-aisc-bsg194x-00-ime',
  'iron-ime-akas-bsg194x-00-ime',
  'iron-ime-alco-arck15b-00-ime',
  'iron-ime-alco-arck45b-00-ime',
  'iron-ime-anf-bsg194x-00-ime',
  'iron-ime-atsc-bsg017oo-00-ime',
  'iron-ime-chmi-bsg194x-00-ime',
  'iron-ime-chmi-pell-00-ime',
  'iron-ime-ftsh-bsg00oo-00-ime',
  'iron-ime-ftsh-bsg017oo-00-ime',
  'iron-ime-ftsh-bsg194x-00-ime',
  'iron-ime-ftsh-bsg324x-00-ime',
  'iron-ime-fzi-bsg194x-00-ime',
  'iron-ime-fzi-bsg324x-00-ime',
  'iron-ime-gmb-bsg017oo-00-ime',
  'iron-ime-golg-pell-00-ime',
  'iron-ime-jast-bsg017oo-00-ime',
  'iron-ime-ksc-bsg194x-00-ime',
  'iron-ime-kskc-bsg194x-00-ime',
  'iron-ime-mbsi-bsg194x-00-ime',
  'iron-ime-mfni-bsg194x-00-ime',
  'iron-ime-msc-ps10000-00-ime',
  'iron-ime-msc-ts11112-00-ime',
  'iron-ime-ngfa-bsg194x-00-ime',
  'iron-ime-nghs-bsg194x-00-ime',
  'iron-ime-pbig-bsg194x-00-ime',
  'iron-ime-psa-bsg00oo-00-ime',
  'iron-ime-sis-bsg194x-00-ime',
  'iron-ime-sskc-bsg00oo-00-ime',
  'iron-ime-tfet-bsg017oo-00-ime',
  'iron-ime-ybsc-bsg194x-00-ime',
  'iron-ime-zajt-bsg194x-00-ime',
  'iron-ime-znz-bso323x-00-ime');

-- +goose Down
-- Nothing: staff can correct any price in the admin.
SELECT 1;
