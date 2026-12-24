---
title: Decisions before the first weighing
summary: Work through camp moves, ownership, offline recovery and corrections before choosing a schema.
status: draft
share: false
updated: 2026-12-21
---

# Decide how the first weighing should work

**For discussion.** The [business owns the account](../adr/0002-business-account.md). The next decisions concern what happens to the same animal across phones, sessions and farms. No schema change or activation is part of this review.

## A camp move before weighing

**Agreed direction.** [Cattle belong to groups and groups move between camps](../adr/0004-group-movements.md). The examples below test the proposed rule of one group per animal and one camp per group at a time. All records are invented.

Yesterday Ridge held 20 animals in Group 1, including 0017, and 40 in Group 2. River held 40 in Group 3. The farmer weighed 0017 at 348.5 kg in Ridge and confirmed a vaccination list for the 20 animals in Group 1. The dose for 0017 is still outstanding.

| Today | Ridge | River | Farm | Where to find 0017 |
| --- | ---: | ---: | ---: | --- |
| Before 09:00 | 60 | 40 | 100 | Group 1 in Ridge |
| 09:00. Move Group 1 to River | 40 | 60 | 100 | Group 1 in River |
| 10:00. Transfer 0017 to Group 3 | 40 | 60 | 100 | Group 3 in River |

At 10:00 the groups in River have 19 and 41 animals. A new Group 1 job starts with 19. Yesterday's vaccination list still expects 20 and shows 0017 outstanding. Yesterday's weight still belongs to Ridge even if the phone uploads it at noon. The owner stays the same.

**Try the opposite order.** If 0017 must stay in Ridge, transfer it to Group 2 in Ridge before moving Group 1. The move now takes 19, leaving 41 in Ridge and 59 in River. A second phone that prepared a move for 20 must refresh and confirm the changed count.

## Follow a family

[Family trees](../adr/0005-cattle-parentage.md) should work even when relatives are in different groups. In this proposed example 0017 has a known dam 0042 and an unknown sire. The dam of 0042 is 0081. From 0017, follow 0042 to see 0081 as the maternal grandmother. From 0042, open offspring to find 0017 after both moves. Add a confirmed sire later without changing either movement or the birth record.

Try a replacement tag, two calves with the same dam and a parent outside the viewer's access. Verify that a loop such as assigning 0017 as a parent of 0081 is rejected. See [family links](data-model.md#family-links).

## Current limits

**What works today.** The [herd loader](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) checks one farm and camp. The [cattle model](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models/cattle_profile.dart) carries one optional group label. [Local history](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/animal_history.dart) uses farm and animal IDs. The [register tests](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/test/activity_register_test.dart) simulate a different camp and tag in a later session and retain the earlier reading and unfinished work after restart. They do not perform a move, refresh a saved list with a new location or verify shared reports.

Review the proposed rules in [phone selection](overview.md), [placement history](data-model.md) and [farm permissions](access.md). Rehearse a stale phone and a second farm with the same tag. The operator must be able to identify which farm and refresh time the displayed location comes from.

## One camp, two owners

In a separate example, a manager looks after 100 animals in Group 1 at Ridge. The operating business owns 80 and a neighbour owns 20. During weighing the team records 78 and 19 respectively. Two cattle have a reasoned skip, one for each owner. One business animal remains outstanding.

| Report | Expected | Weighed | Skipped | Outstanding |
| --- | ---: | ---: | ---: | ---: |
| Whole session | 100 | 97 | 2 | 1 |
| Operating business | 80 | 78 | 1 | 1 |
| Neighbour | 20 | 19 | 1 | 0 |

The manager should select the camp once and weigh in any order. The neighbour's report should include only their own animals. Check that a replacement manager can start a new session without changing the names attached to earlier entries. If one of the neighbour's animals sells to the operating business tomorrow and stays at Ridge, today's session still splits 80/20. Tomorrow's stock on hand splits 81/19.

**Simple first release.** Record one owner per animal at a time. Default new cattle to the farming business. When taking in someone else's cattle, choose their owner once for the batch. Never ask about ownership at weighing. Leave uncertain imports for review.

