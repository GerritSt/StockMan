# Contributing

Branch from current `development`. Use `design/<topic>`, `docs/<topic>`, `feature/<topic>` or `fix/<topic>`, and follow the [branch rules](docs/plans/release-stages.md#branches). Push small commits as work progresses. Automatic checks run on these branches and `development`. Integrate passing designs and documents there straight away, and app code after Gerrit's yes. Review the [difference from main](https://github.com/GerritSt/StockMan/compare/main...development). Open PRs only when asked. Gerrit authorises each promotion to `main`. Preserve the unrelated historical `dev` branch.

File findings in [docs/research](docs/research/README.md) and link them from the affected work. Keep one task per change. Give reviewers the story or issue, test evidence and remaining risks. See [AGENTS.md](AGENTS.md) for ownership and review rules.

## Independent chats

Read [Continue StockMan](docs/development/parallel-agents.md) first. Use `node tools/team.mjs board` to see remote work, `node tools/team.mjs brief` for shared context and `node tools/team.mjs claim worker` to publish a claim for one eligible task. Use a separate checkout for each session. Only run claim for actual authorised work.

Design sessions record the experience, the code design, dependencies and acceptance evidence. One approval at Gate 1 covers the design, code design and task plan. Workers update their task, verify and integrate one change at a time. Fetch development and recheck the combined result after any competing update.

Run `node tools/check-project.mjs` and `node --test tools/team.test.mjs` to check the plans and exercise competing clones on a disposable local remote. For team branches, run `node tools/team.mjs verify` on committed checkpoints and `node tools/team.mjs ready` on the final candidate. Never push unfinished work to development.

## Choose checks by phase

Read [release stages](docs/plans/release-stages.md). Design changes need plan and link checks. Build changes need analysis and focused regression tests for the affected paths. Report the actual commands. Mobile CI runs analysis and two activity smoke tests. Run additional affected tests locally. Access, storage, migrations and sync changes need their relevant isolation and recovery checks immediately.

Full verification runs on `test/**`, version tags, main, pull requests into main and selected high-risk changes including workflow edits. Routine pushes run project checks and select extra jobs by changed path. A skipped job provides no release evidence. In the test phase check the full CI run for the pinned commit, then follow the phone script and record the observed results.

## Mobile development

For Android use the [VS Code workspace and phone guide](docs/development/phone.md). Start with **StockMan - Demo** for a synthetic review.

The baseline uses Flutter 3.32.8 with Dart 3.8.1. Keep the application lockfile tracked. Run these commands from the repository root in a POSIX shell.

```sh
cd stockman
test -e .env || cp .env.example .env
flutter pub get --enforce-lockfile
flutter analyze --no-fatal-infos
flutter test
flutter build bundle --debug
```

PowerShell users can create the example after entering `stockman/` with `if (!(Test-Path .env)) { Copy-Item .env.example .env }`. The example uses a reserved invalid host. Tests require no backend. Analyzer errors and warnings fail the check. Informational lints are reported.

For interactive use set SUPABASE_URL and SUPABASE_ANON_KEY in the local .env for an isolated development project. Set GOOGLE_WEB_CLIENT_ID for Google sign-in, configure the Android OAuth client for the application and signing certificate, then run `flutter run --flavor development` on Android. The Android ID is com.svd.stockman. Mobile settings are packaged with the app. Never put privileged credentials in them. The deployed database schema and policies still need [verification](docs/architecture/data-model.md).

For Maps, provide STOCKMAN_MAPS_ANDROID_KEY to the Gradle process. On iOS set `STOCKMAN_MAPS_IOS_KEY = your-development-value` in the ignored `ios/Flutter/Maps.local.xcconfig` and build with Xcode on macOS. Restrict each key to its intended app and SDK. Without configuration, skip map flows. Check sign-in, map rendering and native permissions on real devices before field use.

The login page uses a generic icon when local artwork is absent. [Branding instructions](stockman/assets/images/README.md). Original launcher artwork and production signing need separate release review. A debug asset bundle does not certify Android or iOS packaging.

## Collaboration hub

From the root with Node 24, run `node tools/check-project.mjs`. In `site/`, run `npm ci`, `npm run build`, then `npm test`. Check that tests actually ran. If Windows reports zero, run the following in that directory.

```sh
node --test --test-isolation=none --no-warnings "test/*.test.mjs"
```

The explicit command works on both platforms. The build regenerates task and shared-doc data. For a local preview follow [site/README.md](site/README.md). Use synthetic answers and check the Work and Documents views. Do not deploy from a development checkout.

## Business and recovery design checks

Follow [the disposable exercises](design-lab/README.md). They require Python 3.10+ and Docker on Linux for the PostgreSQL step. CI runs them separately from Flutter. Never point test scripts at a persistent database. See [the transition checklist](docs/architecture/transition.md) for a separate metadata-only review.

For herd changes start at [HerdWorkspace](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_workspace.dart). Inject a [HerdRepository](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) in tests. The legacy adapter still lists farms for a person. Keep scoped data separate across logins. Run the suite with duplicate tags, a late response, an empty location, a rejected read and a lost save receipt. Do not reuse a user ID as an account ID.

## Review evidence

For UI changes give the exact flow and synthetic repro data. For schema changes provide a reviewable migration, rollback path and an isolation test against a disposable project. Record gaps when a platform or backend is unavailable. Keep private logs and screenshots out of this public repository.
