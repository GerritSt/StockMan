# StockMan

**Starting from another AI platform?** Read [the shared instructions](AGENTS.md) and [parallel work guide](docs/development/parallel-agents.md). Run `node tools/team.mjs brief` in a current checkout or use the linked Markdown sources. Run `node tools/team.mjs board` for remote progress. Each session can claim an approved task on its own branch.

**Continue StockMan** — Open the [current handoff on development](https://github.com/GerritSt/StockMan/blob/development/handoff.md) or the [handoff in this checkout](handoff.md). The [documentation index](docs/README.md) shows where decisions and designs live.

A phone-first herd register for commercial beef farmers. The aim is to capture work once, where it happens, and use that history for decisions.

**Activities MVP · development.** The Flutter app reads existing cattle online and saves new session results on this device only. Use invented data for review. The server, herd history and other devices do not receive these results. Keep the normal register.

**Development** · Review the [current branch](https://github.com/GerritSt/StockMan/tree/development) and [changes since main](https://github.com/GerritSt/StockMan/compare/main...development). See the [research index](docs/research/README.md) for the published sources, reported farm workflow and technology trials.

**Review together** · [A day in the kraal](docs/product/field-decisions.md) → [Application architecture](docs/architecture/overview.md) → [Database architecture](docs/architecture/data-model.md). The walkthrough uses one example so reviewers can check the numbers across all three.

| Start here | What you can do |
| --- | --- |
| [How the code is laid out](stockman/README.md) · [What has been built](docs/build-log/README.md) | Read the new app's folders in plain words and follow each finished piece. |
| [Activity trial](docs/features/activities.md) · [Downloadable sample](design-lab/activities/stockman-activities.html) | Download the HTML and open it locally. Combine jobs, change a template and review a sample worksheet. |
| [Preview](https://gerritst.github.io/StockMan/) · [Review sheet](docs/design/feedback/field-review.md) | Try the mock-up with synthetic data and report a specific change. |
| [Vision](docs/product/vision.md) · [Business requirements](docs/product/brd.md) · [Pilot stories](docs/product/prd.md) | Understand the customer, proposed trial and pass criteria. |
| [Product experience](docs/plans/product-experience.md) · [Release goals](docs/plans/roadmap.md) · [Alpha design](docs/design/brief.md) · [Tasks](tasks/) · [Handoff](handoff.md) | Find the current work, owners and open decisions. |
| [Contributing](CONTRIBUTING.md) · [Agent instructions](AGENTS.md) · [Vocabulary](CONTEXT.md) | Set up a clean checkout and work together. |
| [Architecture](docs/architecture/overview.md) · [Data](docs/architecture/data-model.md) · [Sync](docs/architecture/sync.md) · [Decisions](docs/adr/README.md) | Trace existing code and check proposed changes. |

## Business account foundation

[The business owns the account](docs/adr/0002-business-account.md). People sign in individually. The Flutter client now asks for a location when several are available, but it still gets farms through the legacy user link. Multi-user enforcement and offline sync are design exercises until a live schema is verified.

| To review | Evidence |
| --- | --- |
| Business access | [Role examples](docs/architecture/access.md) and [PostgreSQL checks](design-lab/postgres/verify.sql) |
| Interrupted field work | [Offline and replay lab](design-lab/README.md) |
| Phone behaviour | [Herd workspace tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/herd_workspace_test.dart) and [registration tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/registration_test.dart) |
| Eventual cutover | [Schema inventory and recovery plan](docs/architecture/transition.md) |

## Repository map

- [stockman/](stockman/) contains the Flutter product and Supabase client. Start in [lib/main.dart](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/main.dart).
- [site/](site/README.md) contains the private project hub. It reads shared docs and tasks from this repository. Source files in Git are public, even when omitted from the hub.
- [design-lab/](design-lab/README.md) contains isolated experiments and the [phone trial](design-lab/field/README.md). No lab dependency is installed in the Flutter product.
- [gh-pages](https://github.com/GerritSt/StockMan/tree/gh-pages) hosts the static prototype. It is separate from both apps.

## First checks

Use Flutter 3.32.8 and Node 24. From the root on a clean checkout run the following commands. The [setup guide](CONTRIBUTING.md) covers environment files, tests and platform configuration.

```sh
node tools/check-project.mjs
cd site
npm ci
npm run build
node --test --test-isolation=none --no-warnings "test/*.test.mjs"
```
