---
title: "Design round 20: put right what is wrong about an animal"
summary: Three working versions for fixing an animal's details and taking back an earlier entry, tried with four mistakes on 0017.
status: draft
share: false
updated: 2026-12-25
---

# Design round 20: put right what is wrong about an animal

**Waiting for Gerrit's picks.** This is round A of the [simple features](../../../plans/stages/2-field-mvp/simple-features.md#2--needs-a-small-design). Gerrit agreed to that plan on 25 December 2026. Open [index.html](index.html) in a browser. Design only. It does not approve building.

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

Not yet reviewed.
