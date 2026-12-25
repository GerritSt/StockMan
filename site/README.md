# StockMan hub

StockMan's development hub: one private site where Ignus and Gerrit see what the project is about, how far it is, what needs their input, and the shared docs. Cloudflare Workers (free) with a D1 database, behind Cloudflare Access.

Built from the `project-hub` skill in Gerrit's knowledge base (`agent/skills/project-hub/`). **Core files** (everything except the project's own files below) are the same in every project's hub: change them in the skill's template and sync them out (`sync-core.mjs`), never only here.

**This project's own files:** `public/hub.json` (every word on the hub), `public/css/theme.css` (look and fonts), `public/forms/*.json` (questionnaires), `wrangler.jsonc` (names, IDs, sign-in) and this README.

- **One app, pages side by side:** home, each open questionnaire, Documents and Work, drawn in the browser from one stored copy of `/api/state`, updated live. See Architecture.
- **Hub (home page, `/`):** from `public/hub.json` and the live answers. Update `hub.json` whenever a milestone moves; it is what the partner's team sees first.
- **Documents (`/docs`, `/docs/<slug>`):** `scripts/build-docs.mjs` runs before every `wrangler dev` and deploy and renders each file in `../docs/` whose front matter says `share: true` (with `title`, `summary`, `updated`) into `public/content/` (git-ignored). Unshared docs stay private; links to them become plain text.
- **Questionnaires:** one file per questionnaire in `public/forms/<slug>.json`; the link is `/<slug>`.
- **Answers** live in D1 (`responses` table, created and migrated on first use). Others' answers show only after you send yours; owners (`OWNERS`) see them all and can download `/api/forms/<slug>/export.csv`.
- **Work (`/work`):** the project's tasks from `../tasks/*.md` (see Tasks): now, next with estimates, done with the hours each took, progress per phase, and actual against estimate over the tasks he has confirmed. `scripts/build-tasks.mjs` bundles them into the Worker at build time (`src/generated/`, git-ignored). Everyone signed in sees the task list (`WORK_LIST=viewers` limits it to owners and `WORK_VIEWERS`); hours, estimates and tokens go only to owners and `WORK_VIEWERS` (`WORK_NUMBERS=everyone` shows them to all). The server leaves them out of `/api/state`; the browser never gets them.
- **Deploys:** Cloudflare is connected to this repo with root directory `site/`, so a push to `main` that touches `site/` deploys.
- **Live at:** https://stockman.gerritpstemmet.workers.dev/ (Worker builds from `main`, root `site`; preview-branch builds off). **Worker:** stockman. **D1:** stockman. **OWNERS:** set as a variable in the Worker's dashboard (this repo is public). **Sign-in:** Cloudflare Access (one-time PIN by email); policy "Cloudflare account" for Gerrit, add a "StockMan team" policy with Ignus's email.

Run locally: `npm install`, `npx wrangler dev --var ACCESS_AUD: --var ACCESS_TEAM:`, open http://localhost:8787/. Tests: `npm test`.

## Sign-in
(Fill in once set up: Access team domain, the policies and who they let in, and how to add someone.)

## Architecture
The site is plain files plus one Worker; no front-end framework or bundler. It follows Gerrit's app standard (KB `agent/skills/app-toolkit/app-standard.md`): **local first, realtime, pages side by side**. The server decides what each person may see; the browser keeps a copy and draws everything from it.

```
src/worker.js          entry: sign-in check, then routes (the API list is at the top); exports the Live object
src/lib/access.js      Cloudflare Access token check; viewer = {email, owner}; OWNERS in wrangler.jsonc
src/lib/content.js     reads hub.json, forms/<slug>.json and content/index.json from the static files
src/lib/responses.js   the D1 table: schema, migration, list (one query for all forms), save (keeps `sent`)
src/lib/live.js        the Live Durable Object: holds every open page's WebSocket and passes on "changed" notes
src/hub/state.js       pure: the hub as one person sees it (attention, latest, stage). Tested directly
src/work/tasks.js      pure: parses a task file and builds the Work page per person (now, next, done, totals). Tested directly
src/routes/            state.js (/api/state), responses.js (answers, CSV, who may see what), pages.js (every page path → the app)
public/index.html      the one page: header, nav and the deck; loads js/app.js
public/js/store.js     the browser's copy: last /api/state plus your unsent drafts, kept in localStorage
public/js/sync.js      pull (/api/state), outbox (changes saved locally, sent and retried), live (WebSocket /api/live)
public/js/deck.js      pages side by side: slide on click, swipe on touch, nav underline follows, address bar and Back
public/js/views/       home.js, questions.js, docs.js, work.js: each draws its part of the store and redraws only what changed
public/js/components/  one file per part of the home page; each returns HTML and hides itself when empty
public/css/            base.css (layout), questions.css, theme.css (the project's look and fonts, loaded last), app.css (the frame and the deck)
public/hub.json        the hub's words and plan: hero, about, stages, next, updates, people, forms, attention
test/                  `npm test`: sign-in, answers, state, live notes, hub state, page routes (D1 on Node's SQLite)
```

**How data flows.** The first visit asks `/api/state` once: the hub as this person sees it, every shared doc with its body, and each questionnaire with the answers they may see (one database query). The browser keeps it, so every later visit draws at once from that copy, also offline. What a person does goes into the copy first (`store.setDraft`) and into the outbox (`sync.send`), which sends it shortly after and retries until the server has it; unsent drafts win over the server's copy. When anyone saves, the Worker tells the Live object, which sends every open page a note with no data in it; each page then asks `/api/state` again, so the server keeps deciding who sees what. Pages also pull again when the tab is shown, when the connection comes back, and when the live connection reconnects (a deploy restarts it).

