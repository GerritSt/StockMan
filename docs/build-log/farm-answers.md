---
title: Checks and report
summary: The app notices an odd weight or dose, sees when two phones disagree, and sums up a session once for Excel, Word and print.
updated: 2026-12-24
---

# Checks and report

## What it does

Three things that the pages will show. None of them has a page yet.

**Checks.** A short line before something is saved. It never stops the work.

| When | What it says |
| --- | --- |
| A weight far from expected | Far from 305 kg. Read the scale again. It must be typed twice. |
| A dose that goes by weight | 6.5 ml for 334 kg, weighed 12 Nov |
| A calf that is too young | The label says from 3 months. This one is 2. |
| The same vaccine within 14 days | Already had Sample Vaccine yesterday |
| An old bottle | This bottle expired in Dec 2026 |
| Tags that look alike | 0017 is also in the herd |

**Questions between two phones.** Both were without signal, and both moved Group 1, sorted the same cattle, or added the same tag. Then the farmer and foreman are asked, and the first answer counts. Two phones that knew of each other are never asked.

**The session summed up.** Every animal with what was done, skipped, left, corrected or taken back, and why. Excel, Word and print will read this one summary, so they can't say different things.

## Where to look

- `stockman/lib/farm/checks.dart`. The limits stand together at the top. To change 12%, change it there.
- `stockman/lib/screens/words/check_words.dart` has the sentences.
- `stockman/lib/farm/questions.dart` finds what two phones disagree on.
- `stockman/lib/farm/session_report.dart` makes the summary.

## How it was tested

43 new tests, 199 in all, passed on the computer. Among them:

- The weight limits you agreed to, just inside and just outside each one, with nine and with ten animals weighed before.
- One wrong weight among those ten hardly changes what is expected.
- Every question with Anna's phone first and with Ben's phone first, also when both answer differently at the same moment.
- The rehearsal with 0017 and 17 from the design brief. The summary has the same values, the same batch 007 and the same skip.

Seven faults were put in on purpose. The tests found six. A test was added for the seventh, about correcting a weight.

Not tried on a phone or with real cattle.

## What I decided

- **"The age is not known" shows only for calves.** The design says it for every animal without a birth date. Then nearly every cow would get that line at every dose, and nobody would read it any more.
- **A dose is rounded to half a ml, and below 5 ml to a tenth,** because that is what a syringe shows.
- **Cattle that were sorted together on both phones give one question,** not one for each animal.
- **If a tag was added twice and it is one animal,** both histories become one, with the days of no slaughter of both.
- **The question disappears by itself** when someone who saw both moves the group again.
- **An animal keeps the group and camp of that day in an old report,** but shows its tag of today.

## Still open

- The limits come from invented herds. A real list with two weighings would show how often a correct weight is stopped.
- Which dose steps Ignus's syringe has.
