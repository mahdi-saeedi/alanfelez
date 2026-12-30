-- Price series, points and latest prices (internal/prices). Money is minor units; time is UTC.

-- name: ListLatestPrices :many
-- One row per active series, with its latest published point (NULL when the series has no data yet).
SELECT s.id, s.slug, s.currency, s.unit, s.is_base, s.max_jump_bp, s.active,
       p.slug AS product_slug, p.name_fa AS product_fa, p.name_en AS product_en,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en,
       c.slug AS category_slug, c.name_fa AS category_fa, c.name_en AS category_en,
       mk.slug AS market_slug, mk.name_fa AS market_fa, mk.name_en AS market_en, mk.scope AS market_scope,
       l.point_id, l.price_minor, l.observed_at,
       -- World and IME prices come out in steps (weekends, weekly exchange files), and staff save the unchanged price again
       -- with a new date; that would show 0 %. For those two markets an unchanged price is compared with the last DIFFERENT
       -- price of the last 14 days instead (owner, 2026-12-13): step_prev_close_minor, used when above 0. Other markets: 0.
       l.prev_close_minor, COALESCE(d.price_minor, 0)::bigint AS step_prev_close_minor,
       -- When the price the change is measured from was observed (the movers lists skip old ones, owner 2026-12-26).
       COALESCE(d.observed_at, pc.observed_at)::timestamptz AS previous_at,
       src.slug AS source_slug, src.provider AS source_provider, src.name_fa AS source_fa, src.name_en AS source_en,
       g.id AS group_id, g.name_fa AS group_fa, g.name_en AS group_en, g.sort AS group_sort,
       s.sort AS series_sort, c.sort AS category_sort
FROM market.price_series s
JOIN market.products p            ON p.id = s.product_id
JOIN market.metals m              ON m.id = p.metal_id
JOIN market.product_categories c  ON c.id = p.category_id
JOIN market.markets mk            ON mk.id = s.market_id
LEFT JOIN market.product_groups g ON g.id = p.group_id
LEFT JOIN market.price_latest l   ON l.series_id = s.id
LEFT JOIN LATERAL (
  SELECT q.price_minor, q.observed_at FROM market.price_points q
  WHERE (mk.scope = 'global' OR mk.slug = 'ime') AND l.prev_close_minor IS NOT DISTINCT FROM l.price_minor
    AND q.series_id = s.id AND q.status = 'published' AND q.price_minor <> l.price_minor
    AND q.observed_at < l.observed_at AND q.observed_at >= l.observed_at - interval '14 days'
  ORDER BY q.observed_at DESC LIMIT 1
) d ON true
LEFT JOIN LATERAL (
  SELECT q.observed_at FROM market.price_points q
  WHERE q.series_id = s.id AND q.status = 'published' AND q.observed_at < date_trunc('day', l.observed_at, 'Asia/Tehran')
  ORDER BY q.observed_at DESC LIMIT 1
) pc ON true
LEFT JOIN market.sources src      ON src.id = l.source_id
WHERE (s.active AND p.active) OR sqlc.arg(include_inactive)::boolean
ORDER BY m.sort, s.sort, s.slug;

-- name: GetSeriesBySlug :one
SELECT s.id, s.slug, s.currency, s.unit, s.is_base, s.max_jump_bp, s.active,
       p.slug AS product_slug, p.name_fa AS product_fa, p.name_en AS product_en,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en,
       c.slug AS category_slug, c.name_fa AS category_fa, c.name_en AS category_en,
       mk.slug AS market_slug, mk.name_fa AS market_fa, mk.name_en AS market_en, mk.scope AS market_scope
FROM market.price_series s
JOIN market.products p            ON p.id = s.product_id
JOIN market.metals m              ON m.id = p.metal_id
JOIN market.product_categories c  ON c.id = p.category_id
JOIN market.markets mk            ON mk.id = s.market_id
WHERE s.slug = $1;

