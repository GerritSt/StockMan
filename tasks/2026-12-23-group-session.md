---
title: Weigh and vaccinate groups in one session
status: done
done: 2026-12-24
actual: 0.5
phase: Build
who: Unclaimed
estimate: 6
order: 6
created: 2026-12-23
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-group-session
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: A session starts from groups and records a weight and a dose for each animal.
contract: Provide session setup, picking a bottle, the session table and the record popup. They show any job from what its file says. Fill the work page with open sessions.
acceptance: The bottle is compared before the start. Save names 348.5 kg and 0017. Two fast taps save one weight and no dose at 320, 360, 390 and 412 pixels, also with text enlarged 1.3 times. A weight far from expected must be typed again. Reopening the app continues the session.
depends: 2026-12-23-farm-record 2026-12-23-look-and-pages
owns: stockman/lib/screens/work/new_session.dart stockman/lib/screens/work/pick_bottle.dart stockman/lib/screens/work/session_page.dart stockman/lib/screens/work/record_popup.dart stockman/lib/screens/work/work_page.dart stockman/lib/screens/words/job_words.dart stockman/test/screens/work/session_page_test.dart stockman/test/screens/work/new_session_test.dart stockman/test/screens/work/pick_bottle_test.dart stockman/test/screens/work/work_page_test.dart docs/build-log/group-session.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md), [Look and pages](2026-12-23-look-and-pages.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Checks and report](2026-12-24-farm-answers.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md), [Profiles and joining](2026-12-24-profiles-and-joining.md).

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "Start a session", "Record in a session", "The order of the list", "An unusual weight", "Medicine used before", "Checks that fit the animal". That page wins over older design rounds. What it marks as later stays out.

**What you get.** The session actions, the two jobs and the shared parts.

**Build.**

- Setup on one page: groups, jobs and the bottle.
- The list of vaccines used before. A new one asks its name, the dose on the label, the youngest age and the days no slaughter, where 0 is typed when the label has none. A new bottle asks only batch and expiry.
- The session table with the tag column fixed, one column for each job, listed by tag, and **To do** that hides those that are done.
- The popup for one animal with the number pad. Accept a comma or a point.
- The dose in its own sheet with tag, product and batch. A dose by weight shows the weight and its date, and is offered as a button.
- Whatever the checks give, each as one short line. The [checks](2026-12-24-farm-answers.md) are built at the same time, so test with invented ones.
- On Work, the places for what changed and the questions, which stay empty for now.

**Fixed.** The order of the safety steps: the exact value on Save, the dose apart with its own confirmation, and typing an unusual weight again. Every button asks `may` first. The page is tested as farmer and as worker.

**You decide.** How the table and popup are built, as long as a third job needs no change in them. Write down in the build log what you chose and why.

**Failure to prevent.** A dose recorded by accident, or a value saved to the next animal.

**Outside this task.** Corrections, skips, finishing and the other jobs. Do not show those jobs.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/group-session.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: (look-pages-ef746456) A farmer picks groups and jobs on one page, compares the vaccine bottle, and starts. The session is one table with a row for each animal, by tag, and a column for each job. A tap on an animal opens a popup with the number pad. Save names the weight and the tag. The dose has its own sheet with tag, product and batch, and is never one tap away from Save. A weight far from expected is typed a second time. To prevent: a dose by accident, a value on the next animal, and a typed weight that disappears when the popup closes. The table and popup only read what the job's file says, so a next job that is weighed or comes from a bottle needs no change there. Left out: skip, correct, finish, discard, changing jobs, and the other jobs of the design. Proof: tests as farmer and as worker, two fast taps at 320, 360, 390 and 412 pixels and with letters 1.3 times as large, reopening the app, and pictures beside the design.

Progress: Session setup, bottle, table, popup and dose step built and merged with farm-answers. Smaller files were added in `screens/work/` as the release thread allowed.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 276 tests pass, 49 of them for these pages, as farmer and as worker. Twelve quick taps on Save give one weight and no dose at 320, 360, 390 and 412 pixels, each also with letters 1.3 times as large. A weight far from expected is typed again. Reopening the app goes on with the session. Seven faults put in on purpose: five were caught, and for two a second guard still prevented a double save. The screens stand beside the design in the build log. No phone was used.

Next: correct-and-finish can start. It adds skip, change, the unknown tag, discard and finish. `openNewSession(context, groupId: ...)` is ready for the group page. The table row in `session_table.dart` is a small copy of the one in `herd_page.dart`, and could become one shared part.
