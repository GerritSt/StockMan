---
title: Set up a session in three steps and read the bottle back
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 2
actual: 0.2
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

Understanding: One typing mistake in the batch would reach every animal, so the operator must see it large and compare it with the bottle before anything starts. Only the last step writes. The proof is that Start stays off without the tick, that a changed bottle clears it, and that a second tap on Review goes back and starts nothing.

Evidence: The three steps match the study at 360 pixels and work at 320, 360, 390 and 412 pixels, up to 1.3 times text. Vaccinate tapped before Weigh still gives Weigh first. A changed batch clears the tick, and removing that rule makes a test fail. A changed camp clears the cattle and the bottle. A failed start keeps the plan. Cattle already in an open session are named. The build number is 3. Not covered: a real phone and its keypad.

Next: Test the whole version in a chat that built none of it.
