---
title: Stage 1 · What Alpha is
summary: Gerrit and Ignus finish one cattle session on one phone with invented cattle.
status: draft
share: true
updated: 2026-12-22
---

# Stage 1 · Alpha v1.0.0

**Can Gerrit and Ignus finish the job on one phone?** Alpha proves one complete cattle session, from a confirmed list to a checked workbook, with no signal and invented cattle.

**Agreed on 21 December 2026.** The audience, the core job and what stays outside. **Still open.** Whether the eight checks still fit the agreed screens, the code design and the task plan. Alpha is in its design phase.

## Who it is for

Gerrit and Ignus, as internal testers. No farmer uses Alpha.

## What it should do

| The tester can | Check |
| --- | --- |
| Prepare a confirmed list in Sample Farm without touching live data | A1 |
| Tell 0017 and 17 apart on screen and in the workbook | A2 |
| See the exact tag and weight before saving, and record it once | A3 |
| Leave a vaccination outstanding without the app ever recording a dose by itself | A4 |
| Close the app, reopen it with no signal and carry on where they stopped | A5 |
| Find the job still to do, and keep a skip with a reason separate from a dose | A6 |
| Confirm one dose with the right product and batch | A7 |
| Export a separate workbook that matches the known answers | A8 |

The [release record](../../release.json) holds the exact wording. The [Alpha design](../../../design/brief.md) shows the screens.

## Activities

- **In the rehearsal:** weigh and vaccinate.
- **In the app but not in the rehearsal:** ear tag check and custom activities.

A new activity in Alpha changes the agreed checks, so it needs Gerrit's decision first.

## What it leaves out

Printing and Word, which follow straight after Alpha. The vaccine's expiry date, which comes with the field MVP. Real farm data, sign-up, a second phone, shared records, store upload, speed targets, broader herd management, movements and dashboards.

## Before it starts

1. Gerrit agrees the eight checks and which agreed screens Alpha includes.
2. A short code design settles how the app will be built for them. Use the [template](../../../development/code-design-template.md).
3. The task plan is cut from both. The two existing proposals, [weight confirmation](../../../../tasks/2026-12-21-weight-confirmation.md) and the [restart and export test](../../../../tasks/2026-12-21-restart-export-proof.md), were written before the screens were agreed and need rewriting.
4. Gerrit says “Build it” once for all three.

## Done when

A1 to A8 pass on the same build, and Gerrit and Ignus have reviewed the workbook and noted any confusing steps. Then decide whether to repeat Alpha or design the [field MVP](../2-field-mvp/field-mvp.md). Passing Alpha allows neither real records nor a store upload.

Next: [how Alpha is tested](alpha-testing.md).
