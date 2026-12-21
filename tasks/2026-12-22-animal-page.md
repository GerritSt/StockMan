---
title: Show an animal's jobs and keep the dose in its own step
status: todo
phase: Build
who: Unclaimed
estimate: 2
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

Keep corrections with their reason, entry history, animal history and read-only results. The existing [phone test](../stockman/test/widget_test.dart) expects the jump to vaccination. Update those steps and keep its other checks.

**Outside this task.** The kg on the Save button, the cattle list, setup, Home, editing a session and any change to saved records.
