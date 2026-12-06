-- +goose Up
-- Kind of an analysis: technical (charts, levels) or fundamental (supply, demand, economy). The analysis page lists the technical
-- ones first, then the fundamental ones (owner, 2026-12-06). NULL = not an analysis, or not classified yet (shown with the technical ones).
ALTER TABLE app.articles
  ADD COLUMN analysis_kind text CHECK (analysis_kind IN ('technical', 'fundamental'));

-- The seven analyses of December 2026 (config/seed/reference/67-analyses-dec-2026.yaml), sorted by their content.
UPDATE app.articles SET analysis_kind = 'technical'
 WHERE slug IN ('zinc-technical-lme-dec-2026', 'iron-ore-technical-resistance-93', 'china-steel-technical-rebar-hot-coil',
                'rebar-shfe-technical-fundamental-dec-2026',
                -- the owner's own technical analyses with videos, made in the production admin on 2026-12-06 (absent elsewhere: no-op)
                'zinc-technical-analysis', 'copper-ichimoku-technical-analysis', 'aluminum-technical-analysis');
UPDATE app.articles SET analysis_kind = 'fundamental'
 WHERE slug IN ('zinc-fundamental-china-inventory-drop', 'iron-ore-fundamental-china-steel-demand', 'china-pmi-november-2026-metals-demand');

-- +goose Down
ALTER TABLE app.articles DROP COLUMN analysis_kind;
