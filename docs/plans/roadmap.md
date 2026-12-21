---
title: From phone demo to store release
summary: The evidence needed before a rehearsal, an invited farm trial and a public download.
status: draft
share: true
updated: 2026-12-21
---

# From phone demo to store release

**Today we can rehearse with invented cattle.** The [product experience](product-experience.md) owns feature priorities and completion tests. This page owns release order. An internal install can happen before the field MVP is complete. A successful upload alone cannot prove readiness for live records.

## Milestones

| Stage | Who can try it | Evidence needed to move on |
| --- | --- | --- |
| 1 · Local rehearsal, current | Project team using the [Activities build](../features/activity-mvp.md) and synthetic cattle. | Complete the two-job demonstration, compare a corrected export with the known answers and record a performance baseline. Stay on one phone. |
| 2 · Internal build | Invited testers using synthetic records on Google Play internal testing, then TestFlight when iOS is ready. Android first is a proposal. | Verify app identity, signing and test backend isolation. Install and update through the intended channel. Check login, permissions, interruption, slow storage, no signal and rollback with pending work. |
| 3 · Field MVP | A supervised, consenting farm. Keep its normal register and a fallback. | Before real data, pass [access](../architecture/access.md), correction, backup, restore and sync checks. Confirm the farm-wide [verification rules](../features/verification.md). Try one real layout and reconcile every row. Complete all [trial stories](../product/prd.md) and the MVP scorecard before widening access. |
| 4 · Wider invited test | Independent farmers in a closed Play test or an external TestFlight group. | A farmer completes the next job unaided. Check upgraded phones, reports for different owners, failure recovery, actual support requests and the applicable platform testing requirement. Document failures and repeat the affected checks. |
| 5 · Public production | Only after separate approval for each platform and release build. | Pass the public requirements in the product guide and all applicable store checks below. Confirm the support contact, staged rollout, monitoring and a tested recovery plan. Stop expansion on data loss, exposure or false treatments. |

Before backend work, review the [business account](../adr/0002-business-account.md), [design](../architecture/overview.md) and [data model](../architecture/data-model.md). Connect one job first, then prove independent weights and vaccinations. An authorised second phone reads received results. Only one recorder can work in the same active session. Test revocation, a lost reply and rejected writes. Keep the [mock-up](../design/mockups/README.md) separate.

## Store checklist

All items are pending. Check the [platform evidence and links](../research/store-readiness.md) again when preparing a submission.

- **Both platforms.** Confirm the publishing business, developer access, permanent IDs, signing and versioning. Keep demo and development data out of the production build. Test the actual signed package on ordinary devices. Provide original artwork, accurate screenshots, description, age and content ratings, support and reviewer access with safe sample data.
- **Privacy and accounts.** Inventory data sent by the app and its SDKs. Minimise permissions and explain their use. Publish the policy, complete the applicable privacy disclosures and test account deletion, including the Play web route. Explain which business records remain and why. Test that removing access keeps other users' records private.
- **Google Play.** Confirm target API and native library compatibility. Sign an Android App Bundle with the upload key and configure Play App Signing. Use internal testing for installation first. Complete Data safety for the closed track. Check which developer account rules apply before scheduling production access.
- **Apple.** Confirm the bundle identifier, signing team and required SDK on macOS. Exercise the release build on iPhone, verify permission descriptions, privacy declarations, login and deletion. Allow time for external TestFlight review and separate App Review.

## Release record

For each attempt, record the build ID, device and OS, channel, dataset, checks passed, open failures, evidence link, responsible reviewer and release decision in the relevant [task](../../tasks/). Leave a pending item open until there is reproducible evidence. Publishing, spending and production changes each need explicit approval.
