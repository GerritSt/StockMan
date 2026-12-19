---
title: Try StockMan on Android from VS Code
summary: Open the live checkout, run the demo and test a change without downloading another APK.
status: draft
share: false
updated: 2026-12-19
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

| Profile | Android application ID | Data and purpose |
| --- | --- | --- |
| StockMan - Demo | com.svd.stockman.demo | Two sample camps and invented cattle. Start here. |
| StockMan - Offline | com.svd.stockman.offline | Separate practice data. Dart HTTP clients fail immediately. |
| StockMan - Development | com.svd.stockman | Normal app with sign-in. Use only a configured development backend. |

The two additional Development modes are for profiling and release diagnostics. Use debug for hot reload. The original development ID remains in use. Back up existing exports first. Stop on a signing conflict. Do not uninstall a copy with valuable local records. Treat local builds as private since the example or your own client .env is bundled. Use the [isolated sample build](../features/activity-mvp.md) for sharing. Supabase client settings are covered in [Contributing](../../CONTRIBUTING.md).

### Terminal equivalents

Run one at a time from the Flutter package. Add `-d DEVICE_ID` if Flutter lists several targets. Use `r` to reload, `R` to restart and `q` to stop.

```powershell
flutter run --flavor demo -t lib/activity_sample.dart
flutter run --flavor offline -t lib/activity_sample.dart
flutter run --flavor development -t lib/main.dart
```

## Test recovery

In Offline, keep USB attached and turn off mobile data and Wi-Fi. Select Weigh and Vaccinate, choose Ridge, confirm the list and save 348.5 kg for 0017. Leave vaccination outstanding. Pause, close the app completely, then reopen StockMan Offline from the launcher. Find the saved weight exactly once, check the outstanding job and distinguish 0017 from 17. Reopen Demo and confirm that it has no copy of this session. Restore the phone's original network settings. A hot reload alone does not test disk recovery. Native plugins can still use the network unless the device is disconnected. Activities currently stay local in every profile.

## Day to day

For a clean development checkout, rerun the launcher to fetch the latest integrated changes. For work in progress use the workspace directly. From the repository root, branch with `git switch -c feature/short-name` from current development. Save, test, commit the specific files and push the topic branch. Pulling remote changes is a separate step from hot reload. [Review rules](../../AGENTS.md) apply.
