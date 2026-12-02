-- +goose Up
-- Two groups of IME rows are hidden (client, 2026-12-02; hidden = inactive: the rows and any price history stay, staff can
-- show them again in the admin):
--   * the two copper cathode rows whose producer in the exchange file is «تماس» (symbols TMS-OACCAA-00 and TMS-OACCAAL-00):
--     nobody could say who that is (a web search found nothing), so they stay off the site until the client knows;
--   * the 26 old IME rows that are not in any of the client's export files and have no price (3 aluminium, 3 copper, 17 iron,
--     1 zinc, 2 lead leftovers): the client has no price for them either («if I had a price I would have sent it»).
-- Safe to run twice and on a database that lacks any of the rows (it only matches by slug).
WITH hide (slug) AS (VALUES
  ('copper-ime-tms-oaccaa'), ('copper-ime-tms-oaccaal'),
  ('aluminum-ime-aagp-aplm2p2'), ('aluminum-ime-akz-ar9p5aa'), ('aluminum-ime-rsec-ar9p5aa'),
  ('copper-ime-aek-cr018oo'), ('copper-ime-kzc-cr018oo'), ('copper-ime-simc-cr08ab'),
  ('iron-ime-azf-hreeeea3bn-00'), ('iron-ime-azf-mreeeea2b-00'), ('iron-ime-dts-mreeeea3bn-00'),
  ('iron-ime-esc-bso156x-00'), ('iron-ime-fzi-bso454x-00'), ('iron-ime-fzi-bso494o-00'),
  ('iron-ime-psc-arc15eb-00'), ('iron-ime-psc-arc45eb-00'), ('iron-ime-psc-bso78oo-00'),
  ('iron-ime-smc-hreenna3bn-00'), ('iron-ime-smc-mrnneea3bn-00'),
  ('iron-ime-ssc-lrenn52a1a-00'), ('iron-ime-ssc-lrnena1a-00'),
  ('iron-ime-tida-arck15b-00'), ('iron-ime-tida-arck45b-00'), ('iron-ime-tida-hreeeea3bn-00'),
  ('iron-ime-tida-mreeeea3bn-00'), ('iron-ime-yas-ea012000-00'),
  ('lead-ime-deposit-ingot'), ('zinc-ime-snrz-zib1')
), s AS (
  UPDATE market.price_series ps SET active = false, updated_at = now()
  FROM market.products p, hide h
  WHERE p.id = ps.product_id AND p.slug = h.slug AND ps.active
  RETURNING ps.id
)
UPDATE market.products p SET active = false, updated_at = now()
FROM hide h
WHERE p.slug = h.slug AND p.active;

-- +goose Down
-- Nothing: staff can show the rows again in the admin.
SELECT 1;
