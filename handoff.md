# StockMan handoff · 19 December 2026

**Shape · review pending.** Use [development](https://github.com/GerritSt/StockMan/tree/development) for current work and [compare against main](https://github.com/GerritSt/StockMan/compare/main...development) for review. Branch from development and push focused changes. See [the rules](AGENTS.md). Keep the older `dev` branch, the pinned main baseline and the [preview](docs/design/mockups/README.md) intact. Gerrit controls promotion to main.

## Product direction · 19 December

**Make recording effortless and understanding the herd powerful.** Gerrit confirmed the principle. The [architecture draft](docs/architecture/overview.md) and [herd experiment](tasks/2026-12-19-herd-check.md) now share this branch. The product can find a tag in a loaded camp. The tally is a standalone calculation. Spreadsheet transfer, offline jobs and forecasts remain proposals.

A farm prints Excel lists for weighing and vaccination, then retypes results that evening. See [field research](docs/research/kraal-workflows.md) and [technology research](docs/research/mobile-stack.md). The [workflow task](tasks/2026-12-19-project-workflow.md) records the transition.

## Activities · design trial

Work from `feature/activity-templates` is intended for `development`. Start with the [walkthrough](docs/features/activities.md) and [sample](design-lab/activities/stockman-activities.html). The [task](tasks/2026-12-19-activity-templates.md) links the browser checks. The [design](docs/architecture/activities.md) and [research](docs/research/activity-templates.md) explain how to change templates without changing past records. This trial uses browser storage for invented records only. It leaves the live Flutter client and existing preview untouched.

## What to review next

1. Read [the job and forecast example](docs/product/field-decisions.md). First test separate and combined jobs, change a template and check past results. When the example becomes available, recreate the printed list with invented records. Find out whether the evening update adds a dated column, appends rows or updates a different sheet. Compare total effort for weighing and vaccination before choosing the pilot.
2. Review [application architecture](docs/architecture/overview.md) before [database architecture](docs/architecture/data-model.md). Follow one correction from phone to session totals to forecast. Decide how long a phone may work offline, who may correct a record and whether disconnected workers must share a live tally.
3. Reconcile the [architecture task](tasks/2026-12-18-architecture-review.md), [permission examples](docs/architecture/access.md) and [pilot stories](docs/product/prd.md) after feedback. Keep designs in draft until Gerrit accepts them. Only the [business account decision](docs/adr/0002-business-account.md) is accepted in the decision log.

## Evidence and limits

- The [product client](stockman/lib/src/herd/) uses scoped online queries through the legacy farmer link. Location selection and retry are present. Shared farm membership, offline jobs and forecasts remain proposals. A lost initial registration response still requires reconciliation.
- [Two emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) matched 102 observations using disposable services. [Linux checks](https://github.com/GerritSt/StockMan/actions/runs/50312594457) covered simultaneous reconnects, retries and revocation. [Field build](https://github.com/GerritSt/StockMan/actions/runs/50313133417) used no hosted credentials. See [results](docs/architecture/sync.md). Defer [real phone testing](design-lab/field/README.md) until the workflow is ready.
- Follow the [transition checklist](docs/architecture/transition.md) and [setup guide](CONTRIBUTING.md). Review the legacy schema, file policies and historical Maps configuration privately before any rollout. Never apply the lab SQL to a real backend. No production migration, release or change to the mock-ups was requested.
