-- +goose Up
-- A picture for the aluminium sheet guide (owner, 2026-12-20): the site's own 6-month chart of the world aluminium price.
-- The seed file only inserts missing articles, so the article already live gets it here, once: after its first paragraph,
-- and only where the picture is not already in the text. The picture is apps/web/public/articles/aluminum-sheet-types-guide/lme-chart.png.
UPDATE app.articles SET body_fa = regexp_replace(body_fa, '</p>',
  '</p><figure><img src="/articles/aluminum-sheet-types-guide/lme-chart.png" alt="نمودار شش‌ماهه‌ی قیمت جهانی آلومینیوم، از صفحه‌ی نمودار قیمت الان‌فلز" width="924" height="516" loading="lazy"><figcaption>قیمت ورق آلومینیوم از قیمت شمش آلومینیوم تأثیر می‌گیرد. نمودار شش‌ماهه‌ی قیمت جهانی آلومینیوم در الان‌فلز، گرفته‌شده در ۲۹ آذر ۱۴۰۵. منبع: الان‌فلز (LME).</figcaption></figure>')
WHERE slug = 'aluminum-sheet-types-guide' AND body_fa NOT LIKE '%/articles/aluminum-sheet-types-guide/lme-chart.png%' AND body_fa LIKE '%</p>%';

UPDATE app.articles SET body_en = regexp_replace(body_en, '</p>',
  '</p><figure><img src="/articles/aluminum-sheet-types-guide/lme-chart.png" alt="Six-month chart of the world aluminum price, from the Alan Felez price chart page" width="924" height="516" loading="lazy"><figcaption>The price of aluminum sheet is influenced by the aluminum ingot price. Six-month chart of the world aluminum price on Alan Felez, taken on 20 December 2026. Source: Alan Felez (LME).</figcaption></figure>')
WHERE slug = 'aluminum-sheet-types-guide' AND body_en IS NOT NULL AND body_en NOT LIKE '%/articles/aluminum-sheet-types-guide/lme-chart.png%' AND body_en LIKE '%</p>%';

-- +goose Down
UPDATE app.articles SET body_fa = regexp_replace(body_fa, '<figure><img src="/articles/aluminum-sheet-types-guide/lme-chart.png".*?</figure>', '')
WHERE slug = 'aluminum-sheet-types-guide';
UPDATE app.articles SET body_en = regexp_replace(body_en, '<figure><img src="/articles/aluminum-sheet-types-guide/lme-chart.png".*?</figure>', '')
WHERE slug = 'aluminum-sheet-types-guide' AND body_en IS NOT NULL;
