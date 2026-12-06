-- CMS content (internal/content): articles, FAQ, pages, site settings. Public reads only see published rows.

-- name: ListArticleCategories :many
SELECT id, slug, name_fa, name_en, sort FROM app.article_categories ORDER BY sort, id;

-- name: CreateArticleCategory :one
INSERT INTO app.article_categories (slug, name_fa, name_en, sort) VALUES ($1, $2, $3, $4)
RETURNING id, slug, name_fa, name_en, sort;

-- name: UpdateArticleCategory :one
UPDATE app.article_categories SET name_fa = $2, name_en = $3, sort = $4 WHERE slug = $1
RETURNING id, slug, name_fa, name_en, sort;

-- name: ListPublishedArticles :many
-- Newest first. Filters are optional (NULL = any). analysis_kind 'technical' also lists the ones with no kind set.
SELECT a.id, a.type, a.slug, a.outlook, a.analysis_kind, a.featured, a.title_fa, a.title_en, a.summary_fa, a.summary_en,
       a.keywords_fa, a.keywords_en, a.cover_url, a.read_minutes, a.published_at,
       c.slug AS category_slug, c.name_fa AS category_fa, c.name_en AS category_en,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en
FROM app.articles a
LEFT JOIN app.article_categories c ON c.id = a.category_id
LEFT JOIN market.metals m ON m.id = a.metal_id
WHERE a.status = 'published' AND a.published_at <= now()
  AND (sqlc.narg(types)::text[] IS NULL OR a.type = ANY (sqlc.narg(types)::text[]))
  AND (sqlc.narg(category)::text IS NULL OR c.slug = sqlc.narg(category)::text)
  AND (sqlc.narg(metal)::text IS NULL OR m.slug = sqlc.narg(metal)::text)
  AND (sqlc.narg(analysis_kind)::text IS NULL OR a.analysis_kind = sqlc.narg(analysis_kind)::text
       OR (sqlc.narg(analysis_kind)::text = 'technical' AND a.analysis_kind IS NULL))
ORDER BY a.published_at DESC, a.id
LIMIT sqlc.arg(lim) OFFSET sqlc.arg(off);

-- name: CountPublishedArticles :one
SELECT count(*) FROM app.articles a
LEFT JOIN app.article_categories c ON c.id = a.category_id
LEFT JOIN market.metals m ON m.id = a.metal_id
WHERE a.status = 'published' AND a.published_at <= now()
  AND (sqlc.narg(types)::text[] IS NULL OR a.type = ANY (sqlc.narg(types)::text[]))
  AND (sqlc.narg(category)::text IS NULL OR c.slug = sqlc.narg(category)::text)
  AND (sqlc.narg(metal)::text IS NULL OR m.slug = sqlc.narg(metal)::text)
  AND (sqlc.narg(analysis_kind)::text IS NULL OR a.analysis_kind = sqlc.narg(analysis_kind)::text
       OR (sqlc.narg(analysis_kind)::text = 'technical' AND a.analysis_kind IS NULL));

-- name: GetPublishedArticle :one
SELECT a.id, a.type, a.slug, a.outlook, a.analysis_kind, a.featured, a.title_fa, a.title_en, a.summary_fa, a.summary_en,
       a.keywords_fa, a.keywords_en, a.body_fa, a.body_en, a.author_fa, a.author_en, a.cover_url, a.read_minutes, a.published_at, a.updated_at,
       a.video_url, a.video_key,
       c.slug AS category_slug, c.name_fa AS category_fa, c.name_en AS category_en,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en
FROM app.articles a
LEFT JOIN app.article_categories c ON c.id = a.category_id
LEFT JOIN market.metals m ON m.id = a.metal_id
WHERE a.slug = $1 AND a.status = 'published' AND a.published_at <= now();

-- name: AdminListArticles :many
SELECT a.id, a.type, a.slug, a.status, a.featured, a.title_fa, a.title_en, a.published_at, a.updated_at,
       c.slug AS category_slug, m.slug AS metal_slug
