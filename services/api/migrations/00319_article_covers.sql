-- +goose Up
-- Covers for the three articles that had none (owner, 2026-12-21: «some have no picture in the list»): the world aluminium chart for the
-- aluminium sheet guide, and the site's own iron price pages (sheet, beam) for the two iron guides. Only where no cover is set yet.
UPDATE app.articles SET cover_url = '/articles/aluminum-sheet-types-guide/cover.png' WHERE slug = 'aluminum-sheet-types-guide' AND cover_url IS NULL;
UPDATE app.articles SET cover_url = '/articles/steel-sheet-hot-cold-galvanized/cover.png' WHERE slug = 'steel-sheet-hot-cold-galvanized' AND cover_url IS NULL;
UPDATE app.articles SET cover_url = '/articles/iron-beam-angle-channel-guide/cover.png' WHERE slug = 'iron-beam-angle-channel-guide' AND cover_url IS NULL;

-- +goose Down
UPDATE app.articles SET cover_url = NULL WHERE cover_url IN ('/articles/aluminum-sheet-types-guide/cover.png', '/articles/steel-sheet-hot-cold-galvanized/cover.png', '/articles/iron-beam-angle-channel-guide/cover.png');
