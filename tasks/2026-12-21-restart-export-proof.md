---
title: Check the unfinished vaccination in the workbook after a restart
status: done
done: 2026-12-22
phase: Build
who: Unclaimed
estimate: 2
actual: 0.1
order: 3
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

The [code design](../docs/plans/stages/1-alpha/alpha-code-design.md) leaves the journal and workbook unchanged, so this test does not wait for the new screens. Follow the [two snapshot examples](../docs/design/brief.md#known-answers-for-one-rehearsal). Keep the existing four-animal test unchanged.

Proposed companion test. Use text tags 0017 and 17. Save 348.5 kg for 0017, close and reopen. Verify just one weight and no dose. Save 312 kg for 17 and skip its vaccination with reason Needs review. Inspect the first export. Check a numeric weight and an outstanding vaccination, distinct from a reasoned skip for 17. Confirm the Sample dose for 0017 and reopen again. Inspect a second export. Verify one current dose and unchanged weight, row order, identifiers and text batch 007. Do not overwrite the original export.

Run this test alongside the existing export test. If a behaviour fails, report the smallest reproducible issue. Leave any change to production code for a separately scoped decision.

Understanding: alpha-builder-547c2b56. The tester must trust the workbook after closing the app halfway. The code design leaves the journal and workbook alone, so this adds one test and no product code. It must fail if a dose appears by itself, a skip looks like a dose, or a number or tag changes.

Evidence: The new test passes with the existing export test. It uses a real journal file, reopens twice and compares every known cell of both workbooks. 348.5 and 312 are numbers, 0017 and 007 are text. The first workbook stays readable and unchanged. Analysis is clean. No fault was found. Not covered: the save window and opening the file on a phone.

Next: Check A8 on the phone in the test phase.