FROM app.articles a
LEFT JOIN app.article_categories c ON c.id = a.category_id
LEFT JOIN market.metals m ON m.id = a.metal_id
WHERE (sqlc.narg(type)::text IS NULL OR a.type = sqlc.narg(type)::text)
  AND (sqlc.narg(status)::text IS NULL OR a.status = sqlc.narg(status)::text)
  AND (sqlc.arg(q)::text = '' OR a.title_fa ILIKE '%' || sqlc.arg(q)::text || '%'
       OR a.title_en ILIKE '%' || sqlc.arg(q)::text || '%' OR a.slug LIKE '%' || sqlc.arg(q)::text || '%')
ORDER BY a.updated_at DESC
LIMIT 200;

-- name: GetArticle :one
SELECT a.id, a.type, a.slug, a.status, a.outlook, a.analysis_kind, a.featured, a.title_fa, a.title_en, a.summary_fa, a.summary_en,
       a.keywords_fa, a.keywords_en, a.body_fa, a.body_en, a.author_fa, a.author_en, a.cover_url, a.read_minutes, a.published_at,
       a.created_at, a.updated_at, c.slug AS category_slug, m.slug AS metal_slug, a.video_url, a.video_key
FROM app.articles a
LEFT JOIN app.article_categories c ON c.id = a.category_id
LEFT JOIN market.metals m ON m.id = a.metal_id
WHERE a.id = $1;

-- name: CreateArticle :one
INSERT INTO app.articles (type, slug, status, category_id, metal_id, outlook, analysis_kind, featured, title_fa, title_en,
                          summary_fa, summary_en, keywords_fa, keywords_en, body_fa, body_en, author_fa, author_en, cover_url, read_minutes,
                          published_at, created_by, updated_by, video_url)
VALUES (sqlc.arg(type), sqlc.arg(slug), sqlc.arg(status),
        (SELECT ac.id FROM app.article_categories ac WHERE ac.slug = sqlc.narg(category_slug)::text),
        (SELECT mm.id FROM market.metals mm WHERE mm.slug = sqlc.narg(metal_slug)::text),
        sqlc.narg(outlook), sqlc.narg(analysis_kind), sqlc.arg(featured), sqlc.arg(title_fa), sqlc.narg(title_en),
        sqlc.arg(summary_fa), sqlc.narg(summary_en), sqlc.arg(keywords_fa), sqlc.narg(keywords_en), sqlc.arg(body_fa), sqlc.narg(body_en),
        sqlc.narg(author_fa), sqlc.narg(author_en), sqlc.narg(cover_url), sqlc.arg(read_minutes),
        CASE WHEN sqlc.arg(status)::text = 'published' THEN coalesce(sqlc.narg(published_at)::timestamptz, now()) ELSE sqlc.narg(published_at)::timestamptz END,
        sqlc.arg(actor), sqlc.arg(actor), sqlc.narg(video_url))
RETURNING id;

-- name: UpdateArticle :one
-- Publishing for the first time stamps published_at (unless one is given, e.g. a scheduled time).
UPDATE app.articles AS a SET
  type = sqlc.arg(type), slug = sqlc.arg(slug), status = sqlc.arg(status),
  category_id = (SELECT ac.id FROM app.article_categories ac WHERE ac.slug = sqlc.narg(category_slug)::text),
  metal_id = (SELECT mm.id FROM market.metals mm WHERE mm.slug = sqlc.narg(metal_slug)::text),
  outlook = sqlc.narg(outlook), analysis_kind = sqlc.narg(analysis_kind), featured = sqlc.arg(featured),
  title_fa = sqlc.arg(title_fa), title_en = sqlc.narg(title_en),
  summary_fa = sqlc.arg(summary_fa), summary_en = sqlc.narg(summary_en),
  keywords_fa = sqlc.arg(keywords_fa), keywords_en = sqlc.narg(keywords_en),
  body_fa = sqlc.arg(body_fa), body_en = sqlc.narg(body_en),
  author_fa = sqlc.narg(author_fa), author_en = sqlc.narg(author_en),
  -- An uploaded picture owns cover_url (set by SetArticleImage), so a form sending an old value can't drop it.
  cover_url = CASE WHEN EXISTS (SELECT 1 FROM app.article_images ai WHERE ai.article_id = a.id) THEN a.cover_url ELSE sqlc.narg(cover_url) END,
  read_minutes = sqlc.arg(read_minutes), video_url = sqlc.narg(video_url),
  published_at = CASE
    WHEN sqlc.narg(published_at)::timestamptz IS NOT NULL THEN sqlc.narg(published_at)::timestamptz
    WHEN sqlc.arg(status)::text = 'published' THEN coalesce(a.published_at, now())
    ELSE a.published_at END,
  updated_by = sqlc.arg(actor)
