---
title: From the first local build to a field trial
summary: What is in the Activities MVP, what still needs proof and what can wait.
status: draft
share: true
updated: 2026-12-20
---

# From the first local build to a field trial

Gerrit authorised foundational activity work on 19 December 2026 while the page review is deferred. This is a scoped build. The full architecture, role model, screens and release still need review.

| Milestone | Outcome | Evidence to move forward |
| --- | --- | --- |
| 1 · Local Activities MVP | Select a loaded camp list, capture independent jobs, correct, resume and export. | [Phone walkthrough](../features/activity-mvp.md), scope and journal tests, widget journey and an independently reviewed workbook. |
| 2 · Field reliability | Test a real phone under interruption using invented data. Agree how to handle an unreadable tag, corrected result or owner change. | Verify restart, loss of login, stale list, storage failure, backup, device access and export. No silent lost or wrong-animal records. |
| 3 · Shared records | Approve the membership and sync design. Connect one activity first, then [join a session](../features/activities.md#one-session-on-two-phones) with weighing and vaccination. Preserve local IDs and setup. | Both members join online, prepare their phones, record offline and reconcile both jobs in either upload order. Check retries, conflicting ticks and a missing phone before closure. Rejected and revoked access are visible and safe. Preserve recovery and rollback. |
| 4 · Supervised trial | Reconcile results with one farm's normal process and a copy of its Excel layout. | Measure preparation, recording, corrections and office time. Confirm who wants to repeat the job and on which date. |

The [business account](../adr/0002-business-account.md) remains the accepted ownership direction. Review [permissions](../architecture/access.md), [application](../architecture/overview.md) and [data](../architecture/data-model.md) before backend work. Validate the business assumptions alongside the build. Keep the [review preview](../design/mockups/README.md) separate.

[Optional ideas](nice-to-haves.md) hold scheduling, AI and other later work. [Tasks](../../tasks/) hold live estimates and owners.
