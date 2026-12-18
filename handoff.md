# StockMan handoff · 18 December 2026

**Shape · [draft PR 6](https://github.com/GerritSt/StockMan/pull/6)**. Branch `factory/sync-proof` targets `factory/repository-foundations` in [draft PR 5](https://github.com/GerritSt/StockMan/pull/5). Review foundations first. The original app snapshot came from ab5a3fe on top of hub base dcf88b9. Check the PR head and local status before work. Avoid merging the older app branch back over this baseline. Preserve independent tag-colour edits.

## Decisions and evidence

Gerrit agreed [business account ownership](docs/adr/0002-business-account.md). People sign in separately with access to specific farms. [Vision](docs/product/vision.md), [pilot scope](docs/product/prd.md), [role examples](docs/architecture/access.md) and [architecture](docs/architecture/overview.md) remain drafts. Weighing is a test case. Ignus is reviewing the [preview](docs/design/mockups/README.md). Founder answers came directly from Gerrit. Keep private commercial and contact information out of public Git.

| Phase | Where to resume | What is still open |
| --- | --- | --- |
| 1 · Ownership | [Decision and examples](docs/architecture/access.md) | Confirm who can correct records and hand over a business. |
| 2 · Access | [PostgreSQL exercise](design-lab/postgres/verify.sql) | Synthetic roles only. No deployed policies or production identities. |
| 3 · Offline | [Recovery exercise](design-lab/README.md) | Fifty events sent twice yielded 50 receipts and 50 matching records for another reader. This used SQLite and disposable PostgreSQL. No phone sync yet. |
| 4 · Existing client | [Herd module](stockman/lib/src/herd/) | Explicit location choice and retry. Still uses farms.farmer_id. Parent receipt loss needs reconciliation. |
| 5 · Transition | [Inventory and cutover](docs/architecture/transition.md) | Metadata query prepared. No legacy schema changes, deployment or production tests. |
| 6 · Sync proof | [Results](docs/architecture/sync.md) · [lab](design-lab/sync/README.md) | [Two Android emulators](https://github.com/GerritSt/StockMan/actions/runs/50315706822) matched 102 events after offline restarts and both reconnect orders. The [Linux suite](https://github.com/GerritSt/StockMan/actions/runs/50312594457) also passed simultaneous rejoin, replay, revocation and scale. Hosted device sync remains open. |

## Next work

Continue the [sync task](tasks/2026-12-18-sync-proof.md) with the [field procedure](design-lab/field/README.md). The [private-build smoke test](https://github.com/GerritSt/StockMan/actions/runs/50313133417) produced a debug APK without cloud settings. Use the existing isolated development environment, two physical Android phones and separate synthetic sign-ins. Test real signal loss with sync enabled, device power loss and hosted usage. Review the Flutter upgrade separately. Confirm whether two disconnected workers must see a live shared tally. Keep the mockups unchanged.

1. Review the PR, especially the new location selection. Verify the historical Maps keys and replace them where necessary. Check the [CI jobs](.github/workflows/checks.yml) and follow [local verification](CONTRIBUTING.md). Native packages, real credentials and field conditions have not been tested.
2. Identify the authorised development environment. Run the metadata inventory privately and report sanitised gaps. Resolve ownership exceptions before designing a migration. Never apply the lab schema or its actor setting to a real backend.
3. In parallel, use [the field sheet](docs/design/feedback/field-review.md) for the last job a farmer actually performed. Confirm the priority job, correction rights and offline access period. Reconcile [open tasks](tasks/) and get explicit agreement before moving to Spec or Build.

The Windows npm script can find zero tests. Use the explicit Node command in the setup guide. The hub and preview are separate from the product. Do not deploy from this branch.
