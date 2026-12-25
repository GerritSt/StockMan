---
title: Brand, castrate and dehorn
summary: Three more jobs in a session, each with one button that names the job and the tag.
updated: 2026-12-25
---

# Brand, castrate and dehorn

The **Columns** you picked on 25 December in [round 22](../design/mockups/2026-12-25-calves/README.md), with all three jobs. Everything around them stays as it was.

## What it does

- **Start a session** shows ten jobs now. **Brand** asks the mark of the farm, one to three letters or symbols, and whether it is a brand or a tattoo. The app remembers it for the next time.
- **In the popup** each job has its own button: **31 is branded KB3**, **032 is castrated**, **032 is dehorned**. One tap saves one job. The last one closes the popup.
- **Each animal is only asked what fits.** Castrate is for bulls and bull calves. A cow is not dehorned. An animal that was branded, castrated or dehorned before says so, and is not asked again.
- **A castrated bull is a steer from then on.** A bull calf becomes a steer calf.
- **Skip** and **Change** ask for a reason, as for every job. For dehorning, **No horns** is one of them.
- **Change the mark** stands under the three dots. The ones that are done keep the mark they got.
- **The card of the animal, Excel, Word and print** show it too.

![Starting a session with a mark](pictures/crush-start.png) ![The columns](pictures/crush-done.png) ![A bull calf](pictures/crush-bull.png) ![Changing the mark](pictures/crush-change-mark.png)

## Where to look

- `farm/jobs/once.dart`, `brand.dart`, `castrate.dart` and `dehorn.dart`: the jobs.
- `farm/sessions.dart`: the mark of a session.
- `screens/work/mark_field.dart`: typing the mark.

## How it was tested

The computer ran every test of the app and all passed, with 20 new ones. They cover two quick taps, a phone that can't save, a wrong tap taken back, a session that is thrown away, small phones with large letters, and paper with ten jobs. A new example farm shows that these records still open in later versions. Not tried on a real phone yet.

## What I decided

- **There is no Save for all three together.** These jobs can't be undone on the animal, so each has its own tap.
- **A calf of which nobody knows the sex** can be castrated. It is a male from then on.
- **With more than seven jobs the letters on paper are smaller,** so that no word breaks in two.

## Still open

- **For Ignus:** does the farm brand or tattoo, with one mark or more?
