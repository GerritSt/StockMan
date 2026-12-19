---
title: Decisions before the first shared weighing
summary: Use a four-animal list to settle phone coordination, transfers, corrections and database setup.
status: draft
share: false
updated: 2026-12-19
---

# Decide how the first shared weighing should work

**For discussion.** The [business owns the account](../adr/0002-business-account.md). The next decisions concern what happens to the same animal across phones, sessions and farms. No schema change or activation is part of this review.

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
| Who enters results? | One phone owns a session for the first field trial. Other phones can run separate sessions. | If two workers split the same list, derive shared totals from distinct animal and job IDs. If they split jobs, each job needs independent ownership. A disconnected phone cannot promise an up-to-date shared count. |
| What follows a move? | Keep one animal ID across farms of the same business. Record dated departures and arrivals. Filter past results by the farm where they happened. | A sale to another business needs an explicit handover with agreed fields. A move alone must never grant access to the previous farm's private records. |
| Who fixes an error? | Recorder may correct an open job with a reason. Manager handles a locked job by appending an amendment. | For concurrent edits require the expected predecessor. Keep competing changes for review. |
| What must survive loss of signal? | Prepare a named farm and its confirmed working list before leaving coverage. Show the last successful refresh. | Agree how many days a device may remain authorised offline. Keep pending work recoverable if access expires. Do not silently upload it as another user. |

## Build order after review

1. **Rehearse locally.** Keep the original project and the isolated sync lab separate. Inventory the existing schema and policies privately before choosing a migration path. Create a disposable local Supabase database from versioned migrations with synthetic data. No third hosted project is required for this step.
2. **Prove the register and access rules.** Seed two businesses, farms with identical camp names and tags, and a worker limited to one farm. Test direct reads, writes, history and sync visibility separately. Include retagging, transfers and revoked access. Review [access](access.md) and [database constraints](data-model.md).
3. **Connect one activity.** Flutter reads from a local store. A durable command records the weighing. An authenticated server transaction verifies scope and records a receipt, then PowerSync delivers accepted changes to authorised devices. Use one write path per activity. Keep the existing journal readable during transition and reconcile imported IDs before retiring it.
4. **Prove the office result.** Reopen offline, reconnect, replay an upload, change one weight, and reconcile phone, office and export totals. Require a successful restore exercise before using actual farm records. Carry over the [sync experiments](sync.md) as tests, then add shared-session conflicts if required.

Keep [application boundaries](overview.md) and the [transition checklist](transition.md) together. A shared report must say what is missing before it attempts a forecast.
