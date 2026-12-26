---
title: What a photo can lead to
summary: Which photos can turn up, what StockMan does with each part of one, how a new kind is added, and what the photo's own data is good for.
status: draft
share: false
updated: 2026-12-25
---

# What a photo can lead to

**Not settled, and nothing is built.** After reading it Gerrit found that it puts "the results of what a photo could be to much in a box". So the fixed recipes that stood here are gone. [The stages and backend](photo-backend.md) proposes something freer, for him to talk through. Read the table of photos as examples and not as a fixed list. What the photo's own data is good for still stands as a suggestion.

Gerrit asked on 25 December 2026: "What kind of photos could present itself and how will we handle them". This belongs to [the photo helper](photo-helper.md). **He decided** that the camera also keeps photos it can't read. The rest is Claude's suggestion.

**The main change: StockMan sorts what stands on a photo, and not only the photo.** One notebook page can hold four weights, a lame heifer and a day to dip. Each becomes its own part with its own place. The farmer sees all of them, leaves out what he doesn't want, and saves. [Try it in round 31](../../../design/mockups/2026-12-25-what-a-photo-says/README.md).

## In his words

> I think the contextual meaning inside of these photos ultimately decides that action that should be taken. We need some system that can easily adjust for dynamic information that could be presented through the photo. Meta data of the photo is also very important.

## From photo to record

[The steps a photo goes through](photo-backend.md#the-steps-a-photo-goes-through) are on their own page now. What fits no action is never thrown away: it stays with the photo as a note.

**Where the camera was opened helps.** From the card of 0021, a photo of an animal is about 0021. From a new bottle, a label is this bottle. It only sets the first guess.

## Which photos can turn up

| Photo | What StockMan offers | When |
| --- | --- | --- |
| **Vaccine, dip or medicine label** | A product, and this bottle with its batch and date | First |
| **Page with weights** | A weight for each tag, on the day of the page | First |
| **An animal** | Keep on its card with a few words, or send to his own vet | First, needs no AI |
| **Gate, trough, plant, grass, a track** | Keep with a camp or the farm | First, needs no AI |
| **Page with mixed notes** | Each line on its own: weight, note about an animal, reminder | Second |
| **The vet's paper** | The result for each animal at the visit, medicine in the vet's own words, and the next visit | Second |
| **List of what was done:** who got which medicine, births, deaths | The same records as typing them | Second |
| **Herd list on paper** | The check page of a list from Excel | Third |
| **Sale or purchase slip, auction list** | A sale or purchase, with number, weight and price | Third |
| **Laboratory result** | Keep with the animal or group, in the laboratory's own words | Third |
| **Permit or removal certificate** | Keep with the sale or the move | Third |
| **Invoice for feed or medicine** | Keep. StockMan has no place for costs yet | Later |
| **Page from a rain book** | Keep. StockMan has no place for rain yet | Later |
| **Screen with a message or list** | The same as the paper it shows | Follows its kind |
| **Display of a scale, a brand, an ear tag** | Keep. Reading them [belongs at the crush](../../../research/recording-errors.md#when-a-camera-helps) | Later |
| **Too dark, not sharp or cut off** | Say it at once and ask for another photo | First |
| **A person, an ID or a bank card** | Say that people and papers of people stay out. Offer to throw it away | First |

**Not offered for any photo:** a disease, a treatment, a weight or a body score from how an animal looks.

## Adding a new kind

**A new kind of photo needs nothing new,** as long as StockMan has a place for what stands on it. The model picks from [StockMan's own actions](photo-backend.md#the-backend). Something without a place, such as rain or costs, first needs that page in the app and then its action.

**What to add next comes from the farms.** StockMan counts how many parts ended as a note, without the photo or the words.

## What the photo's own data is good for

A photo file can carry the time, the place and the phone it was made with. How much arrives depends on the way it came:

| How it came | Time it was taken | Place |
| --- | --- | --- |
| **StockMan's own camera** | Yes, StockMan was there | Only if StockMan asks the phone for it |
| **Chosen from the phone** | Usually yes, in the file | [Android hides it](https://developer.android.com/training/data-storage/shared/media) unless the app asks and the farmer agrees |
| **Sent by WhatsApp as a photo** | Usually gone. The name of the file holds the day it was [sent or received](https://www.forensicfocus.com/forums/general/whatsapp-media-file-naming-convention/), as users found | [Usually removed](https://dev.to/samma1997/which-apps-strip-photo-metadata-the-complete-2026-guide-5ghh) |
| **Sent by WhatsApp as a document** | Kept | [Kept](https://dev.to/samma1997/which-apps-strip-photo-metadata-the-complete-2026-guide-5ghh) |

The two WhatsApp sources are a forum and a blog that doesn't show how it tested. **Try it with three real phones before building on it.**

| Data | Use | Never |
| --- | --- | --- |
| **Time** | Suggests the day when nothing is written. Finds the session or visit of that hour | It never replaces a date on the page. An old notebook that is photographed today is not from today |
| **Place** | Nothing at first. Later perhaps "Was this in Ridge?", worked out on the phone | Never sent to the AI or to anyone else, and not saved with the photo |
| **The file itself** | Warns when the same photo comes in twice | |
| **Sharpness and light** | Asks for a better photo before it is sent | |

**Why the place comes off.** A photo of a cow with its place shows where the herd stands. [152,033 farm animals](https://www.timeslive.co.za/news/south-africa/2026-10-08-over-152000-animals-stolen-in-a-year-sa-to-tighten-livestock-laws/) were stolen in South Africa in the last financial year, and a photo travels easily to a buyer or a group. It can also be [personal information](../../../research/photo-help.md#privacy). StockMan's camps have no place on a map either, so it would help little today.

**Something to repair in the app of today.** The photo of a vet's report is made smaller with `image_picker`, and that tool [copies all this data along](https://github.com/flutter/packages/blob/main/packages/image_picker/image_picker_android/android/src/main/java/io/flutter/plugins/imagepicker/ExifDataCopier.java), the place included. StockMan doesn't remove it. If the phone's camera saves the place, it goes into the record and to the other phones of the farm. This was read in the code and not tried on a phone. It is a small repair, for Gerrit to say yes to.

## Where this pulls against earlier limits

The limits of the [plan](photo-helper.md) stay. Three places need care:

| Limit | Where it pulls | What StockMan does |
| --- | --- | --- |
| **Nothing is saved before the farmer checks it** | "The meaning decides the action" can sound as if the app acts by itself | The meaning decides what is **offered**. The farmer saves |
| **The farmer types the days no slaughter** | A vet's paper says 28 days | It is still typed, also from a vet's paper |
| **No disease and no treatment is named** | A vet's paper names both | StockMan copies the vet's words and says that the vet wrote them. It adds nothing |

**More parts on one page also means more to check.** One wrong tag now sits between three things that are right. So parts stay closed, show their most important values, and open with a tap.

## When

The [stages](photo-backend.md#the-stages) say what comes first, with the hours. The trial tests single kinds with 35 photos, and [mixed pages with ten more](../../../research/photo-help.md#ten-mixed-photos). Real photos are better than drawn ones: ask Ignus on 4 January for a vaccine bottle, a notebook page and a vet's paper, without names of people.

## Open

- Should StockMan ever use the place? Suggested: no.
- A reminder belongs to one animal today. "Dip again" is about a group, so it needs a new place.
- Who may see photos of a farm: every worker, or only the farmer and foreman?

Back to [the photo helper](photo-helper.md).
