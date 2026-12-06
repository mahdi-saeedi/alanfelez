-- +goose Up
-- Delete the demo articles (slugs «demo-…», author «تحریریه الان‌فلز (نمونه)»; the 15 rows of config/seed/demo/20-articles.yaml) on the
-- environments where they were loaded in test mode (production, owner 2026-12-06: «مقاله‌ها را پاک کن»; LAUNCH §3). Their media rows go with
-- them (article_media has ON DELETE CASCADE). On staging and local the demo seed profile puts them back on the next deploy, which is wanted
-- there (client demos). Real articles never have a slug starting with «demo-».
DELETE FROM app.articles WHERE slug LIKE 'demo-%';

-- +goose Down
-- Nothing: deleted demo rows are illustrative placeholders; staging/local get them again from the demo seed.
SELECT 1;
