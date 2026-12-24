---
title: Make the app file for Ignus
status: done
done: 2026-12-24
actual: 1.6
phase: Build
who: Unclaimed
estimate: 4
order: 18
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-app-for-ignus
story: P3
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: One file installs the new app on an Android phone and an update keeps its records.
contract: Finish the farm and work pages, walk through the whole day in a test, and document how the file is made.
acceptance: A test walks through the whole small day with a restart in the middle, and a second one with a farmer and a worker on two phones. After signing in once, the app opens without internet. A release file builds, and the phone guide says how to install and update it from the same laptop.
depends: 2026-12-23-herd-and-animal 2026-12-24-two-phones-one-herd 2026-12-24-profiles-and-joining 2026-12-24-take-over
owns: stockman/pubspec.yaml stockman/android/app/build.gradle stockman/android/app/src/main/AndroidManifest.xml stockman/lib/main.dart stockman/lib/screens/app.dart stockman/lib/screens/look/plain_page.dart stockman/lib/screens/start/start_page.dart stockman/lib/screens/farm/farm_page.dart stockman/lib/screens/work/work_page.dart stockman/test/farm_day_test.dart stockman/test/two_phones_day_test.dart stockman/test/screens/every_page_test.dart docs/development/phone.md docs/build-log/app-for-ignus.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Herd and animal](2026-12-23-herd-and-animal.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md). It is the last one. Nothing runs beside it.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "The farm page", "The first minutes". That page wins over older design rounds. What it marks as later stays out.

**What you get.** Everything the other tasks built.

**Build.**

- The farm page with totals for each group and open sessions. The three small jobs for the sample farm under **Needs attention** on Work, which tick themselves off.
- Switch off Android's automatic copy.
- The next build number in pubspec.yaml.
- A test of every page for farmer, foreman and worker.
- If Gerrit decides that sharing waits, hide **People** and **Join a farm** with one switch.
- A release build, with its commands and file name in the phone guide. The address and public key are given while building. Never put `.env` in the file.
- Pictures of every page beside the design, in the build log.

**Fixed.** An update from the same laptop installs over the old file and keeps the records.

**You decide.** How the tests walk through the day. Write down in the build log what you chose and why.

**Failure to prevent.** An update that Android refuses or that removes the records.

**Outside this task.** Stores, store signing, iPhone and sending the file to anyone.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/app-for-ignus.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: release-lead-9159ec85. This is the last piece of the version for Ignus. It has to show that all the others work together: one small day from a new account to the Excel file, with the app closed halfway and without signal, and the same with two people on two phones. It finishes the farm page and opens every page as farmer, foreman and worker. The failure to prevent is an update that a phone refuses or that removes the records. The stores, the iPhone and sending the file to anyone are not part of it.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 703 tests pass and 1 is skipped as before. `farm_day_test.dart`, `two_phones_day_test.dart` and `every_page_test.dart` hold the acceptance. The file for testers and the phone guide came in with [Get StockMan ready for more testers](2026-12-24-tester-files.md): one key, and the date and time as the number. GitHub builds the Android app on the build branch. No file with the real key was made and nothing was tried on a phone, because both need Gerrit.

Next: the fixed test copy, the fifteen checks on 2 January, and Gerrit's answer on a first weight above 1500 kg. See [What Gerrit does before 4 January](../docs/plans/stages/2-field-mvp/before-4-january.md).
