---
title: From phone demo to store release
summary: The evidence needed before a rehearsal, an invited farm trial and a public download.
status: draft
share: true
updated: 2026-12-21
---

# From phone demo to store release

**First target — Alpha v1.0.0 for Gerrit and Ignus.** Combine the local rehearsal and internal testing into a single stage. Start with a local Demo install. Check the [version and test procedure](release-stages.md) and run `node tools/team.mjs readiness` to see the current phase, unverified checks and blockers. The [product experience](product-experience.md) owns the broader field requirements.

## What each stage must prove

**One job stays constant.** A commercial beef farmer selects the right animal, weighs and vaccinates in one pass without signal, sees what still needs attention and finishes the spreadsheet without typing the same results again. Each stage asks who can now rely on that result.

| Stage | Question | End result to review |
| --- | --- | --- |
| 1 · Alpha v1.0.0 · internal | Can Gerrit and Ignus finish the job on one phone? | One tested Demo build, an exact workbook and eight recorded checks. |
| 2 · Field MVP | Does the result match a real working day on one farm? | A reconciled farm session, a measured comparison with the usual method and a decision about using it again. |
| 3 · Beta | Will other farmers come back and do it without us? | Repeat use across invited farms, with reliable upgrades, recovery and a record of support needed. |
| 4 · Production | Can a new customer start, finish and get help through the public product? | A supported release on an approved platform with a proven way to recover if an update goes wrong. |

Alpha is the current goal. The later outcomes are proposals for review. They add no work to [the active release](release.json). A stage ends with a decision by Gerrit after reviewing the evidence with Ignus. No change of audience is automatic.

## Milestones

| Stage | Who can try it | Evidence needed to move on |
| --- | --- | --- |
| 1 · Alpha v1.0.0 | Gerrit and Ignus on one Demo phone with invented cattle. | Complete [A1–A8](release.json) on one candidate. Review the workbook and offline restart together. Record observed friction and decide whether to repeat or widen access. |
| 2 · Field MVP | A supervised, consenting farm. Keep its normal register and a fallback. | Before real data, pass [access](../architecture/access.md), correction, backup, restore and sync checks. Confirm the farm-wide [verification rules](../features/verification.md). Try one real layout and reconcile every row. Complete all [trial stories](../product/prd.md) and the MVP scorecard before widening access. |
| 3 · Beta | Independent farmers in a closed Play test or an external TestFlight group. | A farmer completes the next job unaided. Check upgraded phones, reports for different owners, failure recovery, actual support requests and the applicable platform testing requirement. Document failures and repeat the affected checks. |
| 4 · Public production | Only after separate approval for each platform and release build. | Pass the public requirements in the product guide and all applicable store checks below. Confirm the support contact, staged rollout, monitoring and a tested recovery plan. Stop expansion on data loss, exposure or false treatments. |

Before using an internal store channel, verify package identity, signing, backend isolation, installation and update with pending work. Check login, permission changes, interruption, slow storage, no signal and recovery. Keep real data out until field safeguards pass.

Before backend work, review the [business account](../adr/0002-business-account.md), [design](../architecture/overview.md) and [data model](../architecture/data-model.md). Connect one job first, then prove independent weights and vaccinations. An authorised second phone reads received results. Only one recorder can work in the same active session. Test revocation, a lost reply and rejected writes. Keep the [mock-up](../design/mockups/README.md) separate.

## Store checklist

All items are pending. Check the [platform evidence and links](../research/store-readiness.md) again when preparing a submission.

- **Both platforms.** Confirm the publishing business, developer access, permanent IDs, signing and versioning. Keep demo and development data out of the production build. Test the actual signed package on ordinary devices. Provide original artwork, accurate screenshots, description, age and content ratings, support and reviewer access with safe sample data.
- **Privacy and accounts.** Inventory data sent by the app and its SDKs. Minimise permissions and explain their use. Publish the policy, complete the applicable privacy disclosures and test account deletion, including the Play web route. Explain which business records remain and why. Test that removing access keeps other users' records private.
- **Google Play.** Confirm target API and native library compatibility. Sign an Android App Bundle with the upload key and configure Play App Signing. Use internal testing for installation first. Complete Data safety for the closed track. Check which developer account rules apply before scheduling production access.
- **Apple.** Confirm the bundle identifier, signing team and required SDK on macOS. Exercise the release build on iPhone, verify permission descriptions, privacy declarations, login and deletion. Allow time for external TestFlight review and separate App Review.

## Release record

For each attempt, record the build ID, device and OS, channel, dataset, checks passed, open failures, evidence link, responsible reviewer and release decision in the relevant [task](../../tasks/). Leave a pending item open until there is reproducible evidence. Publishing, spending and production changes each need explicit approval.
