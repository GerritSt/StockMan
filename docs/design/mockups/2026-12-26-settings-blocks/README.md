---
title: "Design round 33: the settings blocks with a finer look"
summary: The large blocks of round 32 without outlines, with your details that fold open and the farm's own photo.
status: active
share: false
updated: 2026-12-26
---

# Design round 33: the settings blocks with a finer look

**"Build it", Gerrit said on 26 December 2026,** 13:08 in South Africa. [In Ignus's version](../../../build-log/settings-page.md) since that day. One design, beside the blocks as he tried them in [round 32](../2026-12-26-settings/README.md#result). He asked there to "refine the actual button looks", without the outline around Your details. Open [index.html](index.html) in a browser and switch between **New look** and **As you saw it**.

![English, Afrikaans, and your details open](1-new-look.png)

![My records, another farm, and a farm with its own photo](2-what-opens.png)

## What changed

| | Before | Now |
| --- | --- | --- |
| **Your details** | A box with a line around it, that opened a page | No line, no underlined word. It folds open in place, as he picked in round 24 and as in One list |
| **The farm** | A box with a small photo | The farm's own photo, with its name on it, as on the Farm page |
| **The four blocks** | A line around each | Soft green without a line, with the sign on top and the words at the bottom |
| **My records** | A page with two lines | One tap says where they are, and **Get my records in Excel** stands there too |
| **Another farm** | A page with two lines | One sheet with both choices |
| **About StockMan** | A line of words | The name and version, small at the bottom |
| **Join a farm** | Kom by ’n plaas | **Sluit aan by ’n plaas**, his words. In the app everywhere, also where people join with a code |

**From One list, which he would rather work with himself:** his details fold open in place, and what he looks for opens with one tap where it can.

**His rules.** One familiar feel, because the photo comes from the Farm page and the sheets are those of the app. Quiet until needed, because Change stands only inside Your details. Nothing is broken on purpose. The blocks have a fill where the groups on the Farm page have a line.

## Checked

A script pressed every button in both languages, as a farmer and as a worker. No error, and no word without Afrikaans. Drawn at 360 and 320 wide, and the words fit. The pictures come from that drawing program. **Not tried in a real browser or on a phone.**

Change a file in `src/`, then run `python3 build.py` there.
