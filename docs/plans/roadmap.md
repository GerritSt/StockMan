---
title: From phone demo to store release
summary: What Alpha, field MVP, Beta and production must prove, and when to stop for review.
status: agreed
share: true
updated: 2026-12-21
---

# From phone demo to store release

## What each stage must prove

**One job stays constant.** A commercial beef farmer selects the right animal, weighs and vaccinates in one pass without signal, sees what still needs attention and finishes the spreadsheet without typing the same results again. Each stage asks who can now rely on that result.

| Stage | Question | End result to review |
| --- | --- | --- |
| 1 · Alpha v1.0.0 · internal | Can Gerrit and Ignus finish the job on one phone? | One tested Demo build, a workbook that matches the known results and eight recorded checks. |
| 2 · Field MVP | Does the result match a real working day on one farm? | A reconciled farm session, a measured comparison with the usual method and a decision about using it again. |
| 3 · Beta | Will other farmers come back and do it without us? | Farmers complete a second session unaided. Their records survive upgrades and interruptions. |
| 4 · Production | Can a new customer start, finish and get help through the public product? | A supported release on an approved platform with a proven way to recover if an update goes wrong. |

**Direction agreed on 21 December 2026.** Gerrit chose the core recording experience for Alpha v1.0.0. It includes internal testing. Keep broader herd management, movements, dashboards and a full product demonstration outside [the active release](release.json). The four stages define the direction. Pilot sizes and numerical targets remain proposals until the relevant design review. A stage ends with a decision by Gerrit after reviewing the evidence with Ignus. No change of audience is automatic.

For the current phase and outstanding checks, see the [version and test procedure](release-stages.md) and run `node tools/team.mjs readiness` on development. The [product experience](product-experience.md) lists the broader field requirements.

## What earns the next step

### Alpha · prove the flow

Use the [Alpha rehearsal](release-stages.md#first-rehearsal) with invented cattle on one Demo phone. After a restart without signal, 0017 must still show 348.5 kg and one outstanding vaccination. Finish it once and check that 17 remains a different animal in Excel.

**Finish when** A1–A8 pass on the same candidate and Gerrit and Ignus have reviewed the workbook and recorded any confusing steps. Decide whether to repeat Alpha or design the supervised pilot. A local install is enough. Store distribution, live farm data and second-phone sync can wait.

### Field MVP · prove the working day

Before handling real records, prove [farm access](../architecture/access.md), safe corrections, offline recovery, sync, backup and restore with invented data. Confirm the [farm-wide checks](../features/verification.md). Obtain consent and keep the normal register authoritative. One person records at a time.

**Proposed pilot.** Observe one complete session from list preparation to evening reconciliation on one farm. Use one agreed spreadsheet layout. Compare time at the crush, office minutes, omissions and corrections against the usual method. Ask the farmer to name the next job they would choose StockMan for. Record a refusal and the reason just as carefully.

**Finish when** every row reconciles, no result needs retyping, all [seven trial stories](../product/prd.md) and the [field scorecard](product-experience.md#when-the-mvp-is-ready) pass, and the farmer wants to use it again. Set the timing targets with the farm before the trial. If the spreadsheet is accurate but the farmer would go back to paper, find out why before widening the trial.

### Beta · prove repeat use

**Proposed small cohort.** Invite three farms using a closed test channel. Ask each to complete two real sessions on different days. The second session must happen without either founder guiding the operator. Three farms give a practical check against designing for one farm's habits. Two sessions distinguish a first demonstration from a return visit. Use this small sample to find problems. It cannot establish market demand.

**Proposed finish condition.** All three farms repeat the job independently, the results reconcile and there are no unresolved critical failures. Verify an upgrade with pending work, recovery after interruption, reports separated by owner and the applicable platform testing requirements. Record where help was needed and whether the ordinary support route resolved it. If the same problem recurs, address that specific failure before opening access.

### Production · prove a supported public release

**Before launch**, retain the earlier checks and meet the [public release requirements](product-experience.md#production--a-product-farmers-can-rely-on) and [store checklist](#store-checklist) for the chosen platform. Name the support owner. Rehearse an upgrade, recovery and rollback. Obtain separate approval for the exact build and platform before public distribution.

**Finish the initial rollout when** a new farm can install, set up access, complete the session, export its records and reach support without a private setup by the founders. Review the first rollout's failures and support requests before expanding. Pause immediately for lost data, wrong animals, exposed records or false treatments. Settle billing before charging. Broader livestock modules, forecasting and hardware integrations stay on the [later list](product-experience.md#nice-to-haves).

## How each stage ends

| Phase | What the team hands over |
| --- | --- |
| Design | One audience, one outcome, agreed pass conditions, explicit exclusions and the smallest approved task list. |
| Development | A specific revision with focused checks, known limitations and steps to reproduce the job. Stop building. |
| Testing | One identified build, observed results against each check and any reproducible failures. Stop for review. |

At review, choose **advance**, **repeat** or **pause**. Name the evidence, the remaining risk and the next decision in the [release record](#release-record). Reopen development only for an approved repair. Keep new ideas outside the active scope. Passing Alpha authorises neither real records nor a store upload.

## Distribution and backend prerequisites

Before using an internal store channel, verify package identity, signing, backend isolation, installation and update with pending work. Check login, permission changes, interruption, slow storage, no signal and recovery. Keep real data out until field safeguards pass.

Before backend work, review the [business account](../adr/0002-business-account.md), [design](../architecture/overview.md) and [data model](../architecture/data-model.md). Connect one job first, then prove independent weights and vaccinations. An authorised second phone reads received results. Only one recorder can work in the same active session. Test revocation, a lost reply and rejected writes. Keep the [mock-up](../design/mockups/README.md) separate.

## Store checklist

All items are pending. Check the [platform evidence and links](../research/store-readiness.md) again when preparing a submission.

- **Both platforms.** Confirm the publishing business, developer access, permanent IDs, signing and versioning. Keep demo and development data out of the production build. Test the actual signed package on ordinary devices. Provide original artwork, accurate screenshots, description, age and content ratings, support and reviewer access with safe sample data.
- **Privacy and accounts.** Inventory data sent by the app and its SDKs. Minimise permissions and explain their use. Publish the policy, complete the applicable privacy disclosures and test account deletion, including the Play web route. Explain which business records remain and why. Test that removing access keeps other users' records private.
- **Google Play.** Confirm target API and native library compatibility. Sign an Android App Bundle with the upload key and configure Play App Signing. Use internal testing for installation first. Complete Data safety for the closed track. Check which developer account rules apply before scheduling production access.
- **Apple.** Confirm the bundle identifier, signing team and required SDK on macOS. Exercise the release build on iPhone, verify permission descriptions, privacy declarations, login and deletion. Allow time for external TestFlight review and separate App Review.

## Release record

Keep a dated report for each tested candidate in `docs/releases/` as described in the [testing procedure](release-stages.md). Keep farm records and private feedback out of this repository. For each attempt, record the build ID, device and OS, channel, dataset, checks passed, open failures, evidence link, responsible reviewer and release decision in the relevant [task](../../tasks/). Leave a pending item open until there is reproducible evidence. Publishing, spending and production changes each need explicit approval.
