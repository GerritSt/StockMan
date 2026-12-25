---
title: "Design round 30: how the camera opens"
summary: Three ways for the camera to open, each with a first time and a later look, and one small way to reach it from every page.
status: active
share: false
updated: 2026-12-25
---

# Design round 30: how the camera opens

**Gerrit picked Full screen, reached from the top** ([result](#result)). Open [index.html](index.html) in a browser. Design only. It does not approve building.

**Why.** In [round 29](../2026-12-25-show-stockman/README.md#result) Gerrit didn't approve how the camera opens: "the first time you open it vs the next times should probably be different", and it should be reached "from all over the app, but it should not take to much extra visual space". He didn't say what was wrong with the look, so these three differ from it and from each other.

## How it opens

| Version | The first time | After that | Costs |
| --- | --- | --- | --- |
| **1 Window** | A sheet over the page, with three pictures of what it is good for | The camera in the same sheet. The page he was on stays behind it | The picture is smaller than the screen |
| **2 Full screen** | Large words over photos that change: a label, a page with weights, an animal, anything else | Only the camera and three signs | The signs have no words. The page he was on is gone from sight |
| **3 Photo page** | A page with four examples | The camera on top, and his earlier photos with where they went | The busiest of the three |

**Suggested: 1.** It works like the other sheets in the app, and the farmer sees that his work is still there.

**The first time also asks the permission** to send photos, in the same step. So there is no second question. The app needs the full [message from the plan](../../../plans/stages/3-beta/photo-helper.md#what-the-farmer-is-told) there, with the name of the company.

## Reaching it from everywhere

- **On main pages and what lies under them, such as a group,** it stands in the bar at the bottom, in words. The bar doesn't get higher.
- **On every other page** it is one small sign in the corner at the top, in the header that is there already. It opens ready for that page: the label at a new bottle, the page at weighing, and the animal on its card.
- **Words where the typing starts** show it the first time in a job. They go away once he has used them.

**Where this pulls apart:** the corner sign has no words, because words there would take the space he asked to save. The bar teaches the sign, and the words in a job come first. It is Gerrit's own favourite place from round 29, beside his pick for farmers.

## Asked

- Which opening would suit farmers best, and which one does he like most himself?
- Is the bar with the corner sign right?
- Should it also keep photos that it can't read? This idea is Claude's, and he hasn't answered it yet.
- What should change?

## Broken on purpose

Full screen breaks "words on actions, not only icons" after the first time.

## Result

**Reviewed by Gerrit on 25 December 2026.** **Full screen,** for farmers and as his own favourite. The bar with the corner sign: **No.** Keeping photos that can't be read: **Yes.**

> I think the button should be at the top, it should have some alternate effects on the icon to show it is not for regular photos such as maybe a twinkle or start around the camera. Then also we can refine the photos and the help page for this, currently the photos and message is a bit to much AI generated.
>
> Then I think the contextual meaning inside of these photos ultimately decides that action that should be taken. We need some system that can easily adjust for dynamic information that could be presented through the photo. Meta data of the photo is also very important. What kind of photos could present itself and how will we handle them

**What follows.** The place at the top replaces the bar of round 29. The sign, the photos, the words and what a photo leads to go into [round 31](../2026-12-25-what-a-photo-says/README.md) and the [plan for the kinds of photos](../../../plans/stages/3-beta/photo-kinds.md).

**Tried.** He opened all three, took a photo and saved it in Full screen, and opened it there a second time.

## Checked

A program went through all five things to try in all three versions, and through four kinds of photos, without an error. The screens were looked at as pictures of 390 and 320 wide, made by a program that is not a browser. **No real phone or browser has shown the page before Gerrit,** and nobody has seen the moving words.

The farm and the cow come from a photo by the [U.S. Department of Agriculture](https://www.flickr.com/photos/usdagov/8433750688), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). The rest is drawn, and all names and numbers are made up.
