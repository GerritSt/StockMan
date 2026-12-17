# Handoff — StockMan

_Last written 17 Dec 2026, from the thread "Set up StockMan hub with questionnaire"._

## Where work stopped
- **Business side.** On 17 Dec 2026 Gerrit and Ignus met about the mock-ups. Gerrit wants StockMan to be a business with real value, "not just something to build an app". They started on 8 business questions (customer, how farmers cope today, what it costs them, would they pay, the one job StockMan does better, how to reach farmers, do we want to run it, next step that isn't code). Answers: none saved yet. Read them first from the hub (`/business`, CSV at `/api/forms/business/export.csv`) or from the interim page Gerrit holds (a private Claude artifact, "StockMan business questions"). Ignus is still working on the mock-ups.
- **Hub.** `site/` is the project hub (PR #1). Cloudflare setup (D1 `stockman`, Worker `stockman`, root `site`, `OWNERS` as a dashboard variable, Access) was being done on 17 Dec; check `site/README.md` "Live at" for whether it finished.
- **Code.** The Flutter app is in `stockman/` (Supabase backend since Jan 2026). `main` is stale; the newest work is on `front-end/add-cattle-page`. Built: sign-in, farmer profile, farms and camps, herd list, add/edit cattle, cattle info with pregnancy, calving, weight and treatment logs, branding documents. Placeholders: Activities, Statistics. Clickable preview: https://gerritst.github.io/StockMan/ (`gh-pages`).

## Read first, in this order
1. Gerrit's KB: `projects/stockman/stockman.md` (story, people, status), `agent/factory.md` (Shape → Spec → Build → Review, each agreed by Gerrit), `agent/skills/app-toolkit/app-standard.md` (his standard for every app: local first, realtime, pages side by side that slide and swipe).
2. The business answers (above). They decide who the first user is and what StockMan does first; do not design foundations past what they support.
3. The code on `front-end/add-cattle-page`: `stockman/lib/src/models/` and `providers/` are the current data model in practice.
4. `tasks/` in this repo and the hub's Work page.
5. Labit (`GerritSt/labit-app`) as the reference build of his app standard. Moving those foundations into the general project template is being handled in a separate thread ("Labit foundations into the hub template" in the KB project); check the KB's `agent/skills/project-hub/` and `app-toolkit/` for whether it landed.

## What comes next (open; decide after reading)
These are the foundations that don't depend on the screens. Treat them as starting points, not a fixed plan; drop, merge or reorder them once the business answers and the code are read, and agree the order with Gerrit before building.
- **Stack decision.** The app is Flutter + Supabase; Gerrit's standard (13 Dec 2026) is local first with realtime sync, proven on Labit's web stack (Cloudflare Workers, D1, Durable Objects). Decide: keep Flutter and make it local first (e.g. a local database that syncs to Supabase), or move to the web stack, or a mix. Write it as an ADR.
- **Data model.** Draft from the existing models: farmer, farm, camp, animal (tag, birth, sex, breed mix, mother), weights, treatments, pregnancy and calving, movements between camps, documents; plus what the business answers add (e.g. sales, groups, auction records). Note what's missing for the first job StockMan must do well.
- **Logins and roles.** Who signs in: the farmer, family, farm workers, a vet? What each may see and change; one farm or several per person.
- **Offline first.** Records are taken in the kraal and the veld with no signal or during load-shedding. Write how changes queue and sync, and what happens when two people change the same animal (e.g. append-only logs for weights and treatments, last-write-wins only for profile fields).
- **Architecture note.** `docs/architecture/overview.md` (stack, data model, sync, auth) and `docs/adr/` for each decision, so Ignus's mock-up changes slot in later.
- **Repo housekeeping.** Bring `main` up to date with the newest branch (Gerrit decides), remove the old Firebase `google-services.json`. The repo is public: no emails, keys or private notes in files.

Leave the screens until Ignus's mock-ups are done and the business questions are settled.

## Rules
`AGENTS.md`. One piece of work per session, on a branch with a PR; update `tasks/` and `site/public/hub.json` with the work; rewrite this file at the end of every session.
