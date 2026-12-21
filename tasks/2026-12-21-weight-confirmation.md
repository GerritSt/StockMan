---
title: Record on one animal page without an accidental dose
status: todo
phase: Build
who: Unclaimed
estimate: 2
order: 1
created: 2026-12-21
from: Alpha session design review, 21 December 2026
branch: feature/team-weight-confirmation
story: P2
approval: pending
design: docs/design/brief.md
outcome: See the jobs of the chosen animal, save the exact kg and tag once and stay there. A dose needs its own step.
contract: Keep ActivityBook.record and its validation, identity and journal format unchanged. A weight never confirms vaccination.
acceptance: Repeat the tap at the Save position at 320, 360, 390 and 412 pixels and find one weight and no dose. Check 0017 versus 17, comma and point, invalid input, a failed save, an unsaved entry on Back and reopening an animal with one open job.
depends: none
owns: stockman/lib/src/features/activities/session_view.dart stockman/test/weight_confirmation_test.dart stockman/test/widget_test.dart
---

Proposal only. Revised on 22 December 2026 to follow the screens Gerrit agreed after this task was written. See the [build list](../docs/plans/stages/1-alpha/build-list.md) and the [design](../docs/design/brief.md#recording-screens-agreed).

**Failure to repair.** Saving a weight opens the vaccination form with Confirm in almost the same place. A second tap at that point records a dose. Start with a regression test that shows this.

**Animal page.**

- Picking an animal shows its jobs in session order. Weighing, choices, notes and custom confirmations are open, each with its own Save. Selecting records nothing.
- Vaccination stays closed. **Open vaccination** shows the product, batch and tag. **Confirm 1 dose for 0017** is a separate tap, away from the last Save position.
- A valid weight changes the button to **Save 348.5 kg for 0017**. Blank, zero or invalid input removes the reading and disables Save. Reuse the existing parser.
- After a save, keep the job in its place with the result, a green tick, the word Weighed or Vaccinated, **Saved on this device** and the time. The next Save must not slide under the finger.
- A skip shows an amber dash with its reason. The button says **Record skip for 17**.
- Offer **Next animal** throughout. It returns to the list and writes nothing.
- A typed value stays while another job is saved. It never reaches the next animal. Back and Next animal ask first when an entry is unsaved.
- When a save fails, keep the entry and say **Not saved** beside the button. Keep the instruction to reopen and check when the outcome is uncertain.

Keep the correction with its reason, entry history, animal history and read-only results. The existing [phone test](../stockman/test/widget_test.dart) expects the old button and the automatic jump to vaccination. Update those steps and keep the rest of its checks.

**Outside this task.** The cattle list, setup, bottle check, fixed activity order, Home, editing a session and any change to saved records. Use invented animals. Check the keypad on the phone during testing.
