---
title: Make the app file for Ignus
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 8
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-app-for-ignus
story: P3
design: docs/design/mockups/2026-12-23-mvp-design/README.md
outcome: One file installs the new app on an Android phone and an update keeps its records.
contract: Open FarmApp in the Demo, fill the farm page with totals and open work, and document how the file is made. Development keeps its app.
acceptance: A test walks through the whole small day with a restart in the middle. The Demo opens without internet or sign-in. A release file builds, and the phone guide says how to install and update it from the same laptop.
depends: 2026-12-23-correct-and-finish
owns: stockman/lib/main.dart stockman/pubspec.yaml stockman/lib/src/app/farm_page.dart stockman/lib/src/demo/demo_app.dart stockman/lib/src/demo/demo_data.dart stockman/test/demo_test.dart stockman/test/farm_day_test.dart docs/development/phone.md
---

**Not approved yet.** Wait for Gerrit's "Build it". Follow the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md) and the [MVP design](../docs/design/mockups/2026-12-23-mvp-design/README.md).

**Failure to prevent.** An update that Android refuses or that removes the records. Remove the old Demo start and its invented data. Keep `demo_tools.dart`, which older pages use.

**Outside this task.** Stores, signing for stores, iPhone and sending the file to anyone.
