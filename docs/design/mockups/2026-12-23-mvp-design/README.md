---
title: Round 13 · The MVP design
summary: All reviewed rounds joined into one app for the first farm version, in 12 parts to go through.
status: draft
share: false
updated: 2026-12-23
---

# The MVP design

**Built 23 December 2026. Taken further in the [guided review](../2026-12-24-guided-review/README.md).** One app that joins the reviewed rounds 8 to 12. It covers all [17 jobs](../../common-activities.md) of the [first farm version](../../../plans/stages/2-field-mvp/field-mvp.md). Design only, no build approval.

Open [index.html](index.html) in a browser. A list beside the phone leads through 12 parts. Each part puts the phone where it starts and says what to try. Every part can be marked and commented on. All cattle and people are made up.

| Part | Comes from | Jobs |
| --- | --- | --- |
| 1 · The farm page | [Round 11](../2026-12-23-home-and-groups/README.md) | |
| 2 · Start a session | [Round 8](../2026-12-23-whole-session/README.md) | |
| 3 · Record in a session | [Rounds 7](../2026-12-23-many-jobs/README.md) and [8](../2026-12-23-whole-session/README.md) | Weigh, vaccinate, ear tags, condition, pregnancy, inspect, deworm |
| 4 · Skip, correct and finish | [Round 8](../2026-12-23-whole-session/README.md) | |
| 5 · Find an animal | [Round 10](../2026-12-23-cattle-in-and-out/README.md) | |
| 6 · One animal, any time | [Round 9](../2026-12-23-one-animal/README.md) | Treat, new tag, missing, death |
| 7 · Birth, buy and sell | [Round 10](../2026-12-23-cattle-in-and-out/README.md) | Birth, buy, sell |
| 8 · Groups and camps | [Round 11](../2026-12-23-home-and-groups/README.md) | Move |
| 9 · Dip and count | [Round 11](../2026-12-23-home-and-groups/README.md) | Dip, count |
| 10 · What needs attention | [Rounds 10](../2026-12-23-cattle-in-and-out/README.md) and [11](../2026-12-23-home-and-groups/README.md) | |
| 11 · No signal | [Round 12](../2026-12-23-no-signal-two-phones/README.md) | |
| 12 · Hand over a session | [Round 12](../2026-12-23-no-signal-two-phones/README.md) | |

Screens: [farm and work](1-farm-and-work.png), [a session](2-session.png), [one animal and the herd](3-animal-and-herd.png), [groups](4-groups.png), [no signal](5-no-signal.png), [handing over](6-hand-over.png).

## New in this version

- **What the other person changed.** When a phone has signal again, a line under the title says, for example, **3 changes by Ben, 1 to answer**. Tapping it shows what both changed, with the question to answer, and what the other person did, with the time. It also says how many of your own records were sent. The line stays until someone taps **Seen**.
- **The other phone gets the same line** about the records that came in late.
- **New group, new name and reminder** are now part of the history, so they show up there too.
- **Following a session.** With signal on both phones, someone else's open session shows how far it is now. Without it, it shows the time of the last news.
- **Only the small sign** is left for no signal.

## To agree

The page asks for a yes or no on these. Until he answers, the agreed rule stands.

| The design does this | Agreed before |
| --- | --- |
| One person records in a session, the other can follow and take over. Several people in one live session comes after the MVP. | The first half, in [decision 0010](../../../adr/0010-shared-herd-handover.md). The second half is read from his last review. |
| A session can finish with cattle not done. They are skipped with one reason. | Every job is first done or skipped by hand |
| A dose ticked by mistake goes back to not given, with the reason | It becomes a skip with a reason |
| A weight more than 12% from what is expected must be typed twice | Nothing. The limit is an example. |
| Cattle in a session are listed by tag, and **To do** hides those that are done | Cattle still to do come first |
| White background, or the cream of his original app. The page can switch. | Cream |

## Assumed until Ignus answers

Gerrit will ask Ignus around 4 January 2027. The design uses these answers until then:

- Two groups can share a camp.
- An animal that is kept apart gets its own group.
- The farm's cattle list shows no groups, so they are sorted once in the app.
- The farm has one chute, so one person records in a session.
- The reasons, problems and causes to choose from are the common ones.

## Not drawn

Statistics, which come next. Signing in, inviting the second person and loading the cattle list. The Excel, Word and printed pages themselves. A failed save is drawn in [round 12](../2026-12-23-no-signal-two-phones/README.md) and works the same here, without a button to try it. The gaps listed in each round still stand.

## Result

No marks. It was taken further in the [guided review](../2026-12-24-guided-review/README.md) of 24 December, which asks about these parts too. Gerrit said that the phone on the page was too tall: “I have to scroll my laptop screen each time to see the phone screen”. The page now keeps the whole phone in view beside the questions.

## What was checked

What every part asks to try was run in desktop Chromium at 390 by 844, 375 by 667, 320 by 600 and 1280 by 900 pixels, without errors or cut-off text. The cream background was run at 390 by 844. The two-phone cases of round 12 were run again here, except the failed save. Saving and loading the marks was tried with a stand-in for the shared page. It has not been tried on a phone, on two real phones, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).
