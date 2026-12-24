---
title: Make the app file for Ignus
status: todo
phase: Build
who: Unclaimed
estimate: 5
order: 14
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-app-for-ignus
story: P3
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: One file installs the new app on an Android phone and an update keeps its records.
contract: Open the new app in the Demo behind the account, finish the farm and work pages, and document how the file is made. Development keeps its app.
acceptance: A test walks through the whole small day with a restart in the middle, and a second one with a farmer and a worker on two phones. After signing in once, the Demo opens without internet. A release file builds, and the phone guide says how to install and update it from the same laptop.
depends: 2026-12-23-sign-in-and-people 2026-12-23-correct-and-finish 2026-12-24-share-between-phones 2026-12-24-profiles-and-joining 2026-12-24-two-phones-one-herd
owns: stockman/lib/main.dart stockman/pubspec.yaml stockman/android/app/src/demo/AndroidManifest.xml stockman/lib/src/app/farm_app.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/work_page.dart stockman/lib/src/demo/demo_app.dart stockman/lib/src/demo/demo_data.dart stockman/test/demo_test.dart stockman/test/farm_day_test.dart docs/development/phone.md
---

**Ready, but waiting for Gerrit's "Build it".** Until then nobody claims it.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The farm page", "The first minutes". That page wins over older design rounds. What it marks as later stays out.

**Build.**

- Start the Demo in the new app. It reads the address and public key the same way as Development, and shows a clear page when they are missing.
- Remove the old Demo start and its data. Keep `demo_tools.dart`, which older pages import.
- The farm page with totals per group and open sessions. The three small jobs for the sample farm under **Needs attention** on Work, which tick themselves off.
- Switch off Android's automatic copy for the Demo.
- The next build number in pubspec.yaml.
- A release build of the Demo flavour, with its commands and file name in the phone guide.

**Failure to prevent.** An update that Android refuses or that removes the records.

**Outside this task.** Stores, store signing, iPhone and sending the file to anyone.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
