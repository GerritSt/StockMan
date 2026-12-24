---
title: "Design round 17: the last changes for Ignus's version"
summary: More tag colours and eight parts everywhere, what a medicine label says, and a first page for a visit of the vet, in 4 steps.
status: draft
share: false
updated: 2026-12-24
---

# Design round 17: the last changes for Ignus's version

**Reviewed by Gerrit on 24 December 2026.** Every step was good, and the whole design may become the final one for Ignus. It starts from [round 16](../2026-12-24-third-review/README.md) and [Gerrit's answers](../2026-12-24-third-review/README.md#result). Open [index.html](index.html) in a browser. Design only. It does not approve building.

**The screens drawn here are the final design for Ignus's version.** Gerrit may add profiles for farmer, foreman and worker to it, see [the result](#result). Those screens come in a round of their own.

![The review](1-the-review.png)

## What is new

| Gerrit asked for | Now | For Ignus's version |
| --- | --- | --- |
| A plus beside the tags for other colours | It offers orange, red, pink, purple, brown, black and grey. An added colour stays in the row, wherever a tag colour is asked. Excel lists know the same colours in English and Afrikaans | Yes |
| Eight parts for the breed | The only way to say a breed, everywhere it is asked. One tap makes all eight parts one breed. A second breed takes half. **Clear** starts again | Yes |
| Research on how medicine products look | A product can also keep the youngest age, the most in one place, the registration number and “not for pregnant animals”. They are optional and stay out of the way. The app then says “Give it in 4 places, at most 15 ml in each” or “Not for pregnant animals. 0021 is in calf.” **See it** shows what was copied from the label | Only the dose, the youngest age and the days no slaughter |
| From the same research, not asked for: a vaccine can also have days no slaughter | A new vaccine asks for the days, and 0 is typed when the label has none. The date shows before the vaccine is confirmed and in the herd list after the session is finished | Yes |
| How to document a visit and a report of the vet | **Vet's visit** on the Work page: which vet, what was done, which cattle, what the vet said, medicine given and the report. The report is a photo taken now, or “comes later”, and then it waits under Needs attention. It shows on each animal and under Done | No, with the other jobs after 4 January |

![More tag colours](2-more-tag-colours.png) ![Eight parts](3-eight-parts.png)

![A dose that fits the animal](4-a-dose-that-fits.png) ![The label](5-the-label.png)

![A visit of the vet](6-a-visit-of-the-vet.png) ![The report still to come](7-report-still-to-come.png)

The [research on labels and vet visits](../../../research/medicine-and-vet-visits.md) has the sources.

## Rules the app needs too

- A breed is kept as exact shares that make one whole. A calf can have shares smaller than one eighth. They are kept exactly, never rounded to eighths.
- “Not known” is a part of its own. An animal with no breed at all is not the same as an animal of a mix nobody knows.
- Medicine the vet gave keeps an animal from slaughter in the same way as the farmer's own, and is confirmed in the same way.
- What a label said is copied by the farmer. The app never adds a limit of its own.

## Extra details from a farmer's own list

**A detail StockMan does not know keeps the farmer's own name and value.** It shows on the animal and goes along in an export. The app does not calculate with it, because it can't know what it means. This was seen and marked yes in round 16.

**There is no storage for every possible kind of detail in advance.** Fields nobody uses make the app harder to use and would be guesses. Rain and feed are not details of one animal but of a camp or a group on a day. The agreed list of [livestock activities](../../../research/livestock-activities.md) has them after launch, when a farmer asks for them. The [farm record](../../../architecture/farm-record.md) can take a new kind of record later without changing the old ones.

## Still open

- **A wrong breed found later.** Gerrit does not want a breed to be changeable, so no screen offers it. Proposed for later: a correction with a reason, which keeps the old value, the same as for a weight.
- A forgotten password.
- Pregnancy results of a vet, animal by animal. They can go into a session with the job Pregnancy. The two are not joined yet.
- How a vet and a farmer really exchange a report. No South African source was found, so ask Ignus in January.

## What was checked

All 4 steps and the settled steps they touch were run in desktop Chromium at 1366 by 640, 390 by 844 and 320 by 600 pixels, without errors or cut-off text. Coming back with the answers of round 16 and saving were tried with a stand-in for the shared page. A session with a vaccine of 21 days was run from start to finish at 390 by 844 only. Nothing was tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).

## Change one part, reach every screen

The parts are in `src/`. Change a part there and run `node src/build.mjs`.

## Result

Reviewed on 24 December 2026, 10:01.

| Step | Mark |
| --- | --- |
| More tag colours, and eight parts | Good |
| What a medicine label says | Good |
| A visit of the vet | Good |
| The whole design: may this become the final design for Ignus? | Yes, with my notes |

There were no notes on the page. The same morning Gerrit wrote two comments that touch the screens, on a separate page about how the app is built.

- On profiles for farmer, foreman and worker: “We might need to include this before the 4th Jan mvp for Ignus. We can start the designing for it.”
- On two phones with one herd: “Would in session bluetooth connection not solve this? a session could almost be like a Spotify Jam, where different people can join and make edits”

**Not answered yet:** the wider limits for an unusual weight after 30 days, a [proposal](../../../research/weight-estimates.md#a-simple-rule-for-the-first-version) made after these screens. They did not ask about it.
