---
title: Activities at the kraal
summary: Start or join a session, divide the work and check each animal before finishing.
status: draft
share: true
updated: 2026-12-20
---

# Activities at the kraal

For what works in the current Flutter build, see [the MVP walkthrough](activity-mvp.md). The original browser study below remains available for comparison. Its extra fields and optional notes illustrate ideas for review.

**One pass through the crush can cover several jobs.** Select Weigh and Vaccinate together. When 0017 arrives, find her once. Save 348.5 kg. Now decide whether vaccination was done, skipped or still needs attention. A weight tells us nothing about vaccination.

[Try the sample on a phone or computer](../../design-lab/activities/stockman-activities.html). Download the file and open it in a browser. Use invented data only. This design trial is separate from the Flutter app and the mock-up under review. Its four cattle are a fixed example of a printed list. It does not import, edit or export an Excel workbook.

## One session on two phones

**Agreed for shared sessions.** Everyone joins while connected. Once prepared, each phone can keep recording without signal. The current app supports several jobs on one phone. Joining from a second phone is planned.

1. **Start online.** At Ridge, choose Group 1, confirm 100 animals and select Weigh and Vaccinate. Enter the product and batch once. Leave Vaccinate off for a weighing-only day.
2. **Join while connected.** A second member opens the farm's active sessions, checks the group, date and organiser, then taps **Join**. Both phones show the same confirmed list. The first recorder opens Weigh and the second opens Vaccinate. A solo recorder can keep both open.
3. **Prepare for no signal.** Check that both phones show **Ready offline** before leaving coverage. If a download stops, reconnect and finish it first. Agree who records each job. If the team splits one job, divide the animals before going offline.
4. **Record.** Each recorder checks the animal at their station. On phone A, save 348.5 kg for 0017. On phone B, confirm the vaccination for 0017 only after the work is done. Each sees their own save immediately. Show the last update time for the other phone. A blank on a disconnected phone cannot tell the team whether a dose was given.
5. **Finish.** Each recorder finishes their part and syncs. The organiser checks missing entries, skips and conflicts before closing. Keep a waiting phone visible. Never mark the whole session complete from one phone's tally.

### A separate four-animal practice list after both phones sync

| Tag | Weigh | Vaccinate | Next action |
| --- | --- | --- | --- |
| 0017 | 348.5 kg | Confirmed | None |
| 0018 | 311 kg | Outstanding | Check with the recorder |
| 0019 | Outstanding | Confirmed | Weigh |
| 0020 | Outstanding | Outstanding | Check both jobs |

Two weights and two confirmations leave **three animals** with work outstanding. Open the relevant column to see just the two missing from that job. A skip needs a reason and remains visible for follow-up.

## Ways to enter a result

These four formats are the agreed starting point. Refine them as each activity is built. A template can combine formats and ask for common details once.

| Format | Example at the crush | What to save |
| --- | --- | --- |
| Tick list | Check an animal off as seen or confirm vaccination | One explicit confirmation per animal. Leave untouched rows outstanding. |
| Number with unit | Weigh an animal | The measured value and its unit, such as 348.5 kg. |
| Choice | Inspect an ear tag | One outcome such as Readable, Missing or Damaged. |
| Short text | Record a finding | A note such as "Blue tag hard to read". |

A vaccine job uses a tick plus a shared product and batch. A custom tick labelled "Vaccinated" cannot create an official treatment. Moving a group, replacing a tag or registering a birth needs a dedicated action with its own checks. A simple headcount can use a tally without identifying cattle. It cannot tell the farmer which animals are missing.

## A five-minute review

1. Press **Start a session**. Leave Weigh selected. Add Vaccinate, enter an invented product and batch, then choose **Use this list**.
2. Search for **17**. Both 17 and 0017 appear. Select **0017** using the tag and colour. Record **348,5**. Verify that vaccination still needs a decision.
3. Skip vaccination with **Needs follow-up**. Select **Correct** beside the weight. Enter a reason and **348.7**. Review the list. Check that this counts as one weighed animal. Open the history to see the original.
4. Pause. Edit Weigh, rename it **Weigh calves** and allow a note. Resume the original session. Its name and fields should still match the printed job.
5. Choose **Reuse activities**. Change the order. The latest template appears, batch details are blank and no results carry over.
6. Add **Inspect hooves**. Choose a list with **OK, Recheck**, ask for a team name once and allow a note per animal. Try it alone or with another activity. No code changes are needed.

## What the farmer sees

