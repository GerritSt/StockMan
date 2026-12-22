---
title: Set up a session in three steps and read the bottle back
status: todo
phase: Build
who: Unclaimed
estimate: 2
order: 3
created: 2026-12-22
from: Gerrit asked for the missing Alpha screens before the phone test on 22 December 2026
branch: feature/team-three-step-setup
story: P2
design: docs/design/brief.md
outcome: Plan the work, choose the cattle and check the bottle before the first animal, so one typing mistake cannot reach the whole list.
contract: Provide the three steps and sessionOrder from the Alpha code design. Keep ActivityBook.start unchanged.
acceptance: Start stays off until the bottle is ticked as compared. A changed bottle clears the tick and a changed camp clears the cattle and bottle. Jobs follow the fixed order whatever was tapped first. The build number is above 2.
depends: 2026-12-22-cattle-list-finish
owns: stockman/lib/src/features/activities/setup.dart stockman/lib/src/features/activities/cattle_register.dart stockman/lib/src/Pages/Activities/activities_page.dart stockman/pubspec.yaml stockman/test/session_setup_test.dart stockman/test/widget_test.dart stockman/test/demo_test.dart stockman/test/activity_register_test.dart
---

Follow the [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) and the [study](../docs/design/mockups/alpha-session.html).

- Step 1 has the camp, the activities as cards that never move, and the vaccine product and batch.
- Step 2 has the cattle with their ear tags.
- Step 3 reads the plan back, with the product and batch in large type and one tick.
- Reuse copies the activities only.
- The activities page and cattle register use the same look.
