---
title: Stage 1 · What to build for Alpha
summary: What the eight checks still need from the app, what the agreed screens add and what can wait.
status: draft
share: true
updated: 2026-12-23
---

# What to build for Alpha

**Closed on 23 December 2026.** Alpha ended without its phone test. What was not built is settled with the [field MVP](../2-field-mvp/field-mvp.md#left-over-from-alpha).

**Chosen by Gerrit on 22 December 2026:** group 1 first, with the eight checks as written. He approved the [code design](alpha-code-design.md) and tasks the same day. **Group 1 was built the same day.**

**Changed by Gerrit later that day.** He saw that the app did not look like the agreed design. He said yes to building the look and the first six rows of group 2 before the phone test. This list had compared behaviour and missed the look. That is built too, and the new version is ready to be tested. Home, session editing and custom activities with several fields still wait. The tables below show the app before that work. They compare it with the [agreed Alpha design](../../../design/brief.md) at [cf6632b](https://github.com/GerritSt/StockMan/tree/cf6632b).

**First order.** Build group 1, then put the app on the phone. The app failed one of the eight checks then, and one screen repaired it.

## Where the app stands

| Check | In the app today | Still needed |
| --- | --- | --- |
| A1 Prepare a list | Demo has Sample Farm / Ridge with 0017 and 17. | Phone check |
| A2 Tell the tags apart | Full tag, colour, group and ID are shown. An exact tag comes first in a search. | Phone check |
| A3 See the weight before saving | Save names the tag but not the kg. | **Build** |
| A4 Never record a dose by itself | **Fails.** A second tap on Save weight records a vaccination. | **Build** |
| A5 Reopen with no signal | Saved work reopens from the phone. Covered in part by tests. | Automated test, phone check |
| A6 Find the open job, keep a skip apart | Outstanding filter and skip reasons exist. | Automated test, phone check |
| A7 One dose, right batch | Product and batch show before confirming. | Automated test, phone check |
| A8 Matching workbook | Excel export exists. | Automated test, phone check of the save window |

**How A4 was found.** After a weight is saved, the vaccination form opens by itself with its Confirm button in almost the same place. In a temporary widget test, two taps at the same point recorded 348.5 kg and one dose. It happened at 320, 360, 390 and 412 pixels wide, with 0.1, 0.3 and 0.7 seconds between the taps. The test used the Roboto font without a keypad. It has not been tried on a phone. Development uses the same recording screen as Demo.

## 1 · Needed for the eight checks

| Work | What changes for the tester | Difficulty |
| --- | --- | --- |
| [Animal page](../../../../tasks/2026-12-22-animal-page.md) | Picking an animal shows its jobs, with weighing ready to type. The page stays on 0017, and a dose has its own step. Leaving with an unsaved entry asks first. | Medium |
| [Exact weight on Save](../../../../tasks/2026-12-21-weight-confirmation.md) | The button reads **Save 348.5 kg for 0017**. | Small |
| [Restart and export test](../../../../tasks/2026-12-21-restart-export-proof.md) | Nothing visible. It checks both workbooks of the rehearsal after a restart. | Small |

The tasks follow the job list and open checks agreed on 22 December 2026, so the screen is built once. The saved record format does not change.

## 2 · Agreed screens the checks do not need

Farmer value is a judgement. No farmer has tried these yet.

| Work | Farmer value | Difficulty |
| --- | --- | --- |
| The look: colours, StockMan header, ear tags and a large weight box | High. It is what was agreed, and the tag is easier to recognise. | Medium |
| Read the bottle back in large type before Start, with a tick | High. One typing mistake reaches every animal. | Small |
| Marks and words for every job in the list, outstanding cattle first, skipped cattle counted apart | High with a long list | Small |
| Correct shows the old and new value, and Do now on a skipped job | Medium. The app can already correct both, with a reason. | Small |
| Fixed activity order | Low. Today the order follows the taps. | Small |
| Finish leads, with export after it | Medium. Both exist, under Review and export. | Small |
| Home shows open sessions first | Medium. Activities already lists and resumes them. | Medium · [deferred task](../../../../tasks/2026-12-21-home-session-entry.md) |
| Edit or discard an open session | Medium | Large. Needs new kinds of saved record and tests that older sessions still open. |
| Custom activity with several fields | Medium | Large. Changes the form and result formats. |

**The first six are built**, in three tasks: [look and animal page](../../../../tasks/2026-12-22-agreed-look.md), [cattle list and finish](../../../../tasks/2026-12-22-cattle-list-finish.md) and [three setup steps](../../../../tasks/2026-12-22-three-step-setup.md).

## 3 · After Alpha

Printing and Word come straight after. The expiry date and its warning come with the [field MVP](../2-field-mvp/field-mvp.md).

## The trade-off

A changed app needs all eight checks again. Building the follow-up first saves one repeat of the rehearsal but delays the first one. Gerrit chose this.

Back to [what Alpha is](alpha.md) or [how it is tested](alpha-testing.md).
