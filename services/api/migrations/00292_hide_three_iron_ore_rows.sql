-- +goose Up
-- Three iron ore raw-material rows are hidden (owner, 2026-12-10): their 17 Azar prices are far below the exchange (IME) and he has not confirmed them yet:
-- «سنگ آهن دانه بندی توسعه فرآوری صنایع و معادن ماهان سیرجان» (iron-raw-0016), «کنسانتره سنگ آهن بین المللی اسم ایران» (0023) and
-- «کنسانتره سنگ آهن مهندسی فکور صنعت تهران» (0038). Hidden = inactive: the rows and their history stay, staff can show them again in the admin.
-- Safe to run twice and on a database that lacks the rows (it only matches by slug).
WITH hide (slug) AS (VALUES ('iron-raw-0016'), ('iron-raw-0023'), ('iron-raw-0038')), s AS (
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
