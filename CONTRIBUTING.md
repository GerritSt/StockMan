# Contributing

Branch from current `development`. Use `feature/<topic>`, `fix/<topic>` or `docs/<topic>`. Push small commits as work progresses. Automatic checks run on these branches and `development`. Integrate passing changes there and review the [difference from main](https://github.com/GerritSt/StockMan/compare/main...development). Open PRs only when asked. Gerrit authorises each promotion to `main`. Preserve the unrelated historical `dev` branch.

File findings in [docs/research](docs/research/README.md) and link them from the affected work. Keep one task per change. Give reviewers the story or issue, test evidence and remaining risks. See [AGENTS.md](AGENTS.md) for ownership and review rules.

## Parallel work

Read the [platform-independent guide](docs/development/parallel-agents.md). One coordinator publishes the assignments on development. Workers use separate worktrees or clones. Only the coordinator integrates and updates shared documents. The same rules apply to patches supplied by a tool without Git access.

- `node tools/team.mjs brief` prints the current goal, next demo, handoff, decisions and active assignments. Append a task ID for its story and instructions.
- `node tools/check-project.mjs` validates assignments and document links. `node --test tools/team.test.mjs` exercises two isolated worktrees against a disposable Git repository.
- After fetching and committing, workers run `node tools/team.mjs verify` before a checkpoint push and `node tools/team.mjs ready` before handoff. Include the test results for the actual feature.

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

For herd changes start at [HerdWorkspace](stockman/lib/src/herd/herd_workspace.dart). Inject a [HerdRepository](stockman/lib/src/herd/herd_repository.dart) in tests. The legacy adapter still lists farms for a person. Keep scoped data separate across logins. Run the suite with duplicate tags, a late response, an empty location, a rejected read and a lost save receipt. Do not reuse a user ID as an account ID.

## Review evidence

For UI changes give the exact flow and synthetic repro data. For schema changes provide a reviewable migration, rollback path and an isolation test against a disposable project. Record gaps when a platform or backend is unavailable. Keep private logs and screenshots out of this public repository.