WHERE a.id = sqlc.arg(id)
RETURNING a.id;

-- name: ListFaqCategories :many
SELECT id, slug, name_fa, name_en, sort FROM app.faq_categories ORDER BY sort, id;

-- name: CreateFaqCategory :one
INSERT INTO app.faq_categories (slug, name_fa, name_en, sort) VALUES ($1, $2, $3, $4)
RETURNING id, slug, name_fa, name_en, sort;

-- name: UpdateFaqCategory :one
UPDATE app.faq_categories SET name_fa = $2, name_en = $3, sort = $4 WHERE slug = $1
RETURNING id, slug, name_fa, name_en, sort;

-- name: ListFaqItems :many
-- Every item in display order; published_only = true for the public site.
SELECT i.id, i.slug, c.slug AS category_slug, i.question_fa, i.question_en, i.answer_fa, i.answer_en,
       i.popular, i.published, i.sort, i.updated_at
FROM app.faq_items i JOIN app.faq_categories c ON c.id = i.category_id
WHERE NOT sqlc.arg(published_only)::boolean OR i.published
ORDER BY c.sort, c.id, i.sort, i.slug;

-- name: CreateFaqItem :one
INSERT INTO app.faq_items (slug, category_id, question_fa, question_en, answer_fa, answer_en, popular, published, sort)
VALUES (sqlc.arg(slug), (SELECT fc.id FROM app.faq_categories fc WHERE fc.slug = sqlc.arg(category_slug)::text),
        sqlc.arg(question_fa), sqlc.narg(question_en), sqlc.arg(answer_fa), sqlc.narg(answer_en),
        sqlc.arg(popular), sqlc.arg(published), sqlc.arg(sort))
RETURNING id;

-- name: UpdateFaqItem :one
UPDATE app.faq_items AS i SET
  category_id = (SELECT fc.id FROM app.faq_categories fc WHERE fc.slug = sqlc.arg(category_slug)::text),
  question_fa = sqlc.arg(question_fa), question_en = sqlc.narg(question_en),
  answer_fa = sqlc.arg(answer_fa), answer_en = sqlc.narg(answer_en),
  popular = sqlc.arg(popular), published = sqlc.arg(published), sort = sqlc.arg(sort)
WHERE i.id = sqlc.arg(id)
RETURNING i.id;

-- name: DeleteFaqItem :execrows
DELETE FROM app.faq_items WHERE id = $1;

-- name: GetPage :one
SELECT slug, title_fa, title_en, body_fa, body_en, published, version, updated_at FROM app.pages WHERE slug = $1;

-- name: ListPages :many
SELECT slug, title_fa, title_en, published, version, updated_at FROM app.pages ORDER BY slug;

-- name: SavePageRevision :exec
-- Keeps the text that is about to be replaced.
INSERT INTO app.page_revisions (slug, version, title_fa, title_en, body_fa, body_en, created_by)
SELECT p.slug, p.version, p.title_fa, p.title_en, p.body_fa, p.body_en, sqlc.arg(actor)::uuid FROM app.pages p WHERE p.slug = sqlc.arg(slug)::text
ON CONFLICT (slug, version) DO NOTHING;

-- name: UpdatePage :one
-- Optimistic lock: no row when someone saved a newer version in between.
UPDATE app.pages SET title_fa = sqlc.arg(title_fa), title_en = sqlc.narg(title_en), body_fa = sqlc.arg(body_fa),
  body_en = sqlc.narg(body_en), published = sqlc.arg(published), version = version + 1, updated_by = sqlc.arg(actor)
