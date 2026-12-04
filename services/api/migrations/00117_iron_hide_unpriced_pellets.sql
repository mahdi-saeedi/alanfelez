-- +goose Up
-- Three iron pellet products are hidden (owner, 2026-12-04: «if a mineral product is on the site and I have no price for it, take it off:
-- I could not find a price source»): «گندله آهن احیا استیل فولاد بافت», «گندله آهن فولاد شادگان» and «گندله سنگ آهن ارفع» (iron-raw-0002,
-- 0003, 0007). The client's iron raw-material file has no price for them. Hidden = inactive: the rows and any price history stay, staff can
-- show them again in the admin. Safe to run twice and on a database that lacks the rows (it only matches by slug).
WITH hide (slug) AS (VALUES ('iron-raw-0002'), ('iron-raw-0003'), ('iron-raw-0007')), s AS (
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