**How pages react.** `/api/state` works out, per person, what to show: an attention item disappears once that person has done it (sent their answers), owners get a "new answers to read" item instead, and closed forms never ask. Sections with nothing to show are left out and the rest are numbered in order. The questionnaire shows a thank-you once you have sent, and others' answers only then (owners always).

**Moving between pages.** All pages are drawn once and sit side by side in the deck (CSS scroll snap). A nav click or link slides the deck; on a phone or trackpad you swipe. Each page keeps its own scroll, the address bar follows the page in view, and Back slides back. Opening a doc slides it in within Documents.

**Attention items** (`hub.json` → `attention`):
- `{"kind": "form", "form": "<slug>", "title", "text", "button"}`: team members see it until they send; owners see new sent answers until `"reviewed": "<ISO time>"` is set on the item, after the owner folds them in.
- `{"kind": "note", "title", "text", "link"?, "button"?, "for"?: [emails], "until"?: "YYYY-MM-DD"}`: a manual item for some people or everyone, until a date.

**Rules.** Values from the database are user input: render them through `esc()`. Keep who-sees-what in the Worker (`src/hub/state.js`, `rowsFor`) and test it; views only draw the store, and every change goes through the store and the outbox, never straight to `fetch`. Use ids only with the page's prefix (every page is in the document at once). Run `npm test` and check pages with `npx wrangler dev --var ACCESS_AUD: --var ACCESS_TEAM:` (no sign-in locally) at phone and laptop size before pushing.

## Tasks
Every piece of work on the project is a task: one file in the repo's `tasks/`, named `YYYY-MM-DD-<slug>.md`, plain text with a small header (the same shape as the Agent system's task files). The hub's Work page reads them.
```
---
title: Write the business and product requirements (BRD, PRD)
status: todo            # todo | in_progress | blocked | done | dropped
phase: Vision           # a stage name from site/public/hub.json
who: Claude, reviewed by Gerrit
estimate: 6             # hours: always, also on done tasks; set when written, not changed once work starts
actual: 5.5             # hours it really took (so far), start to finish; a done task must have it; `spent` is read the same
time: measured          # how the actual was found: measured | estimated
review: 0.5             # hours the owner spent reading, trying, deciding and on steps only the owner can do, on top of the actual; leave out when none
confirmed: yes          # only when Gerrit has confirmed or given the actual
tokens: 1.2M            # AI tokens, when known (optional)
due: 2026-12-20         # optional
order: 1                # optional: its place within the phase on Next (lower first)
created: 2026-12-13
done: 2026-12-20        # when status becomes done
from: thread "<the thread or chat that made it>"
---
What is wanted, in plain words. Notes below.
```
- Any agent (a thread, the coordinator, a build worker) writes the task when work is agreed or starts, with an estimate, and updates `status` and `actual` in the same commit as the work. Next steps it proposes are written as `todo`.
- Every task has an estimate, the agent's best guess, set before the work. **No task is `done` without `actual`, the hours it really took** (Gerrit, 25 Dec 2026: "Everything I do should be documented in time wise"). The estimate never stands in for it. `npm test` fails on a done task without one, and the Work page shows "time missing".
- **The session that does the work measures it.** Run `date` when you start and when you finish, and write the start in the task so it survives a restart. Leave out the time you waited for Gerrit or stood still at a usage limit. Several tasks in one sitting share its time, so the total stays true. Two sessions working at once each count their own. Write `time: measured`. When nobody timed it, work it out from messages and commits and write `time: estimated`.
- Only Gerrit confirms: when he says it is right or gives the real time, set `actual` and `confirmed: yes`. Work without a task gets one, also a design round, a question that took real work, or something Gerrit did himself. Never change an estimate after the work starts: estimate against actual (over confirmed tasks only) is how estimating improves (Gerrit, 13 Dec 2026: for every project, whatever its type).
- `review` keeps the owner's time apart from the work, so the Work page can show both: from the message that something is ready to his answer, at most 30 minutes a round, because he may have been away. It stays out of estimate against actual.
- A task is `done` when the work is in `main` or Gerrit says so; `dropped` when he drops it.

## hub.json
Every word on the hub; nothing in the code names a project. Sections with nothing to show are left out.
- `project`: `name`, `mark` (a letter; the theme may draw a logo over it), `tagline`, `owner` (who answers go to), `footer`, `docsIntro`.
- `hero`: `kicker`, `heading`, `text`. `sections`: `about`, `plan`, `attention`, each `{title, sub, jump}`; `plan.note` is the line above the phases.
- `about` (optional): `quote`, `text`, `funnelTitle`, `funnel` [steps], `stats` (a list of figure and label pairs), `source`. `purpose` (optional): `heading`, `intro`, `goal`, `measure`, `note`.
- `stages`: `{name, when, detail, items, status}` with status `done`, `now`, `next` or `later`; exactly one `now`. `next`: steps in order. `updates`: `{date, text}`, newest first, the date as YYYY-MM-DD. `people`: `{name, role}`.
- `forms`: `{slug, title, summary}` for each open questionnaire. `attention`: see above. Set `updated` to today on every change.