WHERE slug = sqlc.arg(slug) AND version = sqlc.arg(expected_version)
RETURNING slug, title_fa, title_en, body_fa, body_en, published, version, updated_at;

-- name: GetSetting :one
SELECT value FROM app.site_settings WHERE key = $1;

-- name: GetSettings :many
SELECT key, value FROM app.site_settings WHERE key = ANY (sqlc.arg(keys)::text[]);

-- name: PutSetting :exec
INSERT INTO app.site_settings (key, value) VALUES ($1, $2)
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- name: ListFlags :many
SELECT key, enabled, updated_at FROM app.feature_flags WHERE key = ANY (sqlc.arg(keys)::text[]) ORDER BY key;

-- name: SetFlag :one
-- Upsert: a flag missing from an environment's seed is created on first switch.
INSERT INTO app.feature_flags (key, enabled) VALUES ($1, $2)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled
RETURNING key, enabled, updated_at;

-- Members' analyses («تحلیل کاربران», migration 00021). The feed shows published posts, plus the caller's own posts
-- that wait for review (migration 00027), marked so on their card.

-- name: ListCommunityPosts :many
SELECT p.id, p.user_id, p.author_name, p.outlook, p.title, p.body, p.created_at, p.status,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en,
       EXISTS (SELECT 1 FROM app.community_post_images i WHERE i.post_id = p.id) AS has_image,
       EXISTS (SELECT 1 FROM app.community_post_reports r WHERE r.post_id = p.id AND r.user_id = sqlc.narg(caller)::uuid) AS reported_by_me,
       COALESCE((SELECT avg(rt.stars) FROM app.ratings rt WHERE rt.target_kind = 'post' AND rt.target_id = p.id), 0)::float8 AS rating_avg,
       (SELECT count(*) FROM app.ratings rt WHERE rt.target_kind = 'post' AND rt.target_id = p.id) AS rating_count,
       (SELECT count(*) FROM app.comments c WHERE c.target_kind = 'post' AND c.target_id = p.id AND c.status = 'published') AS comment_count
FROM app.community_posts p
LEFT JOIN market.metals m ON m.id = p.metal_id
WHERE (p.status = 'published' OR (p.status = 'pending' AND p.user_id = sqlc.narg(caller)::uuid))
  AND (sqlc.narg(metal)::text IS NULL OR m.slug = sqlc.narg(metal)::text)
ORDER BY p.created_at DESC, p.id
LIMIT sqlc.arg(lim) OFFSET sqlc.arg(off);

-- name: CountCommunityPosts :one
SELECT count(*) FROM app.community_posts p
LEFT JOIN market.metals m ON m.id = p.metal_id
WHERE p.status = 'published' AND (sqlc.narg(metal)::text IS NULL OR m.slug = sqlc.narg(metal)::text);

-- name: CountUserCommunityPostsSince :one
-- Deleted posts don't come back here, so the daily limit counts what's left; hidden ones still count.
SELECT count(*) FROM app.community_posts WHERE user_id = $1 AND created_at > $2;

-- name: CreateCommunityPost :one
INSERT INTO app.community_posts (user_id, author_name, metal_id, outlook, title, body)
VALUES (sqlc.arg(user_id), sqlc.arg(author_name),
        (SELECT mm.id FROM market.metals mm WHERE mm.slug = sqlc.narg(metal_slug)::text),
        sqlc.narg(outlook), sqlc.arg(title), sqlc.arg(body))
RETURNING id, created_at;

-- name: GetCommunityPostOwner :one
SELECT user_id, status FROM app.community_posts WHERE id = $1;

-- name: DeleteCommunityPost :execrows
DELETE FROM app.community_posts WHERE id = $1 AND user_id = $2;

-- name: PutCommunityPostImage :exec
INSERT INTO app.community_post_images (post_id, width, height, size_bytes, content)
VALUES ($1, $2, $3, $4, $5)
ON CONFLICT (post_id) DO UPDATE SET width = EXCLUDED.width, height = EXCLUDED.height,
  size_bytes = EXCLUDED.size_bytes, content = EXCLUDED.content;

