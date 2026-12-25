---
title: "Design round 20: put right what is wrong about an animal"
summary: Three working versions for fixing an animal's details and taking back an earlier entry, tried with four mistakes on 0017.
status: draft
share: false
updated: 2026-12-25
---

# Design round 20: put right what is wrong about an animal

**Reviewed on 25 December 2026.** [The result](#result) is below. This is round A of the [simple features](../../../plans/stages/2-field-mvp/simple-features.md#2--needs-a-small-design). Gerrit agreed to that plan on 25 December 2026. Open [index.html](index.html) in a browser. Design only. It does not approve building.

## The job

A farmer sees that four things about 0017 are wrong and puts them right on the phone:

1. It is a Bonsmara cow, not an Angus heifer.
2. It was born in September 2021. Nobody knows the day.
3. Its mother is 0009.
4. The treatment of yesterday was given to 17, not to 0017.

All three versions can do all four, with the same details, the same reasons and the same Undo.

## The versions

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Card** | Everything stays on the card that is there today. Every detail and every line of the history opens where it stands, and is saved one at a time | Nothing new to learn. One mistake is fixed in the fewest steps | The card gets longer, and four mistakes are four saves |
| **2 Correct** | One new button, **Correct**, asks what is wrong. One question at a time, then a last look with old and new | The clearest for someone who seldom does it. Hard to change something by accident | The most taps |
| **3 Record** | The animal gets a full page. All details stand open, the old value is crossed out, and one button saves everything | Many corrections at once, such as after loading an Excel list | More on the screen, and a new page instead of the card |

![Version 1](1-card.png)

![Version 2](2-correct.png)

![Version 3](3-record.png)

## Asked

- Which one is best to work with, which one looks best, and which one suits farmers?
- One place for details and for earlier entries, as drawn in all three, or two?
- If a treatment was recorded on the wrong animal, should the app also offer to record it on the right one? Now it is only taken back.

**Settled before the round,** with Gerrit's yes to the suggestions on 25 December: a farmer and a foreman may do this, and a worker only takes back their own entry of that day.

**To settle with Ignus:** whether a month or only a year is enough for a birth date. All three versions allow it.

## Not in this round

The other buttons on the card, such as Treat and Sell, stay as they are and do nothing here. Weights and doses from a session keep their own Change in the session.

## Checked

Each version was run through all four jobs in a browser at 360 and 320 pixels wide: 4 of 4 done in each, no errors, nothing wider than the screen. Tag 17 stays in view as "0017, not 17", because the two are easily mixed up.

## Result

**Reviewed by Gerrit on 25 December 2026.** Version 1, the card, to work with and for looks. Version 3, the full page, for farmers.

> The card looks good. I just think keeping the change buttons available the entire time is visual clutter. Maybe a small pencil button next to details that enables editing. I do think the add button is fine to have as some details are important and the farmer should be reminded to add those. Then also pressing and holding should also enable editing. I just realized that some farmers may really be non technical and then actual words for actions is better and also if its available to easily see and understand

| He said | What it becomes |
| --- | --- |
| Change buttons all the time are clutter | One button, **Fix details**, shows them |
| A small pencil, but words are better for farmers who are not technical | The words, with the pencil beside them |
| Add may stay | It does, only where something is missing |
| Press and hold | Opens the line, beside the button |

On a treatment for the wrong animal he said: "Yes, offer to move it".

Version 3 broke "simple over complete" on purpose. The settled card is in [round 21](../2026-12-25-animal-card-settled/README.md).
