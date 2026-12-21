---
title: First field trial
summary: Proposed user stories and pass criteria for a small offline trial.
status: draft
share: true
updated: 2026-12-21
---

# First field trial

Use the [product experience](../plans/product-experience.md) for priorities and the [store roadmap](../plans/roadmap.md) for release evidence. These stories define the farm trial.

**Scope.** The [local Activities MVP](../features/activity-mvp.md) starts with a confirmed list, independent jobs, corrections and Excel export. These pilot criteria go beyond this build. P3 and P6 still require a shared backend and physical-device testing.

| Story | As a farmer I want to… | Pass condition |
| --- | --- | --- |
| P1 · B2, B3 | find a tagged animal on the right farm | After an initial authorised load, restart offline. Select a farm and camp and find tag 0017. Tag 0017 on another farm cannot be selected accidentally. |
| P2 · B1, B2 | enter a measurement once | Save 348.5 kg and immediately see the tag, value, unit and pending state. Invalid values leave the entry editable. |
| P3 · B2, B3 | carry on through a signal drop | Close the app during a 50-animal session. Reopen offline, finish and reconnect. Exactly the intended records arrive and a second authorised phone updates without refresh. |
| P4 · B3 | undo a recording mistake safely | Correct the wrong weight. Retain who changed it, when and the previous value. A second genuine measurement remains separate. |
| P5 · B3, B4 | reconcile work before leaving | From a known session list see recorded, missing and unsent animals. A failed read is distinguishable from an empty camp. |
| P6 · B3, B5 | keep the herd private | A user outside the farm cannot read or write its records or fetch its documents. A rejected write is visible to its author. |
| P7 · B1, B3 | return a completed list to Excel | Use a synthetic list with 0017, 17 and duplicate tags. Preview matches, preserve row order and export confirmed results to a separate worksheet without retyping, treating blanks as unresolved. Leave the source intact. |

Use the [worked session](field-decisions.md) to review P2–P5. Validate the missing list before considering projections. Forecast examples are for design discussion and do not expand this first trial.

## Activity rehearsal

Before using real farm data, try the [sample activities](../features/activities.md). Save one weight and leave another job outstanding for the same animal. Verify separate progress, then change a template and confirm that resuming the first session preserves its original fields. Add a simple check without a release. A custom record must never change placement or create a treatment.

## Account boundary

The business owns the account. For P1 and P6 use the same tag on two farms of that business and a third farm of a different business. A worker assigned only to the first farm must see exactly one match. Removing that worker must leave the recorded observation in the business history. On a shared phone the next person must never inherit the previous person's herd, selection or pending entries.

## Herd register requirements beyond the trial

The agreed product direction includes group movements and family trees. These are design examples for review. The local trial still uses a camp list.

- **Move a group.** Move 20 animals in Group 1 from Ridge to River in one action. The farm total stays the same. Yesterday's weighing stays in Ridge.
- **Change an animal's group.** Transfer 0017 from Group 1 to Group 3 in River. Both group totals change. The camp total stays the same. An outstanding vaccination remains visible on the original job.
- **Trace a family.** Find 0017 from its mother's list of calves after weaning. Follow the mother's own parents where known. Record an unknown sire later without changing the calf's history.

## One recorder per session

[One person at a time](../adr/0008-single-recorder.md) records all selected jobs in a session. They can [weigh and vaccinate in one pass](../features/activities.md#one-recorder-several-jobs). Farm members may work in separate sessions. Simultaneous recording in the same session is a [later idea](../plans/product-experience.md#nice-to-haves).

**Acceptance example.** Save a weight for 0017, pause and reopen offline. Vaccination must still be outstanding. Confirm it once. When sync is available, retry the upload and check that each job counts once. Another authorised viewer can see received results but cannot enter a result while the recorder is working.

## Verification for everyone on the farm

Each activity starts with a default verification level. The farm owner can change it for all recorders, including themselves. [Individual settings](../plans/product-experience.md#nice-to-haves) are deferred. The [methods and development order](../features/verification.md) are proposals.

**Acceptance example.** The owner changes Weigh at North Farm. In separate sessions the owner and a recorder must see the same new check. Vaccinate and South Farm keep their previous settings. Restore the default and check both users again.

## Trial boundaries

Start with synthetic records, then one consenting farm after access and recovery checks. Keep the existing register as a fallback during testing. Reconcile before anyone relies on the result. Record time per animal, corrections, missed entries and whether office re-entry was needed.

Full breeding management, billing, predictive reporting, scale integration and general register migration remain outside this proposed experiment. The first useful insight is the list of missed animals. See [technical checks](../architecture/sync.md).
