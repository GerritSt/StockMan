# StockMan handoff · 17 December 2026

**Stage · Shape.** Review branch `factory/repository-foundations` targets `main`. It imports the Flutter tree from `front-end/add-cattle-page` at ab5a3fe onto the hub base at dcf88b9 with local configuration and test changes. Treat it as a snapshot. Do not merge the older product branch over it. Check current refs before starting new work.

## What changed

The founders want phone-first management for commercial beef farmers. Daily capture feeds the herd register and later decisions. The first answers came directly from Gerrit. Hub submissions, farmer demand and pricing remain unverified. Read [vision](docs/product/vision.md), [pilot stories](docs/product/prd.md) and [architecture](docs/architecture/overview.md). Public Git must stay free of private business details.

Ignus is reviewing the [preview](docs/design/mockups/README.md). Use the [review sheet](docs/design/feedback/field-review.md). The [task list](tasks/) records live ownership. The [roadmap](docs/plans/roadmap.md) and [ADR](docs/adr/0001-field-client.md) are drafts. Weighing is a candidate, not an agreed build.

## Next session

1. Gerrit reviews the baseline and historical native Maps settings. Test a fresh checkout using [CONTRIBUTING.md](CONTRIBUTING.md). Do not bring credentials forward.
2. While Ignus reviews, compare an authorised schema-only export against the [client inventory](docs/architecture/data-model.md). No database changes. Choose a first trial from farmer evidence.
3. Reconcile open decisions with Gerrit before starting Spec or Build. Preserve unrelated local edits and update this handoff last.

## Evidence and limits

The Flutter kernel compiled against cached dependencies. Three model tests and an Activities widget smoke test passed in the Flutter test engine. All 20 hub tests passed using the explicit Node command. The Windows npm test script found zero tests. The local offline npm cache lacked build dependencies. Re-run checks on the PR. No live Supabase audit, native release build, production deploy or field trial has taken place.
