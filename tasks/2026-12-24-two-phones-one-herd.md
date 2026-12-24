---
title: Show what others did and ask when two phones disagree
status: blocked
phase: Build
who: Unclaimed
estimate: 5
order: 13
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-two-phones-one-herd
story: P3
design: docs/design/mockups/2026-12-24-profiles-and-joining/README.md
outcome: The farmer sees what the other person changed, and answers when two records disagree.
contract: Provide the sign for no signal, the page with what changed, the questions, and looking at or taking over a session. Read from FarmState and FarmSharing.
acceptance: Group 3 is moved to two camps on two phones without signal. Both phones then ask, the first answer counts, and the other person sees who answered. The same for an animal in two groups and a tag used twice. A session someone else records can be looked at, not recorded in.
depends: 2026-12-23-correct-and-finish 2026-12-24-share-between-phones 2026-12-24-profiles-and-joining
owns: stockman/lib/src/app/signal_sign.dart stockman/lib/src/app/what_changed.dart stockman/lib/src/app/question_card.dart stockman/lib/src/app/take_over.dart stockman/lib/src/app/farm_app.dart stockman/lib/src/app/work_page.dart stockman/lib/src/app/session_page.dart stockman/lib/src/app/session_setup.dart stockman/test/two_phones_test.dart
---

**Waits for its screens.** It opens after Gerrit has reviewed them.

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md), which names every file and function, then [how to claim and finish a task](../docs/development/parallel-agents.md#execute-one-task).

**Look at.** The [screens](../docs/design/mockups/2026-12-24-profiles-and-joining/README.md) by their `index.html` in a browser: "When two phones disagree" and "Take over a session". The rules in that page and in [how two phones share one farm](../docs/architecture/sharing.md) hold. **Gerrit has not reviewed these screens yet.**

**Build.**

- The small cloud with the number of records waiting, only while there is no signal.
- How many things the other person changed, and both lists after one tap.
- The three [questions](../docs/architecture/sharing.md#when-two-phones-disagree), on top of what needs attention.
- A warning when a session starts with cattle that someone else already has for the same job.
- **Last, and first to drop out:** taking over a session.

**Failure to prevent.** A farmer who does not understand the question, or one phone that quietly wins.

**Outside this task.** More than one recorder in a session, and phones that link directly.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format` changes nothing, `flutter analyze` is clean, and this task's tests and the older ones for the files you touched pass with Flutter 3.32.8. Say under Evidence what you ran and what only a phone can show. If something here is unclear or does not fit the code design, write Blocked with the question and stop.