-- name: GetCommunityPostImage :one
-- Members see published posts' images; staff (any_status) also those waiting for review or hidden; the author their own.
SELECT i.content FROM app.community_post_images i
JOIN app.community_posts p ON p.id = i.post_id
WHERE i.post_id = sqlc.arg(id) AND (p.status = 'published' OR sqlc.arg(any_status)::bool OR p.user_id = sqlc.narg(caller)::uuid);

-- name: AdminListCommunityPosts :many
-- Posts waiting for review first (oldest first), then reported published ones (most reports first), then the rest.
SELECT p.id, p.user_id, p.author_name, p.outlook, p.title, p.body, p.status, p.hidden_at, p.created_at,
       m.slug AS metal_slug, m.name_fa AS metal_fa, m.name_en AS metal_en,
       EXISTS (SELECT 1 FROM app.community_post_images i WHERE i.post_id = p.id) AS has_image,
       (SELECT count(*) FROM app.community_post_reports r WHERE r.post_id = p.id) AS reports
FROM app.community_posts p
LEFT JOIN market.metals m ON m.id = p.metal_id
WHERE (sqlc.narg(status)::text IS NULL OR p.status = sqlc.narg(status)::text)
  AND (NOT sqlc.arg(reported_only)::bool OR EXISTS (SELECT 1 FROM app.community_post_reports r WHERE r.post_id = p.id))
  AND (sqlc.arg(q)::text = '' OR p.title ILIKE '%' || sqlc.arg(q)::text || '%' OR p.author_name ILIKE '%' || sqlc.arg(q)::text || '%')
ORDER BY (p.status = 'pending') DESC,
         CASE WHEN p.status = 'pending' THEN p.created_at END ASC,
         (p.status = 'published' AND EXISTS (SELECT 1 FROM app.community_post_reports r WHERE r.post_id = p.id)) DESC,
         reports DESC, p.created_at DESC
LIMIT 200;