-- name: GetSeriesIDs :many
-- Resolves slugs for ingestion. Inactive series are included so the caller can report them.
SELECT id, slug, currency, unit, is_base, max_jump_bp, active FROM market.price_series WHERE slug = ANY(sqlc.arg(slugs)::text[]);

-- name: GetSeriesByID :one
SELECT id, slug, currency, unit, is_base, max_jump_bp, active FROM market.price_series WHERE id = $1;

-- name: SeriesPoints :many
-- Downsampled history: the last published price per bucket. Buckets are aligned to Tehran midnight so daily
-- buckets are calendar days in Iran.
SELECT (max(observed_at))::timestamptz AS t,
       ((array_agg(price_minor ORDER BY observed_at DESC))[1])::bigint AS price_minor
FROM market.price_points
WHERE series_id = sqlc.arg(series_id) AND status = 'published'
  AND observed_at >= sqlc.arg(since) AND observed_at <= sqlc.arg(until)
GROUP BY date_bin(make_interval(secs => sqlc.arg(bucket_seconds)::int), observed_at, '2000-01-01 00:00:00+03:30'::timestamptz)
ORDER BY t;

-- name: FirstPointAt :one
SELECT min(observed_at)::timestamptz FROM market.price_points WHERE series_id = $1 AND status = 'published';

-- name: CountPoints :one
SELECT count(*) FROM market.price_points WHERE series_id = $1;

-- Ingestion (always inside one transaction per batch) ---------------------------------------------------------

-- name: LockLatest :one
SELECT series_id, point_id, price_minor, observed_at, source_id, prev_close_minor
FROM market.price_latest WHERE series_id = $1 FOR UPDATE;

-- name: InsertPoint :one
-- ON CONFLICT DO NOTHING makes re-ingesting the same quote a no-op (no row returned).
INSERT INTO market.price_points (series_id, observed_at, price_minor, source_id, is_manual, entered_by, status)
VALUES ($1, $2, $3, $4, $5, $6, $7)
ON CONFLICT (series_id, observed_at) DO NOTHING
RETURNING id, created_at;

-- name: UpsertLatest :exec
INSERT INTO market.price_latest (series_id, point_id, price_minor, observed_at, source_id, prev_close_minor, updated_at)
VALUES ($1, $2, $3, $4, $5, $6, now())
ON CONFLICT (series_id) DO UPDATE SET
  point_id = EXCLUDED.point_id, price_minor = EXCLUDED.price_minor, observed_at = EXCLUDED.observed_at,
  source_id = EXCLUDED.source_id, prev_close_minor = EXCLUDED.prev_close_minor, updated_at = now();

-- name: LastCloseBefore :one
-- The last published price before a moment (used for prev_close when the latest point is replaced out of order).
SELECT price_minor FROM market.price_points
WHERE series_id = $1 AND status = 'published' AND observed_at < $2
ORDER BY observed_at DESC LIMIT 1;

-- name: PriceAround :one
-- The published price nearest to a moment, for the outlier gate of a back-dated quote: the last one before it, or
-- (when there is none) the first one after it. No row = the series has no published price at all.
SELECT price_minor FROM (
  (SELECT pp.price_minor, 0 AS side FROM market.price_points pp
   WHERE pp.series_id = sqlc.arg(series_id) AND pp.status = 'published' AND pp.observed_at < sqlc.arg(at)
   ORDER BY pp.observed_at DESC LIMIT 1)
  UNION ALL
  (SELECT pp.price_minor, 1 AS side FROM market.price_points pp
   WHERE pp.series_id = sqlc.arg(series_id) AND pp.status = 'published' AND pp.observed_at > sqlc.arg(at)
   ORDER BY pp.observed_at ASC LIMIT 1)
) around ORDER BY side LIMIT 1;

