-- +goose Up
-- Links from the brass scrap guide to two related guides (daily SEO check 2026-12-27, owner's yes): the article linked to no
-- other. Added once, at its end, only where the text does not have the link yet. A fresh database gets it from the seed file.
UPDATE app.articles SET body_fa = body_fa || '<p>مطالب مرتبط: <a href="/articles/copper-brass-bronze-difference">فرق مس، برنج و برنز چیست؟</a> و <a href="/articles/how-scrap-price-is-calculated">قیمت ضایعات فلزی چطور حساب می‌شود؟</a></p>'
WHERE slug = 'brass-scrap-types' AND body_fa NOT LIKE '%/articles/copper-brass-bronze-difference%';

UPDATE app.articles SET body_en = body_en || '<p>Related: <a href="/en/articles/copper-brass-bronze-difference">The difference between copper, brass and bronze</a> and <a href="/en/articles/how-scrap-price-is-calculated">How the price of metal scrap is worked out</a>.</p>'
WHERE slug = 'brass-scrap-types' AND body_en IS NOT NULL AND body_en NOT LIKE '%/articles/copper-brass-bronze-difference%';

-- +goose Down
UPDATE app.articles SET body_fa = replace(body_fa, '<p>مطالب مرتبط: <a href="/articles/copper-brass-bronze-difference">فرق مس، برنج و برنز چیست؟</a> و <a href="/articles/how-scrap-price-is-calculated">قیمت ضایعات فلزی چطور حساب می‌شود؟</a></p>', '') WHERE slug = 'brass-scrap-types';
UPDATE app.articles SET body_en = replace(body_en, '<p>Related: <a href="/en/articles/copper-brass-bronze-difference">The difference between copper, brass and bronze</a> and <a href="/en/articles/how-scrap-price-is-calculated">How the price of metal scrap is worked out</a>.</p>', '') WHERE slug = 'brass-scrap-types' AND body_en IS NOT NULL;
