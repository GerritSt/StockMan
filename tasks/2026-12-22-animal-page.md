---
title: Show an animal's jobs and keep the dose in its own step
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 2
actual: 0.2
review: 0.2
order: 1
created: 2026-12-22
from: Gerrit chose the animal page first on 22 December 2026
branch: feature/team-animal-page
story: P2
design: docs/design/brief.md
outcome: Pick an animal, see its jobs and save each one without ever recording a dose by accident.
contract: Provide AnimalPage from the Alpha code design. Keep ActivityBook, the journal and the workbook unchanged.
acceptance: Two taps at the Save position and two at Open vaccination record no dose at 320, 360, 390 and 412 pixels, also with text enlarged 1.3 times. Drafts, skips, corrections, Back, failed saves and read-only results behave as described.
depends: none
owns: stockman/lib/src/features/activities/animal_page.dart stockman/lib/src/features/activities/session_view.dart stockman/test/animal_page_test.dart stockman/test/widget_test.dart
---

Follow the [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) and the [agreed screens](../docs/design/brief.md#recording-screens-agreed).

**Failure to repair.** Saving a weight opens the vaccination form with Confirm in almost the same place. A second tap at that point records a dose. Start with a test that shows this, using the Roboto font so that text wraps as on a phone.

- Picking an animal shows its jobs in session order. Weighing, choices, notes and custom confirmations are open, each with its own Save. Selecting records nothing.
- Vaccination stays closed. **Open vaccination** shows the product, batch and tag. **Confirm 1 dose for 0017** is a separate tap below them.
- After a save the job stays in its place with the result, a green tick, Weighed or Vaccinated, **Saved on this device** and the time.
- A skip needs a reason and shows an amber dash. The button says **Record skip for 17**.
- **Next animal** is always available. It writes nothing.
- A typed value stays while another job is saved and never reaches the next animal. Back and Next animal ask first when something is unsaved.
- A failed save keeps the entry and the present message.

Keep corrections with their reason, entry history, animal history and read-only results. The existing [phone test](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/widget_test.dart) expects the jump to vaccination. Update those steps and keep its other checks.

**Outside this task.** The kg on the Save button, the cattle list, setup, Home, editing a session and any change to saved records.

Understanding: alpha-builder-77a474b0. The recorder must see what is open for 0017 and never create a dose by tapping twice. This is the new `animal_page.dart` in the code design. The book, journal and workbook stay as they are. The proof is a repeated tap at the same point of the screen, with real letter widths.

Evidence: Before the change, two taps on Save weight recorded a dose at all four widths. The new tests repeat each tap three more times on Save, Open vaccination and Confirm at 320, 360, 390 and 412 pixels, normal and 1.3 times text, and find one weight and one deliberate dose. They also cover the keypad closing on a scrolled page, drafts, leaving, a failed save, a skip, a correction and a finished session. Removing the fixed card height, the kept scroll range or the closing of an open dose makes a test fail. Analysis is clean. Not covered: a real phone, its keypad and gloves.

Any save closes an opened vaccination that is not confirmed. The dose then needs both taps again.

Next: Show the exact weight on Save.
