---
title: "Design round 21: the settled card of an animal"
summary: The card that Gerrit picked, with one Fix details button, one Fix history button and moving a treatment to the right animal.
status: agreed
share: false
updated: 2026-12-25
---

# Design round 21: the settled card of an animal

**Settled by Gerrit on 25 December 2026** with his picks and words on [round 20](../2026-12-25-fix-an-animal/README.md#result). This is what gets built. Open [index.html](index.html) in a browser. The three versions of round 20 are still behind a button on it.

## How it works

| Moment | What the farmer sees |
| --- | --- |
| Looking at the card | Every detail in one line, without buttons. **Add** stands only where something is missing: breed, birth date, mother or father |
| **Fix details**, with a small pencil beside the words | Every line gets a **Change** button, in words. The button itself becomes **Done** |
| A line that is open | The choices, then "Was Heifer, now Cow" and one button that says what will be saved: "0017 is a cow". Undo stands at the bottom |
| **Fix history** | The same for what was recorded. Every line gets **Wrong**, which asks what is wrong |
| Press and hold on a line | Opens that line at once. It is a shortcut, never the only way |
| A plain tap on a line | Changes nothing. The button in words moves a little, so the eye goes there |

![Fix details](1-fix-details.png)

## A treatment on the wrong animal

Asked "should the app offer to move it to the right one?", Gerrit said on 25 December 2026: "Yes, offer to move it".

1. **Fix history**, then **Wrong** beside the treatment, then **Wrong animal**.
2. "Which animal was treated?" The tags that are easily mixed up stand first, such as 17 for 0017. Any other tag can be typed.
3. The page says what goes along: the medicine, the dose and the no-slaughter date. One button: **Move it to 17**. Or **I don't know, only take it back**.
4. 0017 shows the treatment crossed out, with "Moved to 17, wrong animal". 17 shows it on the day it was given, with "First put on 0017 by mistake", and has the no-slaughter date.

![Move a treatment](2-move-a-treatment.png)

Moving is one save. So the date never stands on both animals or on neither. The dose stays as it was given. The app doesn't work out another one.

## The small buttons

Drawn first as buttons with a border. Gerrit on 25 December 2026: "Nearly. Maybe keep it that simple minimal button you showed earlier". So **Fix details**, **Fix history**, **Add**, **Change**, **Close**, **Wrong** and **Done** are plain underlined words, without a border or a fill, as in version 1 of round 20. The place to tap stays 48 high. Only the button that saves is a full button.

## Rules

- A farmer and a foreman may do all of this. A worker only takes back or moves their own entry of that day, and sees no Fix details.
- An entry that something else builds on can't be taken back. The app says why in one sentence.
- A weight or dose of a session is changed in that session, which one button opens.
- What covers more cattle, such as a dip, says how many before it is taken back.

## Checked

All four jobs of round 20 were run through on the page at 360 and 320 pixels wide, with press and hold and with moving the treatment to 17: 4 of 4 done, no errors, nothing wider than the screen.
