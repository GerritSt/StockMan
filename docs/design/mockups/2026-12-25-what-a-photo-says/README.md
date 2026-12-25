---
title: "Design round 31: what a photo says"
summary: Three signs for the camera at the top, a rewritten first page and help page, and one photo that leads to several records.
status: active
share: false
updated: 2026-12-25
---

# Design round 31: what a photo says

**Reviewed by Gerrit on 25 December 2026.** Open [index.html](index.html) in a browser. Design only. It does not approve building.

## Result

- **The sign: Ear tag,** for farmers and as his own favourite.
- **What a photo says, with several parts: Nearly.** The words of the first page and the help page: **Nearly.**
- **The place in a photo:** no answer.
- Tried: the camera at the top, the notebook page, and a picture from WhatsApp. The vet's paper and the help page were not ticked off.

> Maybe make the icon a bit smaller so that it has the same visual pallet as the search icon.
>
> Also I think we need to discuss a bit more on how this VLM will actually execute tasks etc. as currently I think we placing the results of what a photo could be to much in a box. Maybe lets determine different stages of the photo helper and talk more on the architecture and design of the actual backend on this. This can be a whole section on its own. I think for first prototype it should be able to identify medicine and also list with cattle tags and potential weights etc.

**What follows.** The sign now has the height and the line of the search sign, here and in the app later. The rest is in [the stages and backend](../../../plans/stages/3-beta/photo-backend.md), to talk through with him.

**Why.** After [round 30](../2026-12-25-camera-opens/README.md#result) he wants the camera at the top with a sign that shows "it is not for regular photos", photos and words that are less "AI generated", and a way to act on what a photo says. The [plan for the kinds of photos](../../../plans/stages/3-beta/photo-kinds.md) goes with this round.

## The sign

| Sign | What it is | Good for | Costs |
| --- | --- | --- | --- |
| **1 Star** | A camera with a star beside it that twinkles when a page opens | What he asked for, and still clearly a camera | Many apps use this star for AI, which he doesn't want to sell with |
| **2 Star inside** | The star in place of the lens | One quiet shape | Looks least like a camera |
| **3 Ear tag** | A camera with a yellow ear tag that swings | Belongs to cattle and to StockMan alone | The busiest of the three |

**Suggested: 3.** It says "not an ordinary camera" without saying "AI". It moves once when a page opens, and not at all on a phone that asks for less movement.

## Photos and words

- **The first page** shows one real photo of cattle and says "Take a photo. StockMan types it in." The changing photos and the slogan are gone.
- **The help page** has no example photos any more. It says in plain words what happens with each kind, and how to hold the phone.
- **The label, the notebook, the vet's paper and the gate are still drawn,** because no real ones may be used yet. Ask Ignus on 4 January for real ones without names of people.

## One photo, several things

A notebook page gives four weights, a lame heifer, a day to dip and a line for the farmer himself. A vet's paper gives results, medicine and a next visit. Each part has its own place, can be left out and opens in place. The days no slaughter are always typed. A photo from WhatsApp asks for the day, because it doesn't come along.

## Asked

- Which sign suits farmers best, and which one does he like most himself?
- Is this the right way to show what a photo says?
- Do the first words and the help page sound right now?
- What should StockMan do with the place in a photo?
- What should change, and which photos are missing?

## Broken on purpose

Nothing in the choices. All three signs stand without words, as he asked, so all three go against "words on actions".

## Checked

A program went through all five things to try, and through six kinds of photos, without an error. The screens were looked at as pictures of 390 and 320 wide, made by a program that is not a browser. **No real phone or browser has shown the page before Gerrit,** and nobody has seen the signs move. No AI read anything.

The cattle and the land come from a photo by the [U.S. Department of Agriculture](https://www.flickr.com/photos/usdagov/8433750688), cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). All names and numbers are made up.
