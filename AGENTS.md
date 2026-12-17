# Agent rules — StockMan

- Start with `handoff.md`: where work stopped and what to read first.
- Business side (people, story, status) lives in Gerrit's KB at `projects/stockman/stockman.md`; the process is the KB's `agent/factory.md` (Shape → Spec → Build → Review, each agreed by Gerrit).
- `site/` is the project hub, built from the KB skill `agent/skills/project-hub/`. Read `site/README.md` before changing it; only `public/hub.json`, `public/css/theme.css`, `public/forms/`, `wrangler.jsonc` and the README are StockMan's own. When a milestone moves, update `site/public/hub.json` in the same change. Run `npm test` in `site/` before pushing.
- This repo is public: no emails, prices or private notes in committed files.
- Every piece of work is a task in `tasks/` (format and rules in `site/README.md`, Tasks): estimate when it starts, `status` and `actual` updated with the work, `confirmed: yes` only on Gerrit's word.
- Never merge, deploy to production, spend money or contact anyone on the project.
