---
title: Stage 4 · How production is tested
summary: Move Beta farms over safely, pass both store reviews and release in steps.
status: draft
share: true
updated: 2026-12-22
---

# How production is tested

**Proposed.** Beta has already tested the app with the public. Production testing checks the final package and the move from Beta.

| Step | What happens | Go on when |
| --- | --- | --- |
| 1 · Release candidate | Run every earlier check on the signed store package, on ordinary phones. | All pass on that one build. |
| 2 · Bad day rehearsal | Practise a failed update, a lost phone, a restore from backup and a rollback. | Records match before and after each one. |
| 3 · Move from Beta | Beta farms move to the store version on Android and iPhone, some with unsent work. | Every record is there afterwards. |
| 4 · Store review | Submit with sample data for the reviewer. | The store approves the build and Gerrit approves the release. |
| 5 · Small first group | Release to a small share of customers. | Failures and support requests have been reviewed. |
| 6 · Wider release | Open access in further steps. | Gerrit approves each one. |

**Deaths and sales** need their own check in step 1. Record one death and one sale. Both animals must drop off the next session's list and keep their history. Loading the farm's spreadsheet again must not bring them back.

**Pause immediately** for lost data, wrong animals, exposed records or false treatments.

## Store checklist

The [full checklist](../3-beta/beta-testing.md#store-checklist) is completed before the public Beta. Repeat it on the production build, then check what changed in the store rules. Apple reviews the App Store version separately from TestFlight.

Back to [what production is](production.md).
