---
title: From mock-up to field trial
summary: What can move now and which decisions unlock the next stage.
status: draft
share: true
updated: 2026-12-19
---

# From mock-up to field trial

This is a discussion draft. The [Work page](../../tasks/) owns live status and estimates.

| Stage | Work | Evidence to move forward |
| --- | --- | --- |
| Shape · now | Ignus reviews the flow. Both founders interview farmers. Reviewers check the baseline and development schema. | One recurring problem, trial interest, reviewed access assumptions and a chosen workflow. |
| Shape · decision | Revise the vision, requirements and architecture together. | Gerrit explicitly agrees the vision and architecture and approves moving to Spec. |
| Spec | Write one feature plan for the chosen job, including field failures, mock-up references and a rollback path. | Acceptance checks and milestone approved. |
| Build | Deliver a small demonstrable change on a branch with synthetic fixtures and tests. | Development branch comparison, test evidence, known limitations and recovery steps. |
| Review | Gerrit tests it, then the founders arrange a supervised trial if ready. | Reconcile results and decide to continue, adjust or stop. |

## Foundations ready for review

- Try the [activity rehearsal](../features/activities.md) to compare combined and separate jobs before selecting a pilot.

- The business owns its farms. Review the [permissions example](../architecture/access.md) with a real operator.
- The mobile client can select a herd location and recover from failed loads. It still needs a connection.
- Synthetic checks cover separate farms, interrupted capture and replay. They do not prove that a phone in the veld will synchronise.
- The next technical checkpoint is a private review of the development database and its access rules.

Weighing is the working example. Do not commit to a full Activities menu before the [field review](../design/feedback/field-review.md).
