---
title: Local Flutter testing on Android
summary: Choose a fast phone review loop and check its limits before field work.
status: draft
share: false
updated: 2026-12-19
---

# Local Android reviews · 19 December 2026

## What makes the review fast?

The shortest useful test is to keep the selected camp and current animal on screen while changing the layout. [Flutter hot reload](https://docs.flutter.dev/tools/hot-reload) rebuilds widgets and retains application state in debug mode. Startup code and initialisers need a restart. Saving is useful only after the change reaches this checkout. [Dart Code launch settings](https://dartcode.org/docs/launch-configuration/) put Flutter tool options in `toolArgs`. Use the [workspace](../../StockMan.code-workspace) to fix the working directory and select a target.

## What should each installation prove?

[Flutter Android flavors](https://docs.flutter.dev/deployment/flavors) support distinct application IDs. Separate IDs protect the normal installation from a sample overwrite. Simulated offline capture can catch accidental Dart HTTP calls. It cannot prove that the phone has no network, that a native plugin behaves offline, or that other devices will receive edits. Keep the [two-device trials](../architecture/sync.md) separate.

The [Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) covers USB authorisation and device discovery. A Windows checkout test can exercise the script without a phone. A successful Android build can verify the installed package name. Neither measures time saved in the kraal.

## Android toolchain

Use JDK 17 with the [Android Gradle plugin 8.7 compatibility table](https://developer.android.com/build/releases/past-releases/agp-8-7-0-release-notes), Gradle 8.10.2 and Kotlin 2.1.0 for this Flutter baseline. The [initial APK inspection](https://github.com/GerritSt/StockMan/actions/runs/50502273372) failed while resolving an icon. Read the application ID directly from the packaged manifest and avoid relying on untracked PNGs or an external colour definition. A simple vector ear tag and solid background keep a clean checkout buildable without that artwork. Production branding and signing remain separate work.

## Next test

Follow the [phone guide](../development/phone.md). Measure time to the first changed screen and the time from weighing four cattle to opening the exported workbook. Reopen a saved session after terminating the process with radios off. Record the phone model and any missing or duplicate rows using invented data only.
