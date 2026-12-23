---
title: From phone demo to store release
summary: What Alpha, field MVP, Beta and production must prove, and when to stop for review.
status: agreed
share: true
updated: 2026-12-23
---

# From phone demo to store release

## What each stage must prove

**One job stays constant.** A commercial beef farmer selects the right animal, weighs and vaccinates in one pass without signal, sees what still needs attention and finishes the spreadsheet without typing the same results again. Each stage asks who can now rely on that result.

| Stage | Question | End result to review |
| --- | --- | --- |
| 1 · Alpha v1.0.0 · ended | Can Gerrit and Ignus finish the job on one phone? | Built and checked by computer. Gerrit ended it on 23 December 2026 before the phone test. Its eight checks moved to the field MVP. |
| 2 · Field MVP · active | Can a family run its cattle work on StockMan for a week? | A week that matches the farm's register, repairs sent out, and other testers who finish without us. |
| 3 · Beta | Will farmers start on their own through the stores and come back? | New farms complete a second session unaided. Their records survive updates and interruptions. |
| 4 · Production | Can a farm rely on StockMan as its register? | A finished, supported release on both stores, with Beta farms moved over intact. |

**Direction agreed on 21 December 2026.** Gerrit chose the core recording experience for Alpha v1.0.0. It includes internal testing. Keep broader herd management, movements, dashboards and a full product demonstration outside [the active release](release.json). On 22 December 2026 he moved the first public store access to Beta. The four stages define the direction. Pilot sizes and numerical targets remain proposals until the relevant design review. A stage ends with a decision by Gerrit after reviewing the evidence with Ignus. No change of audience is automatic.

For the current phase and outstanding checks, see the [version and test procedure](release-stages.md) and run `node tools/team.mjs readiness` on development. The [product experience](product-experience.md) lists the broader field requirements.

## What earns the next step

Each stage has its own folder with who it is for, what it should do, what it leaves out, how it is tested and when it is done. [Compare all four side by side](stages/README.md).

| Stage | Definition | Testing |
| --- | --- | --- |
| Alpha · prove the flow | [What Alpha is](stages/1-alpha/alpha.md) | [Not run on a phone](stages/1-alpha/alpha-testing.md) |
| Field MVP · prove the working day | [What the field MVP is](stages/2-field-mvp/field-mvp.md) | [One phone, safety, practice, one week and other testers](stages/2-field-mvp/field-mvp-testing.md) |
| Beta · prove repeat use | [What Beta is](stages/3-beta/beta.md) | [A stranger, then the public](stages/3-beta/beta-testing.md) |
| Production · prove a supported public release | [What production is](stages/4-production/production.md) | [Release in steps](stages/4-production/production-testing.md) |

## How each stage ends

| Phase | What the team hands over |
| --- | --- |
| Design | One audience, one outcome, agreed pass conditions, explicit exclusions and the smallest approved task list. |
| Development | A specific revision with focused checks, known limitations and steps to reproduce the job. Stop building. |
| Testing | One identified build, observed results against each check and any reproducible failures. Stop for review. |

At review, choose **advance**, **repeat** or **pause**. Name the evidence, the remaining risk and the next decision in the [release record](#release-record). Reopen development only for an approved repair. Keep new ideas outside the active scope. Passing Alpha authorises neither real records nor a store upload.

## Release record

Keep a dated report for each tested candidate in `docs/releases/` as described in the [testing procedure](release-stages.md). Keep farm records and private feedback out of this repository. For each attempt, record the build ID, device and OS, channel, dataset, checks passed, open failures, evidence link, responsible reviewer and release decision in the relevant [task](../../tasks/). Leave a pending item open until there is reproducible evidence. Publishing, spending and production changes each need explicit approval.
