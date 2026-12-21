---
title: Try StockMan on Android from VS Code
summary: Open the live checkout, run the demo and test a change without downloading another APK.
status: draft
share: false
updated: 2026-12-21
---

# Run a phone review

## First run on Windows

Use a Git checkout of `development`. A review snapshot can be missing the new screens. If your parent repository already has a StockMan submodule at `projects/stockman/repo`, copy the two launcher files from [tools/windows](../../tools/windows/) into `projects/stockman` once. Run **Start-StockMan.cmd** there. It checks the submodule, uses a fast-forward update, creates a missing .env from the example, fetches locked packages, lists devices and opens VS Code. Existing work or a different branch stops an update. No commit, pin change, software installation or backend setup is performed.

For an existing checkout on a feature branch, open [StockMan.code-workspace](../../StockMan.code-workspace) directly. To prepare it without changing branches, run the local PowerShell launcher with `-SkipUpdate`. Use `-PrepareOnly` to stop before Flutter. The parent can show the newer checkout as a modified submodule. Keep the recorded revision unstaged. A routine submodule update can switch the project back to the reviewed revision.

For a standalone checkout, run these commands from the project root in PowerShell.

```powershell
Set-Location stockman
if (!(Test-Path .env)) { Copy-Item .env.example .env }
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
code ..\StockMan.code-workspace
```

The project uses Flutter 3.32.8 and JDK 17 in CI. Install the Flutter extension in VS Code. In Android Studio use SDK Manager for missing SDK components. If Flutter flags Android licences, review them with `flutter doctor --android-licenses`. For a Windows symlink error, review Windows Developer Mode settings. If PowerShell blocks scripts, use the manual commands without changing your security policy.

## Choose the phone

Enable Developer options and USB debugging on your Android phone. Unlock it, use a USB data cable and accept the prompt for your own computer. Select the phone in the VS Code status bar. If the phone is missing, run `flutter devices`, try another cable and check the manufacturer's USB driver.

Open Run and Debug, select **StockMan - Demo** and press **F5**. Allow time for the first Gradle build. Once the app is running, save a small change in a Dart widget. Check for the updated screen without losing the current selection. If needed, use the hot reload button. Restart for startup changes. Stop and rebuild for Android configuration changes. [How the loop works](../research/local-flutter.md).

| VS Code launch | Android application ID | Access |
| --- | --- | --- |
| StockMan - Development | com.svd.stockman | Sign in with a configured development backend. The example settings cannot authenticate. |
| StockMan - Demo | com.svd.stockman.demo | Choose a fictional user. All data stays on this phone unless you export a copy. |

Open **StockMan.code-workspace**. Opening its parent folder skips the launch settings and can leave Flutter looking for an unflavoured APK. Stop debugging with **Shift + F5** before switching. Both launches run `lib/main.dart` in debug mode. Development is listed first. VS Code can remember your last choice. The two apps can coexist. If Android reports a signature conflict, stop and back up records before considering removal.

### Development sign-in

If you see **Development needs setup**, stop the app. The example file uses a deliberately invalid host. In the ignored `stockman/.env` file set `SUPABASE_URL` to the development project origin and `SUPABASE_ANON_KEY` to the matching publishable or legacy anonymous client key. Use an active development project with the app schema. Keep secret and service-role keys out of the client. The separate sync experiment has a different schema.

Rebuild with **StockMan - Development** and **F5**. Hot reload does not replace the settings bundled in the APK. A downloaded review APK uses example settings. Use the local build for sign-in.

Choose **Register** and enter an email and password. If prompted, open the confirmation link and return to StockMan to sign in. Otherwise the app opens automatically. StockMan creates the profile only after sign-in. If the connection drops during this step, select **Retry**. Google sign-in is shown only when a web client ID is configured.

### Try the demo

1. Choose **Johan** for full access. Open **Sample Farm / Ridge** and check that 0017 and 17 are distinct. Edit an animal. Try adding a farm and camp from Profile. Use a sample location in place of online maps. Reload the herd list after changing locations.
2. Open Activities. Start Weigh and Vaccinate, select Ridge, confirm your list and save 348.5 kg for 0017. Leave vaccination outstanding. Pause and close the app. Reopen StockMan Demo, choose Johan and check the weight appears once. His history includes sessions from the earlier Activities demo on this installation.
3. Use **Switch user** at the top. **Pieter** can manage camps and cattle. **Thabo** can inspect the herd and record activities. Both see Johan’s herd edits. Each person keeps their own activity history. No one needs a password. These roles are for testing only.
4. Check the demo change log and live cattle counts. These previews cover the local farm register. Weighing and vaccination history remains in Activities. Shared sessions, cloud sync and production permissions are separate work.
5. To start over, return to the chooser, select **Reset demo data** and confirm. Export any results first. Reset covers all three demo users and leaves Development alone.

The isolated [Activities build](../features/activity-mvp.md) is a separate trial. The previous Offline installation, if present, retains its own data. The current Demo works without a connection. Test recovery by closing and reopening it, since hot reload preserves memory.

### Terminal equivalents

From `stockman/`, run one at a time. Add `-d DEVICE_ID` for multiple devices. Use `r` to reload, `R` to restart and `q` to stop. For diagnostics, append `--profile` or `--release` to the Development command.

```powershell
flutter run --flavor development
flutter run --flavor demo
```

## Day to day

For a clean development checkout, rerun the launcher to fetch the latest integrated changes. For work in progress use the workspace directly. From the repository root, branch with `git switch -c feature/short-name` from current development. Save, test, commit the specific files and push the topic branch. Pulling remote changes is a separate step from hot reload. [Review rules](../../AGENTS.md) apply.
