---
title: Photos of cattle, the farm and people
summary: Photos on the card of an animal, your own photo of the farm on the first page, and a photo of each person on their profile. They reach the other phones after everything else.
updated: 2026-12-26
---

# Photos of cattle, the farm and people

**Since 26 December 2026 the profile is called [Settings](settings-page.md),** with a gear at the top right.

**In Ignus's version since 26 December 2026,** for the copy that Gerrit asked for on that day: "everything can go into his version". He had asked for "Profile photos, photo change of the farm in home page, photos of cattle added". There was no round of three versions. The screens use the parts he agreed to before, so that he can change the look from here.

## What it does

**The farm.** Nothing stands on the photo of the first page but the name and the number of cattle. A tap opens the photo large over the whole phone. Only there stand **Change photo** and **Remove photo**, or **Add your photo** while the page still shows StockMan's own. A wide photo starts closer, because it would be a narrow strip on a phone that is held upright. It slides sideways, two fingers go closer or further, and two quick taps show all of it. The profile has a line **Photo of the farm** that opens the same. The farmer and the foreman may change it, as with the name of the farm. A worker has no Farm page.

**Changed on 26 December 2026.** At first **Add your photo** stood on the first page, and the photo opened in a sheet, smaller than on the page itself. Gerrit asked "that when you click on it, it enlarges the photo. And then you have an option to remove or change the photo so that there's no visual clutter that is unnecessary when you simply are on the home page". The copy `mvp.10` still has the first way.

![The first page, StockMan's own photo opened, and the farmer's own photo opened](pictures/photos-farm.png)

**A person.** Under **Your account** stands a line **Photo** with **Add**. The photo takes the place of the letter at the top of every page, on the profile and in the list of people. Everyone changes only their own. It opens large, the same as the photo of the farm.

![The profile and the list of people](pictures/photos-people.png)

**An animal.** Its card has a part **Photos** with **Add photo**. An animal can have many, the newest first. A tap opens one large over the whole phone, the same as the photo of the farm, with who added it and when. Gerrit said yes to that on 26 December, and it came in after `mvp.11`. Everyone on the farm may add one. A worker removes only their own of that day.

![The card with two photos, one opened large, and a photo of a person opened large](pictures/photos-animal.png)

**Each photo can be taken now or chosen on the phone,** such as one from WhatsApp.

## With weak signal and between two phones

- **Without signal everything works.** The photo is on the phone at once and waits like any other record.
- **Photos go last, and one at a time.** A weight or a dose never waits for more than one photo. When a photo doesn't get through, everything else still does, and the photo is tried again.
- **Photos are made small first:** 900 dots on the longest side for an animal, 1200 for the farm, 400 for a person. In a trial with eight pictures at these sizes that gave about 6 to 110 kB. A real photo with much grass can be larger. At 5 kB a second, 100 kB takes about half a minute to go out.
- **A phone that joins the farm** gets the code as soon as the records are there. The photos follow. When the farm is too heavy for the signal, it comes in smaller parts, and what came is kept.
- **The online service stays as it is.** A photo travels as a record, the same way as the photo of a vet's report.

## The place is taken out

**A photo that a phone makes can hold the place, the time and the kind of phone.** StockMan takes all of that out before it saves one of these photos, because a photo with a place shows where the herd stands and a record is never wiped. Only which side is up stays. Gerrit hasn't decided yet whether StockMan should ever use the place. Leaving it out is the choice that can still be changed. **The photo of a vet's report is not changed by this.** It can still hold the place, and waits for his yes.

## Where to look

- `stockman/lib/farm/photos.dart` is the one place that keeps a photo with something. The camera that is planned as [Show StockMan](../plans/stages/3-beta/photo-helper.md) can use it too.
- `stockman/lib/farm/photo_file.dart` takes out the place.
- `stockman/lib/screens/photos/` has the screens, and `screens/words/photo_words.dart` most of the words.
- `stockman/lib/sharing/farm_sharing.dart` sends photos last.

## How it was tested

All photos were made from StockMan's own photo of a farm. None is of a real farm or person.

| Tried | Result |
| --- | --- |
| Adding, changing and removing in all three places, on a normal phone and on a very small one with letters 1.3 times as large | Everything can be read and tapped |
| A photo with a place, a time and the name of a phone in it, also one on its side and a picture of a screen | None of it is left, and the picture looks exactly the same |
| Half a photo, another file, a photo that is far too large, a full phone | Nothing is saved, and the app says why |
| Two photos and a new camp, saved without signal | The camp goes first, then one photo in each contact, and the other phone ends the same |
| A signal through which no photo fits | All other records go both ways, and one photo keeps waiting |
| A photo that was removed before it was sent | It stays removed on both phones |
| Joining a farm with twelve photos, with room for only one at a time | The whole farm arrives |
| A service that can't give smaller parts, after hours without signal | The phone goes back to asking for everything, and gets it |
| Closing and opening the app, and older example farms | Everything is there once |
| All the older tests of the app | They pass. Together with 36 new ones there are 1214 |
| Opening the photo of the farm, sliding past its edges, two quick taps, turning the phone and going back | The photo is larger than on the page, stops at its edges, and shows whole |
| What each profile may do | A worker can't change the farm, or the photo of someone else |

**Not tested:**

- **A real phone:** its camera, choosing a photo, and how a photo looks in the sun.
- **Real weak signal,** and how long a photo then takes.
- **Asking the real service for smaller parts.** This is only used after an answer did not come. It was tried against a stand-in and not against Supabase. If the real one can't do it, the phone goes back to the way it asks today.

## What I decided

- **Removing hides a photo and doesn't wipe it.** The records of a farm are never rewritten, so the photo stays in the file on the phone and online. This has to change before real people and farms use it, together with [deleting an account](../../tasks/2026-12-24-account-for-the-stores.md).
- **A photo of an animal is no news** for the others, and doesn't stand on the Work page. It stands in the history of the animal.
- **The Excel file with all records has no photos.**
- **The herd list has no photos,** so that it stays fast and calm.
- **An older copy of the app** says "Update the app to see this" in the history of an animal with a photo. Both phones need the same copy.

## Still open

- **For Gerrit:** the look of all three, and whether the photo of a vet's report should lose its place too.
- **Many photos.** They stand in the same file as the records, which is read when the app opens. That is fine for the walk on 2 January. A farm with thousands of photos needs them in a place of their own, which means a change of the online service.
