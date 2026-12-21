---
title: Check the unfinished vaccination in the workbook after a restart
status: todo
phase: Build
who: Unclaimed
estimate: 2
order: 2
created: 2026-12-21
from: Alpha session design review, 21 December 2026
branch: feature/team-restart-export
story: P7
design: docs/design/brief.md
outcome: A farmer can see in the exported sheet which weighed animal still needs its vaccination.
contract: Exercise the existing local journal and workbook format. Preserve the existing sample and CI fixture. No production code edits.
acceptance: Reopen a synthetic journal twice and check the actual worksheet before and after explicitly confirming the second job.
depends: none
owns: stockman/test/restart_export_test.dart
---

**Rewrite before Gate 1.** Written before the [recording screens](../docs/design/brief.md#recording-screens-agreed) and [session changes](../docs/design/brief.md#when-something-goes-wrong-or-changes) were agreed. Cut it again from the settled design and code design.

Follow the [two snapshot examples](../docs/design/brief.md#known-answers-for-one-rehearsal). Keep the existing four-animal test unchanged.

Proposed companion test. Use text tags 0017 and 17. Save 348.5 kg for 0017, close and reopen. Verify just one weight and no dose. Save 312 kg for 17 and skip its vaccination with reason Needs review. Inspect the first export. Check a numeric weight and an outstanding vaccination, distinct from a reasoned skip for 17. Confirm the Sample dose for 0017 and reopen again. Inspect a second export. Verify one current dose and unchanged weight, row order, identifiers and text batch 007. Do not overwrite the original export.

Run this test alongside the existing export test. If a behaviour fails, report the smallest reproducible issue. Leave any change to production code for a separately scoped decision.
