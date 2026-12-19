# StockMan handoff · 19 December 2026

**Build · local Activities MVP only.** Use [development](https://github.com/GerritSt/StockMan/tree/development) for current work and [compare against main](https://github.com/GerritSt/StockMan/compare/main...development) for review. Branch from development and push focused changes. See [the rules](AGENTS.md). Keep the older `dev` branch, the pinned main baseline and the [preview](docs/design/mockups/README.md) intact. Gerrit controls promotion to main.

## Product direction · 19 December

**Make recording effortless and understanding the herd powerful.** Gerrit confirmed the principle. The [architecture draft](docs/architecture/overview.md) and [herd experiment](tasks/2026-12-19-herd-check.md) now share this branch. The product can find a tag in a loaded camp. The tally is a standalone calculation. The new Activities workflow uses its own local journal. Shared synchronisation, workbook import and forecasts remain proposals.

A farm prints Excel lists for weighing and vaccination, then retypes results that evening. See [field research](docs/research/kraal-workflows.md) and [technology research](docs/research/mobile-stack.md). The [workflow task](tasks/2026-12-19-project-workflow.md) records the transition.

## Activities · first Flutter build

Gerrit authorised the foundational MVP while page feedback is deferred until the new year. This is a limited build decision. Wider proposals remain drafts. Keep the [separate preview](docs/design/mockups/README.md) intact.

Start with [the phone guide](docs/features/activity-mvp.md), [task](tasks/2026-12-19-activity-mvp.md) and [local architecture](docs/architecture/activities.md). Work originated on `feature/activity-mvp`. The [browser exercise](docs/features/activities.md) is retained for comparison. [Nice-to-haves](docs/plans/nice-to-haves.md) hold scheduled work, AI and later proposals.

Session results are local only. The [cattle register](docs/features/activity-mvp.md#look-up-an-animal) shows them per animal. They remain separate from the legacy online profile and Supabase. Use invented cattle. The [Android sample workflow](https://github.com/GerritSt/StockMan/actions/workflows/activity-sample.yml) builds a separate debug package with no sign-in or server keys. Physical use, native file picker behaviour, real Excel layouts and shared access are unverified.

The [register task](tasks/2026-12-19-activity-register.md) links the test cases. Next, discuss the [first shared weighing](docs/architecture/mvp-review.md) before proposing migrations. Confirm how many phones will write the same list and which history follows a farm transfer.

## Local development

Open [StockMan.code-workspace](StockMan.code-workspace) on development or a feature branch. Start with **StockMan - Demo** on Android. The [phone guide](docs/development/phone.md) covers the launcher, the three profiles, package identities and a restart exercise. [Setup task](tasks/2026-12-19-local-flutter.md) tracks verification. Real-device checks remain open.

## What to review next

1. Read [the job and forecast example](docs/product/field-decisions.md). First test separate and combined jobs, change a template and check past results. When the example becomes available, recreate the printed list with invented records. Find out whether the evening update adds a dated column, appends rows or updates a different sheet. Compare total effort for weighing and vaccination before choosing the pilot.
2. Review [application architecture](docs/architecture/overview.md) before [database architecture](docs/architecture/data-model.md). Follow one correction from phone to session totals to forecast. Decide how long a phone may work offline, who may correct a record and whether disconnected workers must share a live tally.
3. Reconcile the [architecture task](tasks/2026-12-18-architecture-review.md), [permission examples](docs/architecture/access.md) and [pilot stories](docs/product/prd.md) after feedback. Keep broader designs in draft until Gerrit accepts them. The [business account](docs/adr/0002-business-account.md) and [managed cattle scope](docs/adr/0003-managed-cattle.md) are agreed. Keep the [mixed-herd MVP](docs/architecture/mvp-review.md#one-camp-two-owners) to one owner per animal and a manager-prepared report. Defer external logins and percentage splits. No owner filters or manager permissions are implemented yet.

## Evidence and limits

- The [product client](stockman/lib/src/herd/) uses scoped online queries through the legacy farmer link. Location selection and retry are present. Shared farm membership, shared offline work and forecasts remain proposals. A lost initial registration response still requires reconciliation.
- [Two emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) matched 102 observations using disposable services. [Linux checks](https://github.com/GerritSt/StockMan/actions/runs/50312594457) covered simultaneous reconnects, retries and revocation. [Field build](https://github.com/GerritSt/StockMan/actions/runs/50313133417) used no hosted credentials. See [results](docs/architecture/sync.md). Defer [real phone testing](design-lab/field/README.md) until the workflow is ready.
- Follow the [transition checklist](docs/architecture/transition.md) and [setup guide](CONTRIBUTING.md). Review the legacy schema, file policies and historical Maps configuration privately before any rollout. Never apply the lab SQL to a real backend. No production migration, release or change to the mock-ups was requested.
