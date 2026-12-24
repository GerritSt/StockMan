---
title: See what others did and answer when two phones disagree
status: done
done: 2026-12-24
actual: 1.2
phase: Build
who: Unclaimed
estimate: 3
order: 15
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-two-phones-one-herd
story: P3
design: docs/design/mockups/2026-12-24-profiles-and-joining/README.md
outcome: The farmer sees what the other person changed, and answers when two records disagree.
contract: Fill the sign for no signal, what changed, the questions, and a first tag for an animal that lost its tag. Read from Farm and FarmSharing.
acceptance: Group 3 is moved to two camps on two phones without signal. Both phones then ask, the first answer counts, and the other person sees who answered. The same for an animal in two groups and a tag used twice.
depends: 2026-12-24-farm-answers 2026-12-24-share-between-phones 2026-12-23-groups-and-camps
owns: stockman/lib/screens/together/signal_sign.dart stockman/lib/screens/together/what_changed.dart stockman/lib/screens/together/question_cards.dart stockman/lib/screens/farm/farm_page.dart stockman/lib/screens/farm/group_page.dart stockman/lib/farm/news.dart stockman/test/screens/together/signal_sign_test.dart stockman/test/screens/together/what_changed_test.dart stockman/test/screens/together/question_cards_test.dart stockman/test/farm/news_test.dart docs/build-log/two-phones-one-herd.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for [Checks and report](2026-12-24-farm-answers.md), [Share between phones](2026-12-24-share-between-phones.md), [Groups and camps](2026-12-23-groups-and-camps.md). Opens [The app for Ignus](2026-12-23-app-for-ignus.md). Can run beside [A session](2026-12-23-group-session.md), [Account and start](2026-12-23-sign-in-and-people.md), [Herd and animal](2026-12-23-herd-and-animal.md), [Excel, Word and print](2026-12-23-session-files.md), [Add by tag](2026-12-23-add-by-tag.md), [Correct and finish](2026-12-23-correct-and-finish.md), [Profiles and joining](2026-12-24-profiles-and-joining.md), [Take over a session](2026-12-24-take-over.md).

**Look at.** The [screens](../docs/design/mockups/2026-12-24-profiles-and-joining/README.md) by their `index.html` in a browser: "When two phones disagree". The rules on that page and in [how two phones share one farm](../docs/architecture/sharing.md) hold.

**What you get.** The questions, the sharing state, and the places on Farm and Work where these parts stand.

**Build.**

- The small cloud with the number of records waiting, only while there is no signal.
- How many things the other person changed, and both lists after one tap. Also who joined, changed a profile, took over or answered, until **OK**.
- The three [questions](../docs/architecture/sharing.md#when-two-phones-disagree), on top of what needs attention, for the farmer and the foreman. Both camps show on the group until someone answers.

**Fixed.** Both records stay, and the first answer counts.

**You decide.** How news is gathered from the records. Write down in the build log what you chose and why.

**Failure to prevent.** A farmer who does not understand the question, or one phone that quietly wins.

**Outside this task.** [Taking over a session](2026-12-24-take-over.md), more than one recorder in a session, and phones that link directly.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/two-phones-one-herd.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: take-over-worker-51a550f0. Two people work on one herd, each on their own phone, often without signal. This task shows three things. A small cloud says how many records still wait on this phone. A line on Farm and Work says what the others did, until it was looked at. And when both changed the same thing, the farmer and the foreman get one plain question with who said what and when, and the first answer counts on both phones. Until then a group shows both camps. An animal that lost its tag to another one gets a first tag. Failure to prevent: a farmer who does not understand the question, or one phone that quietly wins. Not here: taking over, joining a session together. Proof: two farm books with the stand-in service, in both orders of reconnecting, both answering at once, as farmer, foreman and worker, and pictures beside the design at 360 and 320 pixels.

Evidence: Flutter 3.32.8, `flutter analyze` clean, 675 tests pass and 1 is skipped as before. Two farm books with the stand-in service, in both orders of coming back into signal: a group in two camps, an animal in two groups and a tag used twice are asked on both phones, the first answer counts, and the other person sees who answered. Also both answering in the same second, a late answer, no signal, and as farmer, foreman and worker. Phones 320 and 360 wide, the small one with letters 1.3 times as large. Seventeen faults put in on purpose are caught, three of them only after a test or the code was made stricter. Pictures stand beside the design in the build log. No phone and no real online service was used.

Next: the app for Ignus can use this. Try it with two real phones and the real online service on 2 January. `work_done_row.dart` can name the other person's camp after "from" while two phones disagree.