-- name: AdminPricesAt :many
-- The price of every series at a moment: its last published point at or before it (the admin's "prices on a date").
SELECT DISTINCT ON (pp.series_id) s.slug AS series_slug, pp.id, pp.price_minor, pp.observed_at, pp.is_manual
FROM market.price_points pp
JOIN market.price_series s ON s.id = pp.series_id
WHERE pp.status = 'published' AND pp.observed_at <= sqlc.arg(at)
ORDER BY pp.series_id, pp.observed_at DESC;

-- Review of quarantined points -----------------------------------------------------------------------------

-- name: ListQuarantined :many
SELECT pp.id, s.slug AS series_slug, pp.price_minor, pp.observed_at, pp.status, pp.is_manual, pp.entered_by, pp.created_at,
       src.slug AS source_slug, l.price_minor AS latest_minor
FROM market.price_points pp
JOIN market.price_series s   ON s.id = pp.series_id
JOIN market.sources src      ON src.id = pp.source_id
LEFT JOIN market.price_latest l ON l.series_id = pp.series_id
WHERE pp.status = 'quarantined'
ORDER BY pp.created_at
LIMIT 200;

-- name: LockPoint :one
SELECT pp.id, pp.series_id, pp.price_minor, pp.observed_at, pp.status, pp.is_manual, pp.entered_by, pp.created_at,
       pp.source_id, s.slug AS series_slug, src.slug AS source_slug
FROM market.price_points pp
JOIN market.price_series s ON s.id = pp.series_id
JOIN market.sources src    ON src.id = pp.source_id
WHERE pp.id = $1
FOR UPDATE OF pp;

-- name: SetPointStatus :exec
UPDATE market.price_points SET status = $2, reviewed_by = $3, reviewed_at = now() WHERE id = $1;

-- Price history and voiding (admin) ------------------------------------------------------------------------

-- name: AdminSeriesPoints :many
-- Recent points of one series in every status, newest first, with the staff names from the audit log and the
-- published price before each point (so the admin can show "from → to").
SELECT pp.id, pp.price_minor, pp.observed_at, pp.status, pp.is_manual, pp.entered_by, pp.created_at, pp.reviewed_at,
       src.slug AS source_slug,
       COALESCE((SELECT a.actor_name FROM app.audit_log a
                 WHERE a.entity = 'price_point' AND a.entity_id = pp.id::text AND a.action = 'price.manual_entry'
                 ORDER BY a.at LIMIT 1), '')::text AS entered_by_name,
       COALESCE((SELECT a.actor_name FROM app.audit_log a
                 WHERE a.entity = 'price_point' AND a.entity_id = pp.id::text
                   AND a.action IN ('price.approve', 'price.reject', 'price.void')
                 ORDER BY a.at DESC LIMIT 1), '')::text AS reviewed_by_name,
       COALESCE((SELECT prev.price_minor FROM market.price_points prev
                 WHERE prev.series_id = pp.series_id AND prev.status = 'published' AND prev.observed_at < pp.observed_at
                 ORDER BY prev.observed_at DESC LIMIT 1), 0)::bigint AS previous_minor
FROM market.price_points pp
JOIN market.sources src ON src.id = pp.source_id
WHERE pp.series_id = sqlc.arg(series_id)
ORDER BY pp.observed_at DESC
LIMIT sqlc.arg(max_rows);

-- name: LatestPublishedPoint :one
-- After a void: the newest published point that is left becomes the latest price.
SELECT id, price_minor, observed_at, source_id FROM market.price_points
WHERE series_id = $1 AND status = 'published'
ORDER BY observed_at DESC LIMIT 1;

-- name: DeleteLatest :exec
DELETE FROM market.price_latest WHERE series_id = $1;

-- Catalog (admin): metals, products, series ------------------------------------------------------------------

-- name: AdminListMetals :many
SELECT slug, name_fa, name_en FROM market.metals ORDER BY sort, slug;

-- name: AdminListProducts :many
SELECT p.slug, m.slug AS metal_slug, c.slug AS category_slug, p.name_fa, p.name_en, p.active, p.group_id
FROM market.products p
JOIN market.metals m             ON m.id = p.metal_id
JOIN market.product_categories c ON c.id = p.category_id
ORDER BY m.sort, p.sort, p.slug;

-- name: AdminListCategories :many
SELECT slug, name_fa, name_en FROM market.product_categories ORDER BY sort, slug;

-- name: AdminListMarkets :many
SELECT slug, name_fa, name_en FROM market.markets ORDER BY sort, slug;

-- name: InsertMetal :one
-- No row back = the slug is taken.
INSERT INTO market.metals (slug, name_fa, name_en, sort)
VALUES (sqlc.arg(slug), sqlc.arg(name_fa), sqlc.narg(name_en), (SELECT COALESCE(max(sort), 0) + 1 FROM market.metals))
ON CONFLICT (slug) DO NOTHING
RETURNING slug, name_fa, name_en;

-- name: InsertProduct :one
-- No row back = the slug is taken, or the metal or category doesn't exist (the handler tells which).
INSERT INTO market.products (slug, metal_id, category_id, name_fa, name_en, sort)
SELECT sqlc.arg(slug), m.id, c.id, sqlc.arg(name_fa), sqlc.narg(name_en),
       (SELECT COALESCE(max(sort), 0) + 1 FROM market.products)
FROM market.metals m, market.product_categories c
WHERE m.slug = sqlc.arg(metal) AND c.slug = sqlc.arg(category)
ON CONFLICT (slug) DO NOTHING
RETURNING id;

-- name: InsertSeries :one
-- New series are base (free) in global markets (LME, «بازار جهانی») and on the IME (بورس کالا): the client's plan
-- table (2026-10-26). Domestic day prices (free market, Iran iron market) are Silver and Gold.
-- No row back = the slug or the product × market × currency × unit combination is taken, or a reference is unknown.
INSERT INTO market.price_series (slug, product_id, market_id, currency, unit, is_base, max_jump_bp, sort)
SELECT sqlc.arg(slug), p.id, mk.id, sqlc.arg(currency), sqlc.arg(unit), (mk.scope = 'global' OR mk.slug = 'ime'), sqlc.arg(max_jump_bp),
       (SELECT COALESCE(max(sort), 0) + 1 FROM market.price_series)
FROM market.products p, market.markets mk
WHERE p.slug = sqlc.arg(product) AND mk.slug = sqlc.arg(market)
ON CONFLICT DO NOTHING
RETURNING id;

-- name: CatalogRefsExist :one
-- Which references of a new product or series exist (to answer 404 rather than 409).
SELECT EXISTS (SELECT 1 FROM market.metals m WHERE m.slug = sqlc.arg(metal))                AS metal,
       EXISTS (SELECT 1 FROM market.product_categories c WHERE c.slug = sqlc.arg(category)) AS category,
       EXISTS (SELECT 1 FROM market.products p WHERE p.slug = sqlc.arg(product))            AS product,
       EXISTS (SELECT 1 FROM market.markets mk WHERE mk.slug = sqlc.arg(market))           AS market;

-- name: SetProductActive :execrows
UPDATE market.products SET active = $2, updated_at = now() WHERE slug = $1;

-- name: SetSeriesActive :execrows
UPDATE market.price_series SET active = $2, updated_at = now() WHERE slug = $1;

-- name: RenameMetal :execrows
UPDATE market.metals SET name_fa = sqlc.arg(name_fa), name_en = sqlc.narg(name_en) WHERE slug = sqlc.arg(slug);

-- name: UpdateProduct :execrows
-- category NULL keeps the current one; an unknown category slug updates nothing (the handler answers 404).
UPDATE market.products p SET name_fa = sqlc.arg(name_fa), name_en = sqlc.narg(name_en),
  category_id = COALESCE((SELECT c.id FROM market.product_categories c WHERE c.slug = sqlc.narg(category)::text), p.category_id),
  -- A group stays only while the category does; a new category drops it unless a group is set in the same call.
  group_id = CASE WHEN sqlc.narg(category)::text IS NOT NULL
                   AND sqlc.narg(category)::text <> (SELECT c.slug FROM market.product_categories c WHERE c.id = p.category_id)
                  THEN NULL ELSE p.group_id END,
  updated_at = now()
WHERE p.slug = sqlc.arg(slug)
  AND (sqlc.narg(category)::text IS NULL OR EXISTS (SELECT 1 FROM market.product_categories c WHERE c.slug = sqlc.narg(category)::text));

-- name: ProductHasPrices :one
SELECT EXISTS (SELECT 1 FROM market.price_points pp JOIN market.price_series s ON s.id = pp.series_id
               JOIN market.products p ON p.id = s.product_id WHERE p.slug = $1);

-- name: SeriesHasPrices :one
SELECT EXISTS (SELECT 1 FROM market.price_points pp JOIN market.price_series s ON s.id = pp.series_id WHERE s.slug = $1);

-- name: DeleteProductSeries :exec
DELETE FROM market.price_series s USING market.products p WHERE s.product_id = p.id AND p.slug = $1;

-- name: DeleteProduct :execrows
DELETE FROM market.products WHERE slug = $1;

-- name: DeleteSeries :execrows
DELETE FROM market.price_series WHERE slug = $1;

-- name: MetalHasProducts :one
SELECT EXISTS (SELECT 1 FROM market.products p JOIN market.metals m ON m.id = p.metal_id WHERE m.slug = $1);

-- name: DeleteMetal :execrows
DELETE FROM market.metals WHERE slug = $1;

-- Sources ----------------------------------------------------------------------------------------------------

-- name: ListSources :many
SELECT id, slug, name_fa, name_en, provider, config, fetch_interval_s, stale_after_s, active
FROM market.sources ORDER BY slug;

-- name: GetSourceBySlug :one
SELECT id, slug, name_fa, name_en, provider, config, fetch_interval_s, stale_after_s, active
FROM market.sources WHERE slug = $1;

-- name: InsertSourceRun :exec
INSERT INTO market.source_runs (source_id, started_at, finished_at, status, points, quarantined, error)
VALUES ($1, $2, now(), $3, $4, $5, $6);

-- name: SourceHealth :many
SELECT src.slug, src.name_fa, src.name_en, src.provider, src.active, src.fetch_interval_s, src.stale_after_s,
       lr.started_at AS last_run_at, COALESCE(lr.status, '')::text AS last_run_status, lr.error AS last_error,
       (SELECT max(r.started_at) FROM market.source_runs r WHERE r.source_id = src.id AND r.status = 'ok')::timestamptz AS last_success_at,
       (SELECT max(pp.created_at) FROM market.price_points pp WHERE pp.source_id = src.id)::timestamptz AS last_point_at
FROM market.sources src
LEFT JOIN LATERAL (
  SELECT r.started_at, r.status, r.error FROM market.source_runs r
  WHERE r.source_id = src.id ORDER BY r.started_at DESC LIMIT 1
) lr ON true
ORDER BY src.slug;

-- name: DeleteOldSourceRuns :execrows
DELETE FROM market.source_runs WHERE started_at < $1;

-- name: SourceHasPoints :one
SELECT EXISTS (SELECT 1 FROM market.price_points WHERE source_id = $1);

-- name: LatestPriceBySlug :many
SELECT s.slug, l.price_minor FROM market.price_latest l JOIN market.price_series s ON s.id = l.series_id;

-- name: AdminListGroups :many
SELECT g.id, m.slug AS metal_slug, c.slug AS category_slug, g.name_fa, g.name_en, g.sort
FROM market.product_groups g
JOIN market.metals m             ON m.id = g.metal_id
JOIN market.product_categories c ON c.id = g.category_id
ORDER BY m.sort, c.sort, g.sort, g.id;

-- name: InsertGroup :one
-- No row back = the metal or category doesn't exist; a unique violation = the name is taken in that metal and category.
INSERT INTO market.product_groups (metal_id, category_id, name_fa, name_en, sort)
SELECT m.id, c.id, sqlc.arg(name_fa), sqlc.narg(name_en),
       (SELECT COALESCE(max(g.sort), 0) + 1 FROM market.product_groups g WHERE g.metal_id = m.id AND g.category_id = c.id)
FROM market.metals m, market.product_categories c
WHERE m.slug = sqlc.arg(metal) AND c.slug = sqlc.arg(category)
RETURNING id, sort;

-- name: UpdateGroup :execrows
UPDATE market.product_groups SET name_fa = sqlc.arg(name_fa), name_en = sqlc.narg(name_en),
  sort = COALESCE(sqlc.narg(sort)::int, sort)
WHERE id = sqlc.arg(id);

-- name: DeleteGroup :execrows
-- Its products become ungrouped (ON DELETE SET NULL).
DELETE FROM market.product_groups WHERE id = $1;

-- name: SetProductGroup :execrows
-- group_id NULL = no group. A group of another metal or category updates nothing (the handler answers 400).
UPDATE market.products p SET group_id = sqlc.narg(group_id)::smallint, updated_at = now()
WHERE p.slug = sqlc.arg(slug)
  AND (sqlc.narg(group_id)::smallint IS NULL OR EXISTS (
    SELECT 1 FROM market.product_groups g WHERE g.id = sqlc.narg(group_id)::smallint AND g.metal_id = p.metal_id AND g.category_id = p.category_id));

-- name: ProductExists :one
SELECT EXISTS (SELECT 1 FROM market.products WHERE slug = $1);

-- name: VoidPointsInRange :execrows
-- Bulk void (client, 2026-11-02): every published point of a series, or those in [from, to). Kept as rejected.
UPDATE market.price_points SET status = 'rejected', reviewed_by = sqlc.narg(actor)::uuid, reviewed_at = now()
WHERE series_id = sqlc.arg(series_id) AND status = 'published'
  AND (sqlc.narg(from_at)::timestamptz IS NULL OR observed_at >= sqlc.narg(from_at)::timestamptz)
  AND (sqlc.narg(to_at)::timestamptz IS NULL OR observed_at < sqlc.narg(to_at)::timestamptz);

-- name: ListPriceOffers :many
-- Every seller of every series (market.price_offers), best first. The API shows a series' list only while its best
-- price is still the series' latest price.
SELECT s.slug AS series_slug, o.position, o.name, o.phone, o.price_minor
FROM market.price_offers o
JOIN market.price_series s ON s.id = o.series_id
ORDER BY o.series_id, o.position;

-- name: DeletePriceOffers :exec
DELETE FROM market.price_offers WHERE series_id = $1;

-- name: InsertPriceOffer :exec
INSERT INTO market.price_offers (series_id, position, name, phone, price_minor, entered_by)
VALUES ($1, $2, $3, $4, $5, sqlc.narg(entered_by));

-- name: ListPriceAverages :many
-- The average of each series' daily closes (Asia/Tehran days) since `since`; series with too few days are left out.
SELECT s.slug, round(avg(d.price_minor))::bigint AS average_minor
FROM (
  SELECT DISTINCT ON (q.series_id, (q.observed_at AT TIME ZONE 'Asia/Tehran')::date) q.series_id, q.price_minor
  FROM market.price_points q
  WHERE q.status = 'published' AND q.observed_at >= sqlc.arg(since)::timestamptz
  ORDER BY q.series_id, (q.observed_at AT TIME ZONE 'Asia/Tehran')::date, q.observed_at DESC
) d
JOIN market.price_series s ON s.id = d.series_id AND s.active
GROUP BY s.slug
HAVING count(*) >= sqlc.arg(min_days)::int;
