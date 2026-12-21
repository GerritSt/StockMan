---
title: Read back the exact weight and animal before saving
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 1
created: 2026-12-21
from: Alpha session design review, 21 December 2026
branch: feature/team-weight-confirmation
story: P2
design: docs/design/brief.md
outcome: Read back the exact kg and full tag before saving once. Stay on the same animal with vaccination outstanding and Next animal available.
contract: Keep ActivityBook.record and its validation, identity and journal format unchanged. A weight never confirms vaccination.
acceptance: Check 0017 versus 17, decimal comma and point, invalid input, repeat tap and failed save. Verify a saved weight stays visible alongside Open vaccination and Next animal on a narrow phone.
depends: none
owns: stockman/lib/src/features/activities/session_view.dart stockman/test/weight_confirmation_test.dart
---

**Rewrite before Gate 1.** Written before the [recording screens](../docs/design/brief.md#recording-screens-agreed) and [session changes](../docs/design/brief.md#when-something-goes-wrong-or-changes) were agreed. Cut it again from the settled design and code design.

**Design decision, 21 December 2026.** Gerrit chose to stay on 0017 after saving, leave vaccination outstanding and offer Next animal. This is a design choice. Implementation remains pending. See [the Alpha walkthrough](../docs/design/brief.md).

Proposed wording for review. In the existing weight form, show the valid, normalised reading and tag on the save action, for example “Save 348.5 kg for 0017”. Keep editing possible. Do not introduce another modal or move the vaccination action into the same tap position. Show success only after the existing save completes.

Use invented animals. Prove that an invalid value cannot display a stale valid reading. Run the new widget test and existing activity tests. If the current parser cannot be reused, report the contract issue before changing any shared model. No sync, ownership, policy or backend changes.

Separate a saved-weight summary from the existing all-jobs-complete state. The summary must not launch the confirmation form automatically. Open vaccination shows product and batch and needs a separate explicit confirmation. Next animal returns to the list without writing a skip or completing a dose. For this two-job flow, show the same choice when reopening an animal with a saved weight and outstanding vaccination. Preserve explicit correction, history, completed and read-only paths. Cover both choices in the widget test. Verify the initial save cannot be replayed by a rapid second tap.
