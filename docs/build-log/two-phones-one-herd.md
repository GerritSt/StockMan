---
title: When two phones disagree
summary: See what others did while you had no signal. When you both changed the same thing, the app asks one plain question.
updated: 2026-12-24
---

# When two phones disagree

## What it does

Anna and Ben work on one farm, each with their own phone, and lose signal.

**No signal.** A small cloud appears at the top, with the number of things that still wait on this phone. A tap shows them. They go out by themselves later. With signal there is no cloud.

**What the other did.** Back in signal, a green line says "3 changes by Ben, 3 to answer". A tap shows both lists. **Seen** puts it away. A whole session counts as one change, however many weights are in it.

**Who came, left or answered.** Some news stays until you tap **OK**: who joined, whose profile changed, who took over a session, and who answered a question.

**The question.** Anna moved Group 3 to one camp and Ben moved it to another. The app then asks "Where is Group 3?" and shows what each of them said, and when. The farmer and the foreman are asked. It works the same for:

- an animal that was put in two groups: "Which group is 0021 in?"
- a tag that was used twice: "Which one is 0450?" It can also be one animal that you both added.

**Until someone answers, neither phone wins.** The group shows both camps in brown, "Dam or House?", wherever the app says where the group is now. Everyone sees that, also a worker.

**The first answer counts.** The other person sees who answered and what. Both moves and the answer stay in the history.

**First tag.** When a tag goes to one of two animals, the other one stays in the herd without a tag. It then stands under Needs attention, and you type its new number there.

In each pair, the design is on the left and the app on the right:

![The cloud, the news, the Work page and a question beside the design](pictures/two-phones-one-herd-beside-design.png)

Both camps in brown, a tag that was used twice, the first tag, and what Ben sees after Anna answered:

![Both camps, the tag question, the first tag and the answer on Ben's phone](pictures/two-phones-one-herd-answers.png)

A very small phone with large letters:

![The news, a question and the first tag on a small phone](pictures/two-phones-one-herd-small.png)

## Where to look

What the farm knows, without any screen:

- `stockman/lib/farm/news.dart` works out what is news for someone.
- `stockman/lib/farm/answers.dart` saves an answer, and refuses one that comes too late.
- `questions.dart` beside them finds what two phones disagree on. That was built before.

The screens, in `stockman/lib/screens/together/`:

- `signal_sign.dart` is the cloud.
- `what_changed.dart` is the green line, its list, and the news with OK.
- `question_cards.dart` is the list of questions, and `question_sheet.dart` is one question.
- `camp_of.dart` shows one camp, or both.
- `first_tag.dart` is the first tag.

The sentences are in `stockman/lib/screens/words/`, in `news_words.dart` and `question_words.dart`.

## How it was tested

All 697 tests of the app pass, and one is skipped because it needs the real online service. Of these, 43 are for this part:

- Two phones and a stand-in for the online service. Both lose signal, both change the same thing, and either phone is the first to come back.
- Both answer at the same moment. One answer counts on both phones, and the other person is told.
- Someone answers late, tries without signal, waits, or moves the group again while the question is open.
- As farmer, foreman and worker. A worker is not asked, and sees both camps.
- When the phone can't save, the news stays.

Seventeen faults were put in on purpose, one at a time. The first time the tests caught fifteen. The other two got a test of their own: a cloud on a farm that is only on one phone, and "From" with the camp that the other person had chosen. After joining this with the new Work page, one more slipped past, a worker who is asked. The rule for who is asked stood in three places. Now it stands in one, and all seventeen are caught.

Not tried on real phones, nor with the real online service.

## What I decided

- **You can only answer with signal.** The phone first looks whether someone else was faster. So two answers can only cross when both are given in the same few seconds.
- **There is no Undo after an answer.** Choosing wrong is put right by moving the group again.
- **What you have seen is kept as a small record.** So it stays put away after the app is closed, and each person has their own. It never shows in a history.
- **The questions stand on the Work page and on what they are about,** a group or an animal. The Farm page only shows the green line and both camps, so it stays clean.
- **The design's line "You had no signal since 13:08" is left out.** The phone does not remember that when the app was closed in between.
- **The heading says "To answer"** where the design had "You both changed this", because a third person can read it too.
- **After a long time without signal the list stops at 20 changes** and says how many more there are. The history has them all.
- **The history of a group now says who did it,** when more than one person is on the farm.

## Still open

- Under Done on the Work page, a move that two phones disagree on can say "from" with the camp the other person chose. The group's own history and the news say it right.
- Try it with two real phones and the real online service.
- A new colour of tag, a new name and changes in the medicine list are not told as news. They seemed too small.