| Moment | Phone | Rule |
| --- | --- | --- |
| Before work | Resume a paused session, reuse a combination or start fresh | Reuse the work order. Reconfirm shared facts for today's work. |
| Set up | Confirm farm, date, list and activities. Enter shared details once. | In the trial the farm and four animals are fixed. A real list must show its source and age. |
| At the gate | Search or scan once. Check the full tag, colour and group. | A tag is a clue. Use a stable animal ID. Unresolved matches stay outside the record until checked. |
| At the crush | One large action for the current job. Other jobs and prior results stay visible. | Save each result separately. Do not advance to the next animal without an explicit selection. |
| Interrupted | Return to the list or pause. Resume with outstanding work visible. | Keep confirmed results. Unsubmitted fields in this demo are drafts that disappear on navigation. |
| Before release | Review outstanding animals and skip reasons for each job. Tap a tag to return. | A skipped job is accounted for, never counted as completed work. |
| Back at the office | Review a sheet in original tag order and inspect corrections. | Web can show a wider table. The same review and corrections stay available on mobile. |

### Example worksheet

| Tag | Weigh | Vaccinate | Check ear tags |
| --- | --- | --- | --- |
| 0017 | 348.7 kg | Skipped · Needs follow-up | Readable |
| 17 | 311 kg | Confirmed | Replace tag |
| B-04 | 296.2 kg | Outstanding | Readable |
| A-27 | Outstanding | Outstanding | Outstanding |

There are **three weights**, **one confirmed vaccination**, **one skipped vaccination** and **two outstanding vaccination records**. Two animals still have work outstanding. Three activities do not turn four animals into twelve animals. Treat a follow-up as a separate decision. A marked tag issue does not replace a tag automatically.

## What can change without a developer?

| Farm task | Change | Boundary |
| --- | --- | --- |
| Change terminology | Rename a template or add a shared question and optional note | The stable type, unit, required checks and permission stay intact. |
| Add a simple record | Name it and choose a confirmation, short text or one of a list of outcomes | A custom record only adds information. It cannot change location, ownership, health status or official reports. |
| Repeat a typical day | Reuse activities from a previous session, select or remove steps and reorder them | Confirm the new list and run details. Never pre-confirm an action. |
| Change a running job | Correct an individual result with a reason | A template edit affects future sessions. For a batch change, pause and begin another job for the remaining animals. Keep earlier records linked to the original batch. |

For the product, propose that a farm manager can publish and retire templates. A recorder can choose allowed templates and fill them in. A reader can inspect results. Correction permissions need a separate decision. The trial simulates a single reviewer who can edit. Retiring a template hides it from new work and keeps its history.

## What deserves its own rules?

| Job | Enter once | Per animal | Effect to protect |
| --- | --- | --- | --- |
| Weigh | Date, scale or manual source | Weight and optional note | Store integer grams. A genuine reweigh is different from fixing a typo. |
| Vaccinate | Product and batch for the sample job | Explicit confirmation or skip | A blank, a plan or presence in the list cannot create a treatment record. This example tests the interaction. A complete treatment register needs further design. |
| Check tags | Choice of outcomes | Readable or Replace tag | A finding leaves animal identity unchanged. |
| Count | List, headcount target or open tally | Identified sighting or a separate anonymous count | Only verified lists can identify who is missing. |
| Move group | Group, destination camp and effective time | Confirm members and headcount | Preview both camp totals. Check the group still has the same members before moving it. |
| Change group | Source and destination groups and effective time | Select cattle and check the destination camp | Preview both group totals. Camp totals change only if the groups are in different camps. |
| Wean | Group and effective date | Calf, dam link if known, optional measured weight | Preserve parentage and distinguish weaning from weighing. |
| Pregnancy check | Date and recorder | Explicit result and follow-up | Keep unknown distinct from a negative result. |
| Birth | Date and location | Cow giving birth and zero or more calf outcomes | Handle twins and provisional identity. This requires a dedicated flow. |

Only the first three and custom informational records are in the sample. Some future jobs involve a group or create other animals. Reuse the session and review mechanics without forcing every event into one animal form.

## Decisions to test with the recorder

- Can each person tell when their phone is ready? Try to join without signal, reconnect and join, then reopen the prepared session offline. [Joining offline](../plans/nice-to-haves.md) is deferred.
- Can the team identify which person is responsible for each job during a signal loss? Try a handover and check for duplicate entries.
- Does every animal need every job? The demo assumes yes. In a real mixed group, confirm each job's eligible list before starting. Show excluded animals as outside that job, distinct from skips.
- When a batch changes, is stopping for a second job too slow? Test a clearly confirmed change for the next animal, preserving the batch on existing records.
- When the example workbook arrives, check its tag column, row order, dated columns versus event rows, exceptions and corrections. Keep the source untouched. Measure office retyping and incorrect links.

See the [research](../research/activity-templates.md), [field walkthrough](../product/field-decisions.md) and [technical design](../architecture/activities.md).