-- name: ReportCommunityPost :exec
INSERT INTO app.community_post_reports (post_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING;

-- name: CountReportedCommunityPosts :one
SELECT count(DISTINCT r.post_id) FROM app.community_post_reports r
JOIN app.community_posts p ON p.id = r.post_id WHERE p.status = 'published';

-- name: SetCommunityPostStatus :execrows
UPDATE app.community_posts SET status = sqlc.arg(status),
  hidden_by = CASE WHEN sqlc.arg(status)::text = 'hidden' THEN sqlc.narg(actor)::uuid END,
  hidden_at = CASE WHEN sqlc.arg(status)::text = 'hidden' THEN now() END,
  reviewed_by = sqlc.narg(actor)::uuid, reviewed_at = now()
WHERE id = sqlc.arg(id);

-- name: CountPendingCommunityPosts :one
SELECT count(*) FROM app.community_posts WHERE status = 'pending';

-- Ratings and comments (migration 00027) on members' analyses ('post') and the team's articles ('article').

-- name: GetArticleForDiscussion :one
SELECT type, status FROM app.articles WHERE id = $1;

-- name: UpsertRating :exec
INSERT INTO app.ratings (target_kind, target_id, user_id, stars) VALUES ($1, $2, $3, $4)
ON CONFLICT (target_kind, target_id, user_id) DO UPDATE SET stars = EXCLUDED.stars, updated_at = now();

-- name: RatingSummary :one
SELECT COALESCE(avg(stars), 0)::float8 AS avg, count(*) AS count,
       COALESCE(max(stars) FILTER (WHERE user_id = sqlc.narg(caller)::uuid), 0)::int AS mine
FROM app.ratings WHERE target_kind = sqlc.arg(target_kind) AND target_id = sqlc.arg(target_id);

-- name: InsertComment :one
INSERT INTO app.comments (target_kind, target_id, user_id, author_name, staff, body, status)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING id, created_at;

-- name: ListComments :many
-- Published comments, plus the caller's own that wait for review; oldest first, like a conversation.
SELECT id, user_id, author_name, staff, body, status, created_at
FROM app.comments
WHERE target_kind = sqlc.arg(target_kind) AND target_id = sqlc.arg(target_id)
  AND (status = 'published' OR (status = 'pending' AND user_id = sqlc.narg(caller)::uuid))
ORDER BY created_at, id
LIMIT 200;

-- name: CountUserCommentsSince :one
SELECT count(*) FROM app.comments WHERE user_id = $1 AND created_at > $2;

-- name: AdminListComments :many
-- For review: waiting ones first (oldest first), then the rest newest first; with the title of what was commented on.
SELECT c.id, c.target_kind, c.target_id, c.author_name, c.staff, c.body, c.status, c.created_at,
       COALESCE(p.title, a.title_fa, '')::text AS target_title, a.slug AS article_slug
FROM app.comments c
LEFT JOIN app.community_posts p ON c.target_kind = 'post' AND p.id = c.target_id
LEFT JOIN app.articles a ON c.target_kind = 'article' AND a.id = c.target_id
WHERE (sqlc.narg(status)::text IS NULL OR c.status = sqlc.narg(status)::text)
ORDER BY (c.status = 'pending') DESC, CASE WHEN c.status = 'pending' THEN c.created_at END ASC, c.created_at DESC
LIMIT 200;

-- name: SetCommentStatus :execrows
UPDATE app.comments SET status = sqlc.arg(status), reviewed_by = sqlc.narg(actor)::uuid, reviewed_at = now()
WHERE id = sqlc.arg(id);

-- name: CountPendingComments :one
SELECT count(*) FROM app.comments WHERE status = 'pending';

-- name: DeleteDiscussion :exec
-- With a deleted post: its ratings and comments go too.
WITH r AS (DELETE FROM app.ratings rt WHERE rt.target_kind = $1 AND rt.target_id = $2)
DELETE FROM app.comments c WHERE c.target_kind = $1 AND c.target_id = $2;

-- name: SetArticleImage :execrows
-- Stores an article's picture and points its cover at the website's image route (?v= changes with each upload, so
-- browsers and caches fetch the new one). 0 rows: no such article.
WITH img AS (
  INSERT INTO app.article_images (article_id, width, height, size_bytes, content)
  SELECT a.id, sqlc.arg(width), sqlc.arg(height), sqlc.arg(size_bytes), sqlc.arg(content) FROM app.articles a WHERE a.id = sqlc.arg(article_id)
  ON CONFLICT (article_id) DO UPDATE SET width = EXCLUDED.width, height = EXCLUDED.height, size_bytes = EXCLUDED.size_bytes,
    content = EXCLUDED.content, updated_at = now()
  RETURNING article_id, updated_at
)
UPDATE app.articles AS a SET cover_url = '/api/articles/' || img.article_id::text || '/image?v=' || floor(extract(epoch FROM img.updated_at))::bigint::text
FROM img WHERE a.id = img.article_id;

-- name: DeleteArticleImage :execrows
WITH gone AS (DELETE FROM app.article_images ai WHERE ai.article_id = $1 RETURNING ai.article_id)
UPDATE app.articles AS a SET cover_url = NULL FROM gone WHERE a.id = gone.article_id;

-- name: GetPublishedArticleImage :one
-- A published article's picture (public: the title, summary and picture are for everyone).
SELECT ai.content FROM app.article_images ai JOIN app.articles a ON a.id = ai.article_id
WHERE ai.article_id = $1 AND a.status = 'published' AND a.published_at <= now();

-- name: GetArticleImage :one
-- Any article's picture (staff preview in the admin).
SELECT content FROM app.article_images WHERE article_id = $1;

-- name: SetArticleVideoFile :one
-- Points an article at its uploaded video (key NULL = none) and returns the key it had, to delete the old file.
WITH old AS (SELECT a.video_key FROM app.articles a WHERE a.id = sqlc.arg(id) FOR UPDATE)
UPDATE app.articles AS a SET video_key = sqlc.narg(video_key), video_bytes = sqlc.narg(video_bytes), video_type = sqlc.narg(video_type)
FROM old WHERE a.id = sqlc.arg(id)
RETURNING old.video_key AS old_key;
