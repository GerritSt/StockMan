---
title: How the hours were found
summary: Where the hours on the Work page come from, how sure they are and how to correct them.
status: draft
share: false
updated: 2026-12-25
---

# How the hours were found

**The rule since 25 December 2026:** no task is done without the time it really took, measured by the session that did it, and Gerrit's own time stays apart. How to measure is in the [task format](../../site/README.md#tasks). The project's checks refuse a finished task without its time. The live numbers are in each [task file](../../tasks/) and on the hub's Work page. Gerrit has confirmed none of them yet.

## 24 and 25 December

| Day | Work | Gerrit's own time | How sure |
| --- | --- | --- | --- |
| 24 December | about 20 h | about 2.5 h | Fairly sure |
| 25 December, until 20:45 | about 19 h | about 4 h | Work: measured, apart from StockMan Try and the steps Gerrit did himself. His own time: rough |

- **Work is the running time of the sessions.** Several ran at the same time, so a day can hold more of it than a clock does.
- **Measured** (`time: measured`) means the time between the start and end that a session reported in its chat, without the stops at a usage limit. One session with a known running time of 36.5 minutes came out exactly right this way. Where one session built several tasks, its time is split by the steps and commits, so the total is surer than each part.
- **The tasks of 24 December after 12:56** carry the number that the session wrote down itself. They fit the times of claiming and finishing.
- **Six numbers were too high** and are corrected. Sessions had written a guess close to the estimate: five more jobs (4 to 0.6), all jobs in one day (2 to 1), dip and count (2 to 1), the record of the other jobs (1 to 0.5) and cattle in and out (1 to 0.6). A sixth, showing the hours on the hub, had only its estimate of 0.5 and took 0.2.
- **Gerrit's own time** is from "ready" to his answer, at most 30 minutes a round. He may have looked longer, or been away.
- **Not in a task here yet:** 0.8 hours of 24 December on app files for testers. That task is still on `feature/ignus-version` and gets its time when it comes in.

**Can't be measured from here:** work on the laptop outside the chats, trying the app or reading without writing back, and talks with Ignus. Gerrit can say those hours, and they become a task.

## Up to 24 December, 12:56

On 24 December 2026 Gerrit asked for the time of all StockMan work so far, per task, with his own reviews included. Nobody had kept time, so every number in this part is an estimate. On 25 December they were written into the tasks as `actual`, with `time: estimated`.

Together about 116.8 hours. That is 89.8 hours of work and 27 hours of Gerrit's reviews.

| Period | Tasks | Work | Gerrit's reviews |
| --- | --- | --- | --- |
| Before December 2026 | 4 | 45 h | 0 h |
| With Codex and Claude, 11 to 21 December 2026 | 34 | 33 h | 12 h |
| With Claude in the project chat, 21 to 24 December 2026 | 42 | 11.8 h | 15 h |

### What the numbers mean

- **Work** is the time of whoever did the task. For Claude and Codex it is running time, which is much shorter than a person would need. For the 45 hours in 2025 and January 2026 it is Gerrit's own coding.
- **Reviews** is Gerrit's time to read, try, answer and decide.
- **The first estimate** stays in each task as it was set before the work. It describes the size of the task, so it is often far above the running time. For work of these weeks that had no estimate before, the time found stands in both places.

### How sure they are

| Evidence | How it was used | How sure |
| --- | --- | --- |
| Messages | Times between a request, the finished work and Gerrit's answer in the project chat. A review counts at most 30 minutes, because he may have been away. The review of 32 steps counts 3 minutes a step. | Fairly sure |
| Commits | Times and size of the commits. Work before the first commit is a guess, and so is Gerrit's review time. | Rough |
| Little evidence | A finished result without times. | A guess |

**Not counted:** the planning years before January 2025, meetings with Ignus apart from the business questions, and Ignus's own time on the mock-ups. There is nothing to measure them by.

## Correcting them

Gerrit can say "the guided review took 2 hours" or "these are right". An agent then sets `actual` or `review` in the task and adds `confirmed: yes`.