When the neighbour needs a report, the manager selects the owner and checks the 20 animals before exporting a separate file. Omit all other animals and farm-wide totals from that file. Sharing stays manual. The current app exports whole sessions, so keep mixed-herd exports internal until filtering is implemented and tested. External owner logins and percentage splits are [later ideas](../plans/product-experience.md#nice-to-haves).

## One recorder, two jobs

Use the [one-person walkthrough](../features/activities.md#one-recorder-several-jobs) with the 100 animals above. Weighing has 97 results, two skips and one outstanding animal (0018). Vaccination has 98 confirmations and two outstanding animals (0018 and 0019). Two distinct animals need entries. Show the skips separately. Filter each owner's report before calculating totals.

| Rehearsal | Expected result |
| --- | --- |
| Save a weight for 0017 and restart offline | The weight survives. Vaccination remains outstanding. |
| Confirm vaccination and retry upload after a lost receipt | Both jobs count 0017 once and retain the recorder. |
| Another authorised recorder tries to enter a result in this session | Keep the session with its active recorder. Permit a separate session. |
| The office checks before upload | Show received results and the last refresh. Keep totals provisional. |
| The recorder loses farm access offline | Recheck access on return. Protect unsent work. Never upload as another member. |
| Another farm has Group 1 and tag 0017 | Keep results and reports within their farm. |

## Two phones, one list

**Deferred experiment for [simultaneous recording](../plans/product-experience.md#nice-to-haves).** If revisited, join online, interrupt a download and retry. Split weighing and vaccination. Reconnect in both orders. Preserve both claims if both phones tick vaccination for 0017, flag the conflict and avoid double counting. Keep totals provisional if one phone is missing.

## Prevent mistakes first

Review the [proposed defaults and priorities](../features/verification.md) and use [the prevention comparison](../research/recording-errors.md) before discussing corrections. If the scale shows 348 kg and the recorder enters 384 kg for 0017, both numbers could be plausible. Decide when to recheck against the display, request independent entry or leave the result pending. Repeat with a wrong tag, accidental vaccination tap and incorrect batch. Keep photo capture optional during design.

## Start at the crush

A farmer selects four animals in Ridge. A worker saves 348.5 kg for 0017, leaves vaccination outstanding and loses signal. A second person checks the list at the office. The next day the same animal weighs 350 kg. A supervisor then corrects the first weight to 348.7 kg.

| Moment | What the operator should see | What the system must preserve |
| --- | --- | --- |
| First save | Weight saved on this phone. Vaccination still outstanding. | Stable animal ID, farm and camp at capture, tag as text, job, actor, time, 348500 grams and one event ID. |
| Before upload | The office can see only received records. Show when data was last received. | Distinguish an unseen phone from a claim that no work happened. |
| Upload retried | One weight for the first reading. | Repeat the same command ID and payload. Return its receipt after checking access. |
| Second real weighing | Both readings appear. Latest is 350 kg. | A new observation has a new ID, even at the same value. |
| Correction | First reading becomes 348.7 kg. Latest stays 350 kg. | Retain the original, replacement, reason, author and separate correction time. Recalculate dependent reports. |
| Tag or camp changes | Find the animal under its new tag. Earlier sessions still show 0017 in Ridge. | Stable identity, dated identifiers, placement history and original roster details. |

The [current register](../features/activity-mvp.md#look-up-an-animal) illustrates this locally. A second real weighing requires another session. Corrections are allowed only while a session is open. The phone uses its own journal order. The proposed shared view uses the observation's effective time, with correction time and server receipt tracked separately. Tied or disputed measurements need a review rule before forecasting.

## Questions that change the design

| Decision | Proposed starting point | What would change it |
| --- | --- | --- |
| What follows a move? | Keep one animal ID across farms of the same business. Record dated departures and arrivals. Filter past results by the farm where they happened. | A sale to another business needs an explicit handover with agreed fields. A move alone must never grant access to the previous farm's private records. |
| Who fixes an error? | Recorder may correct an open job with a reason. Manager handles a locked job by appending an amendment. | For concurrent edits require the expected predecessor. Keep competing changes for review. |
| What must survive loss of signal? | Prepare a named farm and its confirmed working list before leaving coverage. Show the last successful refresh. | Agree how many days a device may remain authorised offline. Keep pending work recoverable if access expires. Do not silently upload it as another user. |

## Build order after review

1. **Rehearse locally.** Keep the original project and the isolated sync lab separate. Inventory the existing schema and policies privately before choosing a migration path. Create a disposable local Supabase database from versioned migrations with synthetic data. No third hosted project is required for this step.
2. **Prove the register and access rules.** Seed two businesses, farms with identical camp names and tags, and a worker limited to one farm. Test direct reads, writes, history and sync visibility separately. Include retagging, transfers and revoked access. Review [access](access.md) and [database constraints](data-model.md).
3. **Connect one activity.** Flutter reads from a local store. A durable command records the weighing. An authenticated server transaction verifies scope and records a receipt, then PowerSync delivers accepted changes to authorised devices. Use one write path per activity. Keep the existing journal readable during transition and reconcile imported IDs before retiring it.
4. **Prove the office result.** Reopen offline, reconnect, replay an upload, change one weight, and reconcile phone, office and export totals. Require a successful restore exercise before using actual farm records. Carry over the [sync experiments](sync.md) as tests, then run the [one-recorder checks](#one-recorder-two-jobs).

Keep [application boundaries](overview.md) and the [transition checklist](transition.md) together. A shared report must say what is missing before it attempts a forecast.
