# StockMan handoff · 19 December 2026

**Shape · review pending.** [PR 5](https://github.com/GerritSt/StockMan/pull/5) and [PR 6](https://github.com/GerritSt/StockMan/pull/6) are merged into [main at a320b07](https://github.com/GerritSt/StockMan/commit/a320b07c0e0eeafffdd096f5b97b237e6d5cdf2d). Start future code work from current main. The proposed next design is on `factory/architecture-review`. Keep the [preview](docs/design/mockups/README.md) stable for Ignus. Preserve other work and check branch status before editing.

## Product direction · 19 December

**Make recording effortless and understanding the herd powerful.** Gerrit confirmed the principle. [Draft 8](https://github.com/GerritSt/StockMan/pull/8) on `factory/herd-check` separately tests tag lookup in a loaded camp and an isolated tally. See the [research and trial](https://github.com/GerritSt/StockMan/blob/factory/herd-check/docs/product/kraal-workflows.md). No new capture, sync or forecast path is live. The first question for the recorder is whether they have a list of individual tags, just a count or neither.

## What to review next

1. Read [the job and forecast example](docs/product/field-decisions.md). Choose weighing, moving or another first job based on actual farm practice. Check whether the missing list and a target date would change a decision.
2. Review [application architecture](docs/architecture/overview.md) before [database architecture](docs/architecture/data-model.md). Follow one correction from phone to session totals to forecast. Decide how long a phone may work offline, who may correct a record and whether disconnected workers must share a live tally.
3. Reconcile the [architecture task](tasks/2026-12-18-architecture-review.md), [permission examples](docs/architecture/access.md) and [pilot stories](docs/product/prd.md) after feedback. Keep designs in draft until Gerrit accepts them. Only the [business account decision](docs/adr/0002-business-account.md) is accepted in the decision log.

## Evidence and limits

- The [product client](stockman/lib/src/herd/) uses scoped online queries through the legacy farmer link. Location selection and retry are present. Shared farm membership, offline jobs and forecasts remain proposals. A lost initial registration response still requires reconciliation.
- [Two emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) matched 102 observations using disposable services. [Linux checks](https://github.com/GerritSt/StockMan/actions/runs/50312594457) covered simultaneous reconnects, retries and revocation. [Field build](https://github.com/GerritSt/StockMan/actions/runs/50313133417) used no hosted credentials. See [results](docs/architecture/sync.md). Defer [real phone testing](design-lab/field/README.md) until the workflow is ready.
- Follow the [transition checklist](docs/architecture/transition.md) and [setup guide](CONTRIBUTING.md). Review the legacy schema, file policies and historical Maps configuration privately before any rollout. Never apply the lab SQL to a real backend. No production migration, release or change to the mock-ups was requested.
