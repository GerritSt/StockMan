---
title: "Design round 32: settings in the place of the profile"
summary: Three working versions of the settings page, in English and Afrikaans, for a farmer and a worker.
status: active
share: false
updated: 2026-12-26
---

# Design round 32: settings in the place of the profile

**Reviewed on 26 December 2026.** [The result](#result) is below. He asked on 26 December 2026 to "change the your profile page to the settings page. And it should be seen in such a way that a farmer would understand it", and said yes to [the plan](../../../../tasks/2026-12-26-design-settings.md) with a thumbs-up. Open [index.html](index.html) in a browser. Design only. It does not approve building.

## The job

Open Settings with the gear, change the language, find out where your records are, give the farm another name, find where you would sign out, and see the page as a worker.

| Version | How it works | Good for | Costs |
| --- | --- | --- | --- |
| **1 One list** | Every line on one page, in five parts with a heading. Your details fold open below your name, as today | Closest to what is in the app, and like the settings of a phone | 11 lines, so the farmer has to scroll |
| **2 Large blocks** | Six blocks on one screen. Each says what it is and how it stands now, and opens a page or sheet of its own | Everything at one glance, with large places to tap | One tap more for most things, and your details are a page instead of folding open |
| **3 In sentences** | "You are Anna, the farmer of Sample Farm." The underlined words can be tapped | Reads like someone telling you how things are | Nothing else in the app works like this, and there is more to read |

![One list](1-one-list.png)

![Large blocks](2-large-blocks.png)

![In sentences](3-in-sentences.png)

## The same in every version

- The gear stands at the top right, where the round letter or photo stands now.
- The same things can be done, with the words of the plan in both languages. New words are marked in [src/words.js](src/words.js).
- A worker sees no line that they can't change: not the name and photo of the farm, and not the Excel file.
- People, medicine, the Excel file, another farm and Talk to us open or say that they work as they do today.

## Suggested to Gerrit

**Large blocks, for farmers.** Someone who isn't used to settings pages sees all of it without scrolling, and the blocks look like the groups on the Farm page. His own pick and what suits farmers are asked apart.

## Checked

A script pressed every button in all three versions, in both languages, as a farmer and as a worker, and did the six jobs. No error, and no word without Afrikaans. Every version was drawn at 360 and 320 wide to see that the words fit. The pictures come from that drawing program, with another font. **Not tried in a real browser or on a phone,** because this session has none that can open the page.

Change a file in `src/`, then run `python3 build.py` there.

## Result

**Reviewed by Gerrit on 26 December 2026.**

| Work with | Looks | For farmers |
| --- | --- | --- |
| One list | Large blocks | Large blocks |

> refine the actual button looks. I don't think the outline is needed for the button Your details.
> Also the Join a farm translates to Sluit aan by n plaas.

**What follows.** Large blocks, because this page is for farmers. [Round 33](../2026-12-26-settings-blocks/README.md) gives them a finer look and takes over what makes One list quick for himself.

**Broken on purpose.** In sentences broke "one familiar feel", and he passed it over. Large blocks gave up the account that folds open, which he picked in round 24. Round 33 brings it back.