## Every task

These are the numbers up to 24 December, 12:56, as first estimated. Later corrections go in the task files only.

| Task | Work | Review | Evidence |
| --- | --- | --- | --- |
| [Start the Flutter app](../../tasks/2025-01-13-start-flutter-app.md) | 3 | – | Little evidence |
| [Build login, the farmer profile and the first cattle list](../../tasks/2025-07-18-login-and-cattle-list.md) | 20 | – | Commits |
| [Move the app to Supabase and lay out Home and Profile](../../tasks/2026-01-06-move-to-supabase.md) | 12 | – | Commits |
| [Build the cattle info and add cattle pages](../../tasks/2026-01-09-cattle-info-and-add-pages.md) | 10 | – | Commits |
| [Clickable app preview for Ignus](../../tasks/2026-12-11-app-preview.md) | 2 | 0.3 | Little evidence |
| [Answer the 8 business questions together](../../tasks/2026-12-17-answer-business-questions.md) | 2 | – | Little evidence |
| [Write the architecture overview and ADRs](../../tasks/2026-12-17-architecture-note.md) | 0.5 | 0.1 | Little evidence |
| [Do the background research kept in the private notes](../../tasks/2026-12-17-background-research.md) | 2 | 0.7 | Little evidence |
| [Design and verify the farming business boundary](../../tasks/2026-12-17-business-foundation.md) | 1.5 | 0.4 | Commits |
| [Draft the data model](../../tasks/2026-12-17-data-model.md) | 1 | 0.5 | Commits |
| [Set up this hub and the business questions](../../tasks/2026-12-17-hub-and-business-questions.md) | 3 | 0.5 | Commits |
| [Decide logins and roles](../../tasks/2026-12-17-logins-roles.md) | 0.3 | 0.2 | Little evidence |
| [Plan offline use and sync conflicts](../../tasks/2026-12-17-offline-sync.md) | 0.3 | 0.1 | Little evidence |
| [Prepare the integrated app and collaboration baseline](../../tasks/2026-12-17-repo-foundations.md) | 1.5 | 0.3 | Commits |
| [Read the project, the decisions and the business answers; propose what comes next](../../tasks/2026-12-17-review-project.md) | 0.5 | 0.3 | Commits |
| [Review the application and data design against a farm job](../../tasks/2026-12-18-architecture-review.md) | 1 | 0.5 | Commits |
| [Prove offline weighing with Supabase and PowerSync](../../tasks/2026-12-18-sync-proof.md) | 3 | 0.5 | Commits |
| [Build the first local Flutter activity session](../../tasks/2026-12-19-activity-mvp.md) | 2 | 0.5 | Commits |
| [Find one animal and review its local activity history](../../tasks/2026-12-19-activity-register.md) | 1 | 0.2 | Commits |
| [Design a reusable cattle activity](../../tasks/2026-12-19-activity-templates.md) | 0.6 | 0.4 | Commits |
| [Find an animal and reconcile a kraal list](../../tasks/2026-12-19-herd-check.md) | 0.7 | 0.2 | Commits |
| [Run StockMan from VS Code on an Android phone](../../tasks/2026-12-19-local-flutter.md) | 1 | 1 | Commits |
| [Separate cattle ownership and farm management in the MVP design](../../tasks/2026-12-19-managed-cattle.md) | 0.3 | 0.2 | Commits |
| [Keep research and review branches together](../../tasks/2026-12-19-project-workflow.md) | 0.4 | 0.2 | Commits |
| [Keep mixed-herd ownership simple in the first release](../../tasks/2026-12-19-simple-ownership.md) | 0.3 | 0.1 | Commits |
| [Prevent registration against placeholder settings](../../tasks/2026-12-20-development-signup.md) | 0.5 | 0.5 | Commits |
| [Test the full StockMan app with simulated users](../../tasks/2026-12-20-full-demo.md) | 2 | 0.7 | Commits |
| [Resume StockMan from the project documents](../../tasks/2026-12-20-living-handoff.md) | 0.4 | 0.2 | Commits |
| [Design flexible activity combinations and a custom check in the Alpha study](../../tasks/2026-12-21-activity-combinations.md) | 0.5 | 0.4 | Commits |
| [Finalise the release direction and design the Alpha Demo session](../../tasks/2026-12-21-alpha-session-design.md) | 0.3 | 0.4 | Commits |
| [Wait for an authenticated session before creating the farmer profile](../../tasks/2026-12-21-confirmed-registration.md) | 1 | 0.3 | Commits |
| [Design Home for a fresh start and a return to saved cattle work](../../tasks/2026-12-21-contextual-home.md) | 0.3 | 0.4 | Commits |
| [Coordinate parallel StockMan work across agent platforms](../../tasks/2026-12-21-parallel-agents.md) | 0.3 | 0.2 | Commits |
| [Define the first complete cattle session and the path to the stores](../../tasks/2026-12-21-product-experience.md) | 0.5 | 0.3 | Commits |
| [Set up and steer the project chat](../../tasks/2026-12-21-project-chat.md) | 0.3 | 0.5 | Messages |
| [Decide who records and how mistakes are caught](../../tasks/2026-12-21-recorder-and-checks.md) | 0.8 | 0.5 | Commits |
| [Refine the wording and layout of the Alpha recording study](../../tasks/2026-12-21-recording-screen-polish.md) | 0.1 | 0.5 | Messages |
| [Freeze the first internal Alpha goal and separate design, development and testing](../../tasks/2026-12-21-release-gates.md) | 0.8 | 0.4 | Commits |
| [Check the unfinished vaccination in the workbook after a restart](../../tasks/2026-12-21-restart-export-proof.md) | 0.1 | – | Messages |
| [Let fresh sessions discover work and separate design from delivery](../../tasks/2026-12-21-self-service-work.md) | 0.3 | 0.2 | Commits |
| [Define the outcome and stop decision for each StockMan release stage](../../tasks/2026-12-21-stage-outcomes.md) | 0.4 | 0.3 | Commits |
| [Show the exact weight and tag on Save](../../tasks/2026-12-21-weight-confirmation.md) | 0.1 | – | Messages |
| [Give Activities the agreed look and clearer corrections](../../tasks/2026-12-22-agreed-look.md) | 0.2 | 0.2 | Messages |
| [Test Alpha by computer and put it on the phone](../../tasks/2026-12-22-alpha-test.md) | 0.5 | 0.4 | Messages |
| [Show an animal's jobs and keep the dose in its own step](../../tasks/2026-12-22-animal-page.md) | 0.2 | 0.2 | Messages |
| [Mark every job in the cattle list and lead with Finish](../../tasks/2026-12-22-cattle-list-finish.md) | 0.1 | – | Messages |
| [Design the common livestock jobs for the first farm](../../tasks/2026-12-22-common-activities.md) | 0.4 | 0.2 | Messages |
| [Design corrections, failed saves, export and session changes for Alpha](../../tasks/2026-12-22-corrections-and-session-changes.md) | 0.3 | 0.6 | Messages |
| [Stop the failed run emails from GitHub](../../tasks/2026-12-22-failed-run-emails.md) | 0.2 | 0.1 | Messages |
| [List what livestock farmers do and choose a stage for each job](../../tasks/2026-12-22-livestock-activities.md) | 0.1 | 0.3 | Messages |
| [Cut the taps on the animal page and propose a speed and correctness measure](../../tasks/2026-12-22-open-checks-on-animal.md) | 0.1 | 0.3 | Messages |
| [Move StockMan to the Design, Build, Test and Review cycle](../../tasks/2026-12-22-release-cycle.md) | 0.2 | 0.2 | Commits |
| [Give the Alpha design the original header and fewer words](../../tasks/2026-12-22-simple-look.md) | 0.4 | 0.3 | Messages |
| [Give each release stage its own folder and definition](../../tasks/2026-12-22-stage-folders.md) | 0.1 | 0.3 | Messages |
| [Set up a session in three steps and read the bottle back](../../tasks/2026-12-22-three-step-setup.md) | 0.2 | – | Messages |
| [Work out how two people share one herd in the field MVP](../../tasks/2026-12-22-two-people-one-herd.md) | 0.1 | 0.1 | Messages |
| [Add the voice session assistant to the nice-to-haves](../../tasks/2026-12-22-voice-session-idea.md) | 0.1 | 0.3 | Little evidence |
| [Research estimating cattle weights for checks and farmer features](../../tasks/2026-12-22-weight-estimates.md) | 0.2 | 0.2 | Messages |
| [Keep all current work on development and test from a fixed branch](../../tasks/2026-12-23-branch-rules.md) | 0.2 | 0.2 | Messages |
| [Design round 10, birth, buy and sell](../../tasks/2026-12-23-cattle-in-and-out.md) | 0.2 | 0.5 | Messages |
| [Design round 2, record a session](../../tasks/2026-12-23-design-round-2.md) | 0.5 | 1.5 | Messages |
| [Keep every design round and Gerrit's design rules in the repo](../../tasks/2026-12-23-design-rounds.md) | 0.1 | 0.1 | Messages |
| [Design the screens for the first farm version and guide the review](../../tasks/2026-12-23-guided-review.md) | 0.8 | 1.6 | Messages |
| [Design round 11, the home page and whole groups](../../tasks/2026-12-23-home-and-groups.md) | 0.4 | 0.5 | Messages |
| [Design rounds 6 and 7, four jobs and more in one session](../../tasks/2026-12-23-job-lists.md) | 0.2 | 0.6 | Messages |
| [Keep all mockups and feedback in docs/design/mockups](../../tasks/2026-12-23-mockups-folder.md) | 0.2 | 0.1 | Messages |
| [Join the reviewed rounds into one MVP design](../../tasks/2026-12-23-mvp-design.md) | 0.4 | 0.2 | Messages |
| [Set the MVP goal, its features and the path to a store Beta](../../tasks/2026-12-23-mvp-goal-and-path.md) | 0.6 | 0.6 | Messages |
| [Design round 12, no signal and two phones](../../tasks/2026-12-23-no-signal-two-phones.md) | 0.3 | 0.5 | Messages |
| [Research where farmers keep cattle data and how it gets into StockMan](../../tasks/2026-12-23-onboarding-research.md) | 0.1 | 0.2 | Messages |
| [Design round 9, one animal at any time, and groups apart from camps](../../tasks/2026-12-23-one-animal.md) | 0.3 | 0.5 | Messages |
| [Design round 15, account, first minutes, breeds and medicine](../../tasks/2026-12-23-second-review.md) | 0.3 | 0.7 | Messages |
| [Design round 16, three ways to record a breed](../../tasks/2026-12-23-third-review.md) | 0.5 | 0.4 | Messages |
| [Design round 8, a whole session](../../tasks/2026-12-23-whole-session.md) | 0.2 | 0.3 | Messages |
| [Design the code layers and the farm record](../../tasks/2026-12-24-code-layers.md) | 0.3 | 0.4 | Messages |
| [Design round 17, tag colours, label details and a vet's visit](../../tasks/2026-12-24-fourth-review.md) | 0.5 | 0.3 | Messages |
| [Propose how the code stays easy to understand](../../tasks/2026-12-24-lasting-code.md) | 0.2 | 0.4 | Messages |
| [Design round 18, profiles, joining a farm and a shared herd](../../tasks/2026-12-24-profiles-and-join-screens.md) | 0.6 | 0.5 | Messages |
| [Show the hours of every task on the hub](../../tasks/2026-12-24-project-hours.md) | 0.5 | – | Messages |
| [Design sharing between phones and cut the build into tasks](../../tasks/2026-12-24-sharing-design.md) | 0.4 | 0.2 | Messages |
