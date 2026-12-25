---
title: "Design round 28: the photo helper"
summary: Three ways to check what the app read from a photo of a page with weights or a medicine label, before it is saved.
status: active
share: false
updated: 2026-12-25
---

# Design round 28: the photo helper

**Gerrit picked Beside** ([result](#result)). He agreed on 25 December 2026 to draw three versions of [the plan](../../../plans/stages/3-beta/photo-helper.md). Open [index.html](index.html) in a browser. Design only. It does not approve building.

**The job.** Three invented photos: a notebook page with 12 weights, a medicine label, and a gate that belongs nowhere. On the page one weight has a smudge on it, one says 43 kg for a cow of 398 kg, and one tag is not in the herd. **One more weight is misread and nothing marks it,** a different one in each version, because that is the real danger. On the label the batch can't be read, and the days no slaughter are always typed.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 Beside** | The photo on top, what was read below it in the forms that exist. The photo moves to the line that is tapped | Works the same for every kind of photo, also a full or messy page | The eyes go up and down between photo and list |
| **2 On the photo** | What was read stands on the farmer's own page or label. A tap changes it | Each number stands beside what the farmer wrote | Needs empty space on the page, and a photo that is fairly straight |
| **3 One by one** | One weight or field in large letters, under that piece of the photo | Nothing is skipped, and it reads easily | A tap for each line, so 12 weights take at least 13 taps |

## The same in every version

- **Take a photo** is the ninth button on the Work page. The question about sending comes once for the farm, before the first photo.
- The app says what it thinks the photo is, with Change. When it doesn't know, it asks. Something else is not saved.
- The same questions with the same answers, and the same number pad. Open questions can wait under Needs attention.
- A photo without signal waits there too, and is read later.
- All of it can be taken back under Done, with the photo beside it.

## Asked

- Which one would suit farmers best?
- Which one does he like most himself?
- What should change?

The page also saves which steps he finished in each version, such as finding the wrong weight.

## Result

**Reviewed by Gerrit on 25 December 2026.** **Beside,** for farmers and as his own favourite.

> This seems workable for farmers. I just think the take potos is not necessearly correctly placed or named. This should somehow show to the farmer that he can use this photo function for anything visual, any help he needs that he can see. Maybe these things should be reminded  in activities as well that the camera can for example be used for vaccine products or weighing or importing old notes etc.

**What follows.** The way to check is settled. The name, the place and the reminders inside activities go into [round 29](../2026-12-25-show-stockman/README.md).

**Broken on purpose.** On the photo has its own way to show and change values, against "one familiar feel". One by one hides the list until the end, against "one thing in focus, without leaving the list". He passed over both.

**Not seen.** The page kept which steps were done. He saved the weights in Beside, but the weight that was read wrong was not repaired in any version. So this round doesn't show whether people notice such a mistake. That stays a question for the trial and for Ignus.

## Not in this round

The camera itself, the same button at Add a product and at the bottle of a session, and switching the helper off on the profile.

## Checked

A program went through all seven things to try in all three versions without an error, also saving with questions open and taking back. The screens were looked at as pictures of 390 and 320 wide, made by a program that is not a browser. **No real phone or browser has shown the page before Gerrit.** No AI read anything, so this says nothing about how well one reads.
