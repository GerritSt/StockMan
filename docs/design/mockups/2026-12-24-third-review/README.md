---
title: "Design round 16: the third guided review"
summary: Three ways to record a breed, the herd list with its columns back, a new way to add cattle, doses from the label and checks that fit the animal, in 9 steps.
status: draft
share: false
updated: 2026-12-24
---

# Design round 16: the third guided review

**Reviewed by Gerrit on 24 December 2026.** Every step was good or yes, and the whole design close. What followed is in [round 17](../2026-12-24-fourth-review/README.md). It starts from [round 15](../2026-12-24-second-review/README.md) and [Gerrit's answers](../2026-12-24-second-review/README.md#result). Open [index.html](index.html) in a browser. Design only. It does not approve building.

It asks about 9 steps, only what is new or changed. Everything else is settled and can still be opened under **All steps**.

![The review](1-the-review.png)

## The choice: how to record a breed

Gerrit asked for a comparison. All three open from the same button, and the picked one is then used in the other steps.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| 1 Pure or cross | The main breed, then **Pure** or **Cross**, and what it is crossed with if known | Quick beside a race. Closest to how registers and buyers say it | Shares of an older cross are not known |
| 2 Father and mother | The breed of each parent. The app works out the shares | Exact for cattle born here | Parents of bought cattle are often not known |
| 3 Eight parts | A bar of eight blocks, moved with plus and minus | Any mix, seen at a glance | The most taps, and it asks for shares few farmers may know |

**Suggested: version 1.** The app then works out the shares when a calf is born. The [breed research](../../../research/breed-records.md) says why.

![Pure or cross](2-pure-or-cross.png) ![Father and mother](3-father-and-mother.png) ![Eight parts](4-eight-parts.png)

## Changed after round 15

| Gerrit asked for | Now |
| --- | --- |
| The herd list with column names that sort, and a filter button that only filters | Tag, Kind, Group and Weight are back as headings. A tap sorts, a second tap turns it around. **Order by** is gone from the filter |
| The big tag with easy details to tap | One page. The breed, the tag colour and the kind sit around the big tag and stay as they are for the next one. No page of questions before it |
| Three dots, and a floating plus to add cattle | Three dots on **Herd** hold New group and New camp. **Add cattle** floats above the list and shrinks to a plus while scrolling |
| A breed that cannot be changed | Once saved it stays. It can only be added where it was unknown. A mistake is put right by **Undo**, or by removing an animal that was just added. A wrong breed found later has no answer yet |
| Where the dose is determined | The dose is copied from the label once, as so many ml each or for every so many kg, and kept with the product. It shows above the bottle check, with **Change** |
| Custom names, and more or less detail in an Excel list | A column can get the farmer's own name and then shows on the animal's card. What is missing is counted under **Not in your list** before loading, and the cattle load without it |
| What happens when a parent is already a mix | The calf gets half of each share of both parents, shown as a bar with the mother's and the father's mix below it. An unknown parent stays “½ not known” |
| No text about signal at the account | Gone |
| The three small jobs under Needs attention | They are at the top of **Work** and tick themselves off |
| A profile photo | A tap on the picture in the profile changes it, also on the farm page |
| A cleaner first look for a reminder | **Custom** first. The day and time open only after a tap |

![Tag after tag](5-tag-after-tag.png) ![The herd list](6-herd-list.png) ![The dose on the label](7-dose-on-the-label.png) ![A calf of mixed parents](9-calf-of-mixed-parents.png)

## Checks that fit the animal

Gerrit: “contextual app decisions and changes make a product feel more premium.” A check uses what the farm already recorded, shows one short line where the eye is, and says why. It warns and asks. It never fills in a dose, and it does not block a record of something that already happened.

| Drawn now | What the farmer sees |
| --- | --- |
| Weight far from what this animal should weigh | The expected weight, and the number typed again |
| Dose more than a quarter off the label for this weight | “Much more than the label. Type it again.” |
| Animal younger than the label allows | “The label says from 12 months. C-11 is 9.” |
| The same product within 14 days | When it was given before |
| Dose worked out from a weight older than 30 days | How long ago it was weighed |
| Pregnancy only for cows and heifers, and only a possible father or mother at a birth | The rest is not asked |

![Checks that fit the animal](8-checks-that-fit.png)

The 25%, 14 days and 30 days are design choices, not veterinary advice. They need a check by a vet or the label before the app relies on them. A check by breed is not drawn, because no source for one was looked for yet. More checks are ranked in [verification](../../../features/verification.md).

## What was checked

All 9 steps were run in desktop Chromium at 1366 by 640, 390 by 844 and 320 by 600 pixels, without errors or cut-off text. Coming back with earlier answers, keeping an old note beside a new one and saving were tried with a stand-in for the shared page. Nothing was tried on a phone, in sunlight or by a farmer. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).

## Change one part, reach every screen

The parts are in `src/`. Change a part there and run `node src/build.mjs`.

## Result

Reviewed on 24 December 2026, 09:26. **Eight parts** is the way to record a breed. Gerrit's words, step by step.

| Step | Mark | What Gerrit wrote |
| --- | --- | --- |
| The breed of an animal | 3 Eight parts | “I think farmers would like the flexibility to add other colors for tags, so a simple plus button next to the tags would suffice. I also enjoy the breed adding concept of the eight parts” |
| Add cattle, tag after tag | Good | |
| The herd list | Good | |
| Groups, camps and adding cattle | Yes | |
| Where the dose comes from | Yes | |
| More or less in an Excel list | Yes | “What I really wanted to know is how the backend will save this data and how the excess data could be used, as some farmers might document things that other don't. Should we just try and create data storage for all type of data points there can be. Feeding, rain fall etc. these type of data? is this for a upcoming product stage?” |
| Checks that fit the animal | Good | “we need to do some research on how medicine product look. also how to document when a doctor comes do work and gives a report” |
| A calf from mixed parents | Yes | |
| The whole design | Close | |

Gerrit marked the whole design close without saying what is missing.
