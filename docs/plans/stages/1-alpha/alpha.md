---
title: Stage 1 · What Alpha is
summary: Gerrit and Ignus finish one cattle session on one phone with invented cattle.
status: draft
share: true
updated: 2026-12-23
---

# Stage 1 · Alpha v1.0.0

**Ended on 23 December 2026 without its phone test.** Gerrit chose to go straight to the [field MVP](../2-field-mvp/field-mvp.md), because the design had moved on a lot. The app was built and passed its [checks by computer](../../../releases/v1.0.0-alpha.2.md). None of A1 to A8 was seen on a phone, so none of them passed. They are now [the first test of the field MVP](../2-field-mvp/field-mvp-testing.md#one-person-one-phone). The rest of this page describes Alpha as it was planned.

**Can Gerrit and Ignus finish the job on one phone?** Alpha proves one complete cattle session, from a confirmed list to a checked workbook, with no signal and invented cattle.

**Agreed on 21 December 2026.** The audience, the core job and what stays outside. **Agreed on 22 December 2026.** The eight checks stay as written, and the animal page is built first. He approved the code design and task plan the same day. The three tasks are built. Later that day he asked for the agreed look and the missing screens before the phone test. Those are built too. Testing the new version is next.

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

1. **Done.** Gerrit kept the eight checks and chose the animal page first. The [build list](build-list.md) shows what waits.
2. **Approved.** The [code design](alpha-code-design.md) settles how the app will be built for them.
3. **Approved.** Three tasks: the [animal page](../../../../tasks/2026-12-22-animal-page.md), the [exact weight on Save](../../../../tasks/2026-12-21-weight-confirmation.md) and the [restart and export test](../../../../tasks/2026-12-21-restart-export-proof.md).
4. **Done.** Gerrit said “Build it” for all three on 22 December 2026.
5. **Done.** Added the same day: the [agreed look](../../../../tasks/2026-12-22-agreed-look.md), the [cattle list and finish](../../../../tasks/2026-12-22-cattle-list-finish.md) and [three setup steps](../../../../tasks/2026-12-22-three-step-setup.md).

## Done when

A1 to A8 pass on the same build, and Gerrit and Ignus have reviewed the workbook and noted any confusing steps. Then decide whether to repeat Alpha or design the [field MVP](../2-field-mvp/field-mvp.md). Passing Alpha allows neither real records nor a store upload.

Next: [how Alpha is tested](alpha-testing.md).
