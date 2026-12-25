---
title: Fix an animal, and what was recorded of it
summary: On the card of an animal you put its details right, take back an earlier entry, or move a treatment to the right animal.
updated: 2026-12-25
---

# Fix an animal, and what was recorded of it

Two pieces of round A, as you settled them on 25 December: [the drawing](../design/mockups/2026-12-25-animal-card-settled/README.md).

## What it does

**The card stays calm.** Only **Add** stands there, where the breed, birth date, mother or father is missing. The small buttons are underlined words.

| You tap | Then |
| --- | --- |
| **Fix details** | Every line gets **Change**: kind, breed, born, mother, father and tag colour |
| **Change** or **Add** | The choices open below the line. You see "Was Cow, now Heifer", and the button says **0017 is a heifer** |
| **Fix history** | Every entry that can be put right gets **Wrong** |
| **Wrong** | It asks what is wrong: Wrong animal, Filled in wrong, Did not happen or Entered twice |
| **Wrong animal** on a treatment | "Which animal was treated?" Tags that look alike come first. **Move it to 17** takes the medicine, dose, day, check and slaughter date along |
| Press and hold a line | Opens it at once |

After saving, the card stays open with **Undo** at the bottom. An entry that was taken back stays in the history, crossed out, with the reason.

![The calm card](pictures/animal-card-calm.png) ![Changing the kind](pictures/animal-card-kind.png) ![Moving a treatment](pictures/animal-card-move.png) ![After moving](pictures/animal-card-moved.png)

## What the app watches

- **A slaughter date never goes quietly.** "No slaughter until 18 Jan goes too" stands above the button. The date of another dose stays.
- **A dip or a purchase is one record for many.** The button then says **Take it back for all 3**.
- **What something later builds on is refused,** such as a birth whose calf was weighed.
- **An animal is never its own mother,** nor the calf of its own calf. A mother that was born later gives a warning.
- **A birth date can be only a year or a month.** The app makes up no day.
- **Weights and doses of a session** are still changed in their session. The card opens it.
- **Farmers and foremen** may do all of this. A worker takes back only their own work of that day.

## Where to look

- `farm/details.dart`: what can be put right, and what it saves.
- `farm/undo.dart`: taking back, moving and putting back.
- `screens/herd/fix/`: the two parts of the card.

## How it was tested

The computer ran every test of the app and all passed, with about 40 new ones. They cover each detail changed and undone while 17 stays as it is, a treatment that moves from 0017 to 17 on two phones in both orders, a phone that can't save, and small phones with large letters. A new example farm shows that these records still open in later versions. Not tried on a real phone yet.

## What I decided

- **A medicine that was typed with a wrong treatment stays in the list,** as soon as something else used it.
- **Undo after moving** crosses the treatment out on 17 and lets it count on 0017 again. Both histories show it.
- **The tag number still changes with New tag.** Only its colour stands here.
