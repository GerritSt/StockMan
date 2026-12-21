---
title: StockMan release stages and testing
summary: Follow Alpha v1.0.0 from design through a two-person phone rehearsal and decide when to widen testing.
status: agreed
updated: 2026-12-21
share: true
---

# StockMan release stages and testing

**First goal — Alpha v1.0.0.** Gerrit and Ignus will test one complete session in Demo with invented cattle. Alpha includes internal testing. A local install is enough for this rehearsal. No store upload, second phone, live register, sign-up, shared sync, performance target or wider feature is required for this stop. The [roadmap](roadmap.md#what-each-stage-must-prove) explains what each audience should be able to do and which decisions follow. The product remains in the factory Build stage while each release cycles through its own phases.

## First rehearsal

Use the [Alpha screen flow and expected workbook](../design/brief.md). The [Home design](../design/brief.md#contextual-home) proposes a shorter route to the same setup and saved session. Use Activities in the current Flutter Demo. The study is separate from the app. The Demo build remains the subject of all eight checks.

1. Note the exact Demo artifact, phone, OS and tester. Start with a confirmed list in Sample Farm. Use a disposable dataset. Check the two text tags 0017 and 17 side by side.
2. Select 0017. Enter 348.5 kg. Check the exact tag and value on Save. Try a rapid second tap. Stay on 0017 with the saved kg, vaccination outstanding and Next animal available. Verify one weight and no dose.
3. Leave vaccination outstanding. Close the app, disconnect and reopen. Find 0017 and the saved weight. Show the remaining job. Use Next animal. Enter 312 kg for 17 and skip vaccination with the reason Needs review.
4. Return to 0017. Open vaccination and confirm one Sample dose with batch 007. Reopen and check the result. Export to a separate workbook, compare tag text, order, weight, dose, batch and skip against the known answers. Leave the original intact.
5. Record A1–A8 in order from the live scorecard. Note friction and how long it took. Record failed steps and stop on lost or incorrect records. A reasonable improvement that does not fail a check goes in [future opportunities](product-experience.md#nice-to-haves).

The two existing proposals cover weight confirmation and an automated restart/export regression. Writing a focused regression belongs to development. The device rehearsal belongs to testing. Both proposals await separate implementation approval. No new feature or background task is implied.

## Release stages and stop rules

Use `node tools/team.mjs readiness` for the current integration branch. The board includes the same scorecard. `brief` and `check` use local files. Check the revision before acting. The release record is [release.json](release.json). A stage describes the audience. A phase describes what agents may do now. Track the phase in Git and the project summary. Never infer it from a branch name or a count of closed tasks.

| Stage | Audience and decision before widening access | Example candidate tag |
| --- | --- | --- |
| alpha | Internal testers complete the agreed rehearsal on sample data. | `v1.0.0-alpha.1` |
| mvp | A supervised pilot proves the core job, safety, access and recovery. | `v1.0.0-mvp.1` |
| beta | Independent invitees complete the job without assistance. Confirm upgrades and support. | `v1.0.0-beta.1` |
| production | Public release after operational, privacy and distribution checks and separate approval. | `v1.0.0-rc.1`, then `v1.0.0` |

Each stage repeats the following cycle. Use an ordinary reviewed milestone change for the record. Only Gerrit can approve scope changes, phase transitions and promotion. Treat missing or stale evidence as unverified.

1. **Design.** Write the single `goal`, `version`, `stage`, a finite set of `checks` such as `{"id":"A1","check":"Reopen the saved record offline"}` and the smallest necessary `work` list. Map each Build task once, e.g. `{"task":"2026-12-21-weight-confirmation","check":"A3"}`. Existing behaviour can go straight to a check. Leave new ideas in future opportunities outside this list. Do not manufacture work to fill gaps in the queue.
2. **Development.** After explicit agreement record the scope, date and authority in `decision`, set `phase` to `development` and record each task approval separately. Only approved in-scope Build tasks can be claimed. DEFERRED and PAUSED are unavailable. For each change run focused checks and the affected regression tests. Keep essential access, migration and data integrity checks when relevant. Save broad device, performance and end-to-end runs for the release. When listed work is integrated and no blockers remain, READY FOR TESTING stops coding. Hand over the exact integration SHA, build instructions, known limitations and rehearsal steps.
3. **Testing.** After approval, pin that development commit and an unambiguous artifact ID in `candidate`, e.g. `{"commit":"<full Git SHA>","build":"demo-12"}`, and set `phase` to `testing`. Use a full-history checkout. Test that exact artifact. Run the full automated release suite, upgrade with pending data, rehearse the checklist on the intended device and test recovery. Store a dated report, device, OS, reviewer, CI links and limitations in `docs/releases/<candidate>.md`. For each check add one entry to `results` like `{"check":"A1","status":"pass","commit":"<same SHA>","build":"demo-12","evidence":"<report and observed result>"}`. A fail blocks review. Never mark an untested check passed. A green task or test command alone cannot prove usability.
4. **Stop for review.** All checks passed on one candidate with no blockers yields READY FOR REVIEW. Present that artifact and evidence, then stop. Wait for the owner's decision to accept, repeat or defer. Keep release reports in Git. Start the next stage in design with a newly approved goal, retaining applicable requirements. Reset `decision` and `candidate` to null and `work`, `blockers` and `results` to empty lists after archiving the prior outcome. Never carry a pass across builds.

A **blocker** is a reproducible failure against a named check, including data loss, disclosure or false records. Record it under `blockers` as `{"check":"A1","issue":"Steps and observed failure"}`. Escalate a newly discovered serious risk immediately. With approval, archive the failed report, return to development, clear the candidate and results, and authorise the smallest repair against the failed check. While blocked only work mapped to affected checks can proceed. Resolve the blocker with evidence and repeat testing on a fresh build. During testing only the record, handoff, hub summary and release report may change. A product change invalidates the candidate.

Use unique annotated Git tags for selected candidate commits with owner authorisation. Increase the suffix for each new candidate and the installable build number for each update. Never move a published tag. Keep phase changes in the record. Plan backwards-compatible migrations, recovery and a clean install test. Where app identities differ, use isolated installs and verify migration explicitly. Approve tagging, distribution, public release and production changes separately.

## Version and upgrade procedure

The first target is **Alpha v1.0.0**. The Flutter project currently declares `1.0.0+1`. Keep the three-part version for this release train and assign a higher unused build number for every new installable package. Record its actual application ID, signing identity, channel, file digest and CI run in the report. The tag identifies source, the build ID identifies the artifact. Use the explicit stage order above, never alphabetical tag sorting.

Use a fresh `test/<candidate>` branch at the approved SHA to run full CI before tagging, or run it on an authorised candidate tag. Check the exact revision and CI results. Never rebuild silently under a tested ID. Keep Demo and live data isolated. Test an update over the previous compatible install with an outstanding job, a fresh install and recovery from a failed upgrade using synthetic data. Reconcile tags, pending work and exports. If identities or signing differ, use a separate installation. Do not assume an in-place upgrade or uninstall a device with pending work.

At the end of Alpha, review the failed checks, remaining risks and observations together. Gerrit approves a new scope for the field MVP before development resumes. The [seven pilot stories](../product/prd.md), [field scorecard](product-experience.md#when-the-mvp-is-ready) and [roadmap](roadmap.md) define the remaining evidence. Accepting an Alpha never grants access to live records.
