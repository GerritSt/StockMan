---
title: Read back the exact weight and animal before saving
status: todo
phase: Build
who: Unclaimed
estimate: 3
order: 1
created: 2026-12-21
from: Proposed example for the first complete cattle session
branch: feature/team-weight-confirmation
story: P2
approval: pending
design: docs/features/verification.md
outcome: The operator sees the proposed kg and the full tag together before committing one reading.
contract: Keep ActivityBook.record and its validation, identity and journal format unchanged. A weight never confirms vaccination.
acceptance: Check 0017 versus 17, decimal comma and point, invalid input, repeat tap, failed save and pending vaccination on a narrow phone.
depends: none
owns: stockman/lib/src/features/activities/session_view.dart stockman/test/weight_confirmation_test.dart
---

Proposed design for review. In the existing weight form, show the valid, normalised reading and tag on the save action, for example “Save 348.5 kg for 0017”. Keep editing possible. Do not introduce another modal or move the vaccination action into the same tap position. Show success only after the existing save completes.

Use invented animals. Prove that an invalid value cannot display a stale valid reading. Run the new widget test and existing activity tests. If the current parser cannot be reused, report the contract issue before changing any shared model. No sync, ownership, policy or backend changes.
