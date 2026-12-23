---
title: "Design round 15: the second guided review"
summary: What is new or changed after the first guided review, in 14 steps. Account, first minutes, profile, breeds, medicine used before, groups on the Herd page and a clearer Excel check.
status: draft
share: false
updated: 2026-12-23
---

# Design round 15: the second guided review

**Ready for Gerrit's review.** It starts from [round 14](../2026-12-24-guided-review/README.md) and [Gerrit's answers](../2026-12-24-guided-review/README.md#result). Open [index.html](index.html) in a browser. Design only. It does not approve building.

It asks about 14 steps, only what is new or changed. The other 19 are settled and can still be opened under **All steps**. Everything drawn on a suggestion is a choice that can still change.

![The review](1-the-review.png)

## New

| Part | How it works |
| --- | --- |
| Account | Name, farm, email and a password of at least 8 characters. The button says what is still missing. Signal is needed once, then StockMan works without it. Everyone works from their own phone |
| First minutes | **Try a sample farm**, with 73 made-up cattle and three small jobs that tick themselves, or **Start with my own cattle**. The two farms stay apart. Jobs that do not work yet are hidden |
| Profile | The initial on the farm page opens it: name, farm, breeds, medicine, sample or own farm, where the records are, send feedback and sign out |
| Breeds | One tap for a pure breed. A mix must add up to 100, with buttons for half and half, ¾ and ¼, and ⅞ and ⅛. “Not sure” is an answer too. A calf gets half of each parent until someone changes it |
| Medicine used before | One list for vaccines, dewormers, treatments and dips. Pick the product, then compare the bottle. A new bottle of the same product asks only the batch and the expiry date. A dose by weight is worked out from the last weight and offered as a button. It is never filled in by itself |

![How to start](2-how-to-start.png) ![The sample farm](3-sample-farm.png) ![The profile](4-profile.png)

![A mix of breeds](7-a-mix-of-breeds.png) ![Medicine used before](8-medicine-used-before.png)

## Changed after round 14

| Gerrit asked for | Now |
| --- | --- |
| No page for groups, a clean home page and another place for the buttons | The **Herd** page has them under the plus: type the tags, born here, bought, new group and new camp. The farm page shows the groups, and a tap still opens one. Move, rename and add cattle stay on the page of that group. An empty group can be removed |
| One icon button for filters, a popup called Filter and only the filters in use on the page | One filter button beside the number of cattle. The popup is called **Filter** and also holds the order of the list. Each filter in use is a small label that a tap removes |
| No text for the number of jobs and “All jobs” above the list of a session | Both are gone |
| A skipped or not done tag opens the animal | The tags under **Check and finish** open the animal's popup |
| A date and time for a reminder | **Day and time** when setting a reminder and when moving one |
| The big tag, with the added cattle listed below it | Kind, breed and tag colour are asked once, before the first tag, and stay on one line at the top |
| A clear sign of where input is needed in the Excel sheet, and what it is for | One question at a time above the sheet, with examples from the column and the likely answers. The column lights up. The button to go on waits until every column has an answer |
| No changing of person on one phone | The PIN and the people page are gone |

![Add from the Herd page](5-add-from-the-herd.png) ![Kind, breed and tag colour](6-kind-breed-colour.png) ![One column at a time](9-one-column-at-a-time.png)

**Rules the app needs too**

- The number pad never ignores a tap. A number typed right after **Add** was sometimes lost, so 0451 was saved as 451.
- The printed page showed the month before the expiry date of the bottle. It now shows the same month as the bottle.
- A dose for every so many kg always shows the weight and the date it was worked out from.

## Settled without another look

Gerrit answered on 23 December 2026, after the points raised from round 14: “Yes, I want the groups page to be removed. I don't think any group management is in such a complex way that it needs an entire page. So I still want to keep the home page really clean. Currently clicking on a group takes it to that group. So that is correct as it is. We just need to find somewhere to put the to management of group buttons, maybe in the work page or something, or in herd page.”

About step 21 of round 14, before the cattle are loaded: “It looks fine.” About what drops out first if building runs late: “It seems to be a simple thing you can do as you recommend.” There was no objection to loading Excel lists right after 4 January.

## Not drawn yet

- A forgotten password, and signing in without signal.
- A barcode on a bottle. No South African source for product details by barcode has been found yet.
- Sharing a herd between phones, which comes after Ignus's version.
- Statistics. Gerrit cannot say what farmers need, so Ignus is asked in January.

## What was checked

All 14 steps and the settled steps they touch were run in desktop Chromium at 1366 by 640, 390 by 844 and 320 by 600 pixels, without errors or cut-off text. Coming back with the answers of round 14, keeping an old note beside a new one, and saving were tried with a stand-in for the shared page. Nothing was tried on a phone, in sunlight or by a farmer. The account screens are a drawing and send nothing. The photos are the same as in [round 4](../2026-12-23-opens-in-the-list/README.md#photos).

## Change one part, reach every screen

The parts are in `src/`. Change a part there and run `node src/build.mjs`. A step that changed gets `c:{r:2,x:'what changed'}` in `10-review-steps.js`, and only those steps ask again.

## Result

No view yet.
