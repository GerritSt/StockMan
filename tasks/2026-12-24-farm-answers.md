---
title: Check what is typed, find disagreements and sum up a session
status: done
done: 2026-12-24
phase: Build
who: Unclaimed
estimate: 5
actual: 0.3
order: 9
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-farm-answers
story: P2
design: docs/architecture/farm-record.md
outcome: The app warns when something looks wrong, sees when two phones disagree, and sums up a session once for every output.
contract: Fill the checks, the questions and the session report. They read Farm only and save nothing.
acceptance: Every limit of the unusual weight and every other check is tested on both sides of its limit. The three questions appear in both orders of reconnecting, and never when one phone knew of the other. A report of the known answers holds every weight, dose, skip and correction.
depends: 2026-12-23-farm-record
owns: stockman/lib/farm/checks.dart stockman/lib/farm/questions.dart stockman/lib/farm/session_report.dart stockman/lib/screens/words/check_words.dart stockman/test/farm/checks_test.dart stockman/test/farm/questions_test.dart stockman/test/farm/session_report_test.dart docs/build-log/farm-answers.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Farm record](2026-12-23-farm-record.md). Opens [Correct and finish](2026-12-23-correct-and-finish.md), [Two phones disagree](2026-12-24-two-phones-one-herd.md). Can run beside [Farm service](2026-12-24-farm-service.md), [Look and pages](2026-12-23-look-and-pages.md), [A session](2026-12-23-group-session.md), [Share between phones](2026-12-24-share-between-phones.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Groups and camps](2026-12-23-groups-and-camps.md), [Profiles and joining](2026-12-24-profiles-and-joining.md).

**Look at.** Nothing to draw here. The rules are in the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md#checks) and [when two phones disagree](../docs/architecture/sharing.md#when-two-phones-disagree).

**What you get.** The farm with its history, and the empty lists that screens already ask for.

**Build.**

- The checks, with all limits together in one place. Gerrit agreed to the limits for an unusual weight, so use them as written. Test the unusual weight with nine and with ten animals weighed before it.
- The three questions from the one rule in the code design. Bring over every case about disagreeing from the [model](../design-lab/farm-record/model.mjs), except phones that link directly.
- The session report, compared with the [known answers](../docs/design/brief.md#known-answers-for-one-rehearsal). Its columns come from the job files.
- The sentence for each check, short and in plain words, as in the final design.

**Fixed.** The limits, that a check never blocks, and that a report hides nothing that was left or taken back.

**You decide.** How each check is worked out and how fast. Write down in the build log what you chose and why.

**Failure to prevent.** A wrong value that passes quietly, or a question that nobody needed to answer.

**Outside this task.** Screens, files and saving.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/farm-answers.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: The farmer hears before saving when a weight, dose or tag looks wrong, is asked only when two phones really disagree, and gets one summary that hides nothing. The failures to prevent are a wrong value that passes quietly and a question nobody needed. I read Farm only and save nothing. Screens, files and saving an answer belong to others.
Evidence: 199 tests pass on Flutter 3.32.8, analysis is clean and formatting changes nothing. Every weight limit is tried on both sides with nine and ten animals before it. The three questions are tried in both orders of reconnecting, also with two different answers. The known answers of the brief hold. Of seven faults put in, six were caught and a test was added for the seventh. The age that is not known is only said for calves, see the build log. No phone tried.
Next: group-session shows each check with checkWords. Two phones disagree saves an answer with Question.answer or answerOneAnimal and the question's id. Session files read SessionReport, which now also has camps, the bottle of each dose and all earlier values.
