---
title: See what others did and answer when two phones disagree
status: todo
phase: Build
who: Unclaimed
estimate: 4
order: 14
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-two-phones-one-herd
story: P3
design: docs/design/mockups/2026-12-24-profiles-and-joining/README.md
outcome: The farmer sees what the other person changed, and answers when two records disagree.
contract: Provide the sign for no signal, what changed, the questions, and a first tag for an animal that lost its tag. Read from FarmState and FarmSharing.
acceptance: Group 3 is moved to two camps on two phones without signal. Both phones then ask, the first answer counts, and the other person sees who answered. The same for an animal in two groups and a tag used twice.
depends: 2026-12-24-farm-answers 2026-12-24-share-between-phones 2026-12-23-groups-and-camps
owns: stockman/lib/src/app/signal_sign.dart stockman/lib/src/app/what_changed.dart stockman/lib/src/app/question_card.dart stockman/lib/src/app/farm_page.dart stockman/lib/src/app/group_page.dart stockman/test/two_phones_test.dart
---

**Claim it only when the board says AVAILABLE.** Gerrit's "Build it" opens the tasks.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Where it fits.** Waits for [Checks and report](2026-12-24-farm-answers.md), [Share between phones](2026-12-24-share-between-phones.md), [Groups and camps](2026-12-23-groups-and-camps.md). Opens [The app for Ignus](2026-12-23-app-for-ignus.md). Can run beside [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md). Read [how several agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md).

**Look at.** The [screens](../docs/design/mockups/2026-12-24-profiles-and-joining/README.md) by their `index.html` in a browser: "When two phones disagree". The rules in that page and in [how two phones share one farm](../docs/architecture/sharing.md) hold.

**Build.**

- The small cloud with the number of records waiting, only while there is no signal.
- How many things the other person changed, and both lists after one tap. Also who joined, changed a profile, took over or answered, until **OK**.
- The three [questions](../docs/architecture/sharing.md#when-two-phones-disagree), on top of what needs attention, for the farmer and the foreman. Both camps show on the group until someone answers.

**Failure to prevent.** A farmer who does not understand the question, or one phone that quietly wins.

**Outside this task.** [Taking over a session](2026-12-24-take-over.md), more than one recorder in a session, and phones that link directly.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
