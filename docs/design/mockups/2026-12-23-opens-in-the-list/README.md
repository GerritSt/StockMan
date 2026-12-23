---
title: Round 4 · The animal opens in the list
summary: The herd book with an animal that opens in the list or as a popup, real photos and a quieter opening page, and Gerrit's view of it.
status: draft
share: false
updated: 2026-12-23
---

# The animal opens in the list

**Built and reviewed 23 December 2026. Close to what Gerrit has in mind.** It answers his [view of round 3](../2026-12-23-herd-book-joined/README.md#result). It is not an agreed design and changes nothing in the Alpha build in Test.

Open [index.html](index.html) in a browser to try it. All cattle are made up. The job is the same as in rounds 2 and 3.

| Part | Change since round 3 | Why |
| --- | --- | --- |
| Opening an animal | A row grows into a card and the list stays around it. A switch shows the same card as a popup | “expanding cards with simple but powerfull detail when clicking on a list item, maybe a popup” |
| Adding the weight | A number pad under the card. The ruler and the expected weight are gone. The change since last time shows only after typing | He saved the expected weight instead of the weight in the job |
| Dose | One row to tick on the same card, with the bottle on it | He marked the dose page for change |
| Pictures | Photos replace the drawings. An animal without one has “Add photo” | “it is to fake feeling, maybe they can add images of their own” |
| Opening page | Same structure and a quieter look, with a farm photo or without one | “feel and look that is not yet ready” |
| Herd book and finishing | Kept | He marked both good |

Screens: [in the list](1-in-the-list.png), [as a popup](2-as-a-popup.png), [opening page with and without a photo](3-opening-page.png).

## Checks against wrong entries

- Tapping a row never records anything. It opens the card.
- Similar tags are named on the card: “0017, not 17”.
- Save names the weight and the animal, and the dose row names the animal.
- The dose keeps its own tick, away from the Save button.
- An unusual weight must be read again with the first number hidden, as in round 3. The limit of 12% is still an example.
- Leaving an animal with a typed weight that was not saved says so.
- Finish is hidden while an animal is open, and lists what was skipped or not done.

**Still a risk:** the warning for an unusual weight names the last weight, so someone could copy it. That needs a test with planted errors, as in [verification](../../../features/verification.md#what-would-change-the-order).

## Result

How close is it to what he has in mind? **Close.** He picked the **popup** and the opening page **with a photo**.

| Part | His mark |
| --- | --- |
| Opening page | Good |
| Herd book | Good |
| Opening an animal | Good |
| Adding the weight | Change |
| Ticking the dose | Change |
| Finishing | Good |

**His own taste:** “Opening page feels much better. Some minor tweaks with the activity popup, the upward trend line does not seem necessary, the type weight hint in the text box should rather be 0.0 as the type weight text is visual clutter. Smoother fast animation would also help with more sophisticated and premuim feel”

**For farmers:** “I also think the capture of why something was changed is important. Also place fot custom reasons/notes for thing such as why a weight was skipped. Maybe a confirmation popup for things such as vaccination, just to ensure no accedental clicking”

His one saved run went straight to finishing with nothing recorded, so it says nothing about speed or mistakes.

**What came of it:** [round 5](../2026-12-23-one-popup/README.md).

## What was checked

The whole job was run in desktop Chromium with no wrong or missing entries: in the list at 390 by 844, 375 by 667, 320 by 600 and 1366 by 850 pixels, and as a popup at 390 by 844 and 320 by 600. The repeated reading, corrections, skipping, an unsaved weight and adding a photo were tried separately. It has not been tried on a phone, in sunlight or by a farmer. An added photo stays in the open page and is not saved. Starting a new session and making files are not part of it.

## Photos

Cropped, under [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). They stand in for a farm's own photos and do not show the breeds named.

- Farm: [U.S. Department of Agriculture](https://www.flickr.com/photos/usdagov/8433750688)
- 0017: [Jon's pics](https://www.flickr.com/photos/nakedcharlton/5139222226)
- 17: [Tilly Blye](https://www.flickr.com/photos/tillyblye/524253)
