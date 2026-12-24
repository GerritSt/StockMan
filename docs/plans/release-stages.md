---
title: StockMan release stages and testing
summary: How every StockMan release is designed, built, tested and accepted, and which one is next.
status: agreed
updated: 2026-12-23
share: true
---

# StockMan release stages and testing

**Current goal: the [field MVP](stages/2-field-mvp/field-mvp.md).** On 23 December 2026 Gerrit stopped the phone test of Alpha v1.0.0 before it began and chose to focus on the field MVP. Alpha was built and checked by computer, but never run on a phone or accepted. Its [report](../releases/v1.0.0-alpha.2.md) stays as history. The [roadmap](roadmap.md#what-each-stage-must-prove) explains what each audience should be able to do. Every release runs Design, Build, Test and Review.

## First rehearsal

Alpha's five steps are kept in [how Alpha is tested](stages/1-alpha/alpha-testing.md#first-rehearsal). The field MVP has its [own testing page](stages/2-field-mvp/field-mvp-testing.md). This page covers the procedure that every stage follows.

## Release stages and stop rules

Use `node tools/team.mjs readiness` for the current integration branch. The board includes the same scorecard. `brief` and `check` use local files. Check the revision before acting. The release record is [release.json](release.json). A stage describes the audience. A phase describes what agents may do now. Never infer it from a branch name or a count of closed tasks.

| Stage | Audience and decision before widening access | Example candidate tag |
| --- | --- | --- |
| [alpha](stages/1-alpha/alpha.md) | Internal testers complete the agreed rehearsal on sample data. | `v1.0.0-alpha.1` |
| [mvp](stages/2-field-mvp/field-mvp.md) | One farm uses it for a week, it is adjusted, and invited testers follow. Proves the core job, safety, access and recovery. | `v1.0.0-mvp.1` |
| [beta](stages/3-beta/beta.md) | Anyone can join through the store test channels and complete the job without assistance. Confirm privacy, recovery, upgrades and support before opening to the public. | `v1.0.0-beta.1` |
| [production](stages/4-production/production.md) | Finished store release after operational, privacy and distribution checks and separate approval. | `v1.0.0-rc.1`, then `v1.0.0` |

Every release runs Design, Build, Test and Review. Gerrit approves twice: Gate 1 "Build it" and Gate 2 "Accept". Tagging, distribution and deployment are a separate yes each time.

### Branches

Gerrit agreed to these on 23 December 2026, so that one `git pull` on development shows him everything.

- **Development holds all current work,** including designs, feedback and plans. Merge designs, plans, research and records there as soon as they are ready, even as drafts.
- **App code needs his yes before it reaches development.** One yes can cover a named batch. "Build it" approves building, not the merge. Until then, code from several agents gathers on the one branch named as `buildBranch` in `tools/team.json`, and the board reads that branch.
- **One short branch per piece of work,** from current development, with a plain name: `design/whole-session`, `docs/store-plan`, `feature/print-list` or `fix/export-dates`. Push it on the first commit. Merge it when done, then delete it. Never leave finished work on a branch, and never name a branch after a chat session.
- **A test never holds development back.** The candidate sits on its own `test/<version>` branch, which does not move. A new candidate gets a new branch.
- **Main is the released version** and changes only on his approval. Keep `dev` and `gh-pages`.

### 1. Design

Work live with Gerrit on a `design/<topic>` branch, push checkpoints and merge them into development. No code. The phase ends with three things that agree with each other:

1. **The design.** The user, the experience, chosen behaviour, failure cases and exclusions. In `release.json`: one `goal`, the `version` and `stage`, and a finite list of `checks` such as `{"id":"A1","check":"Reopen the saved record offline"}`. Add `"existing":"<what already does this>"` to a check that needs no work. Keep every undecided point in `questions` until Gerrit answers it or moves it to later.
2. **The code design.** Copy the [template](../development/code-design-template.md) to the stage folder, for example `docs/plans/stages/1-alpha/alpha-code-design.md`, and set `codeDesign` to that path. Read the code that exists first. It settles structure, interfaces, data, efficiency and reliability before anyone builds, so that parallel builders produce one coherent system. Prefer the simplest structure that meets the goal, and reuse before adding. Bring Gerrit the choices that matter, with trade-offs and a recommendation, in plain words. Record a lasting choice as a decision record and link it.
3. **The task plan.** Compare the design with the code, list the gaps, and cut every gap into small tasks (see [task fields](../development/parallel-agents.md#design-once-execute-anywhere)). Map each task once in `work`, e.g. `{"task":"2026-12-21-weight-confirmation","check":"A3"}`. New ideas go to [future opportunities](product-experience.md#nice-to-haves). Do not manufacture work.

Write tasks after the design has settled, never before. `readiness` lists what is still missing and shows READY FOR GATE 1 when nothing is.

**Gate 1, "Build it".** Show Gerrit the design, a short summary of the code design and the task list together. Commit the whole plan first. On an explicit yes, make a second commit that sets `approved` to the full SHA of the plan commit, `decision` to who approved what and when, and `phase` to `build`. That one approval covers every task in `work`. Integrate without squashing or rebasing, because `approved` must stay in the history.

**Changing an approved design.** Prepare a change request on its own branch, and merge it only on his yes: the design or code design edit, the tasks it touches and why. Set touched tasks to `blocked` on development if building them now would waste work. Untouched tasks keep going. On Gerrit's yes, commit the change, record that commit as the new `approved` with an updated `decision`, unblock and integrate. A task whose text or designs differ from the approved commit shows as STALE and cannot be claimed.

### 2. Build

Only tasks in `work` can be claimed. DEFERRED, PAUSED and STALE mean leave it alone. Build to the code design: its modules, interfaces and limits. A builder that needs a new dependency, module or interface, or finds the code design wrong, appends `Blocked: ` with the reason and stops for a change request. It does not improvise. Run focused checks, the acceptance test and affected regression tests, and keep essential access, migration and data integrity checks. When a task passes its checks, show Gerrit the comparison. On his yes the builder merges its own work and deletes the branch. When all listed work is integrated, READY FOR TEST stops coding.

### 3. Test

Any fresh chat that built none of this release may start, without approval, because it changes no product code. Publish the integrated commit as a new branch, `git push origin <SHA>:refs/heads/test/v1.0.0-alpha.1`, and never push to that branch again. Pin it with an unambiguous artifact ID in `candidate`, e.g. `{"commit":"<full Git SHA>","build":"demo-12","branch":"test/v1.0.0-alpha.1"}`, and set `phase` to `test`. Use a full-history checkout. Run that exact artifact in the `testEnvironment` named in `tools/team.json`, never in a live system. Then:

- Run the full automated suite, an upgrade with pending data, recovery, and the checklist on the intended device. Prepare the rehearsal for Gerrit and the testers. For each check add one entry to `results` like `{"check":"A1","status":"pass","commit":"<same SHA>","build":"demo-12","evidence":"<report and observed result>"}`. Never mark an untested check passed.
- Do the structure check. Compare the code changed in this release with the code design: modules and dependency direction, interfaces, unplanned dependencies, duplicated logic, and the measured efficiency and reliability limits. Put the outcome in `candidate.structure`. A difference that breaks a check is a failure. List the others for Gerrit at Review.
- Store a dated report with device, OS, reviewer, CI links and limitations in `docs/releases/<candidate>.md`. Keep the record and report on development, which moves on with other work. The test branch stays at the pinned commit, and `readiness` fails if it moves.

**Failures.** A blocker is a reproducible failure against a named check, including data loss, disclosure or false records. Escalate a serious risk immediately. Archive the failed report, set `phase` to `build`, `candidate` to null and `results` to an empty list, and add `{"check":"A1","issue":"Steps and observed failure"}` to `blockers`. A repair that only restores that check, inside the approved design and code design, is approved in advance: issue the smallest task and add it to `work` as `{"task":"<id>","check":"A1","repair":true}`. Anything wider is a change request. Branch the repair from the test branch. On Gerrit's yes, merge it into development. If development already holds app code from later work, also publish the repaired commit as the next test branch, so the retest holds only this release. Remove the blocker once the repair is integrated with evidence, then test a fresh build. Never carry a pass across builds.

### 4. Review

All checks passed on one candidate with a structure check yields READY FOR REVIEW. **Gate 2, "Accept".** Hand Gerrit the artifact, evidence and structure findings, then stop. Gerrit accepts, repeats or defers. Afterwards keep the report in Git, bring `docs/architecture/` in line with what was built, and start the next release in `design`: reset `decision`, `approved`, `codeDesign` and `candidate` to null and `work`, `questions`, `blockers` and `results` to empty lists.

Use unique annotated Git tags for selected candidate commits with Gerrit's authorisation. Increase the suffix for each new candidate and the installable build number for each update. Never move a published tag. Plan backwards-compatible migrations, recovery and a clean install test. Where app identities differ, use isolated installs and verify migration explicitly.

## Version and upgrade procedure

The next target is the **field MVP**. The Flutter project currently declares `1.0.0+3`. Keep the three-part version for this release train and assign a higher unused build number for every new installable package. Record its actual application ID, signing identity, channel, file digest and CI run in the report. The tag identifies source, the build ID identifies the artifact. Use the explicit stage order above, never alphabetical tag sorting.

Pushing the `test/<version>` branch runs full CI on the candidate, or run it on an authorised candidate tag. Check the exact revision and CI results. Never rebuild silently under a tested ID. Keep Demo and live data isolated. Test an update over the previous compatible install with an outstanding job, a fresh install and recovery from a failed upgrade using synthetic data. Reconcile tags, pending work and exports. If identities or signing differ, use a separate installation. Do not assume an in-place upgrade or uninstall a device with pending work.

Alpha ended without a phone test, so none of its checks counts as passed. Gerrit approves the scope of the field MVP before building resumes. The [seven pilot stories](../product/prd.md), [field scorecard](stages/2-field-mvp/field-mvp-testing.md#field-scorecard) and [roadmap](roadmap.md) define the remaining evidence. Accepting a stage never grants access to live records.
