---
title: How StockMan is built and what it keeps
summary: The layers of the app, the farm record behind every screen, and how sharing fits later without a rebuild.
status: living
share: true
updated: 2026-12-24
---

# How StockMan is built and what it keeps

**Gerrit reviewed this page on 24 December 2026 and agreed to the choices below.** He had asked for the code architecture and data model to be designed after the screens. The [code design for Ignus's version](../plans/stages/2-field-mvp/mvp-code-design.md) says which part of it is built first.

## The short answer

**The app keeps one growing list of what happened on the farm, and works everything else out from it.** "0017 weighed 348.5 kg." "Group 2 moved to Hill." Nothing in the list is ever changed or removed. The herd, the groups, the history, the checks and the Excel file are all read from that list.

This suits StockMan for three reasons. A mistake stays visible with its reason. Saving needs no signal. Two phones can later share a farm by swapping the records the other does not have.

## The choices that are hard to change later

| | Choice | Recommended | Because |
| --- | --- | --- | --- |
| 1 | What is the truth? | **The list of what happened.** Today's herd is worked out from it. | If only today's values are kept, history and the reason for a change are gone for good. |
| 2 | Who does a record belong to? | **The farm.** An account is only a way in. | Ignus's family will share one herd. Records tied to a login would have to be moved. |
| 3 | Who has the last word once phones share? | **The online service puts records in order and checks access.** Phones keep working without it. If two phones disagree, a person is asked. | Phone clocks differ, so no phone can decide what came first. |
| 4 | Do we build on the older app's online tables? | **No. Start clean beside them** when sharing is built. | They tie a farm to one login and put a camp on each animal. Both are the opposite of what was agreed. |

**Gerrit's answers, 24 December 2026:**

1. **Agreed.** "The data capture and data quality should be a big priority for StockMan. In the future the app should change contextually based on the information that was captured."
2. **The herd belongs to the farm,** "but different profiles should be able to login to the farm. In the end I want Ignus and his father to be able to work together on the MVP for their farm." He then chose to have both in [Ignus's version](sharing.md).
3. **Agreed.** "Maybe ask the farmer and the foreman, and which ever one answers that is the answer."
4. **Agreed.** "We can scrap the entire old app if necessary." Later that day he agreed that the older pages [go first](lasting-code.md#5-the-old-app-goes-first).

**Easy to change later,** so chosen for speed now: the records are saved in one file on the phone, not in a database. Changing that means reading the file once into the new place.

## The layers

Each layer only knows the one below it.

```mermaid
flowchart TD
  S["Screens"] --> F["Farm rules and checks"]
  F --> R["Farm record"]
  R --> P["Phone storage"]
  R -.->|"later"| O["Sharing"]
  S --> A["Account"]
  F --> X["Excel, Word, print"]
```

| Layer | Its one job | It never |
| --- | --- | --- |
| **Screens** `screens/` | Show the farm and pass on what the farmer does | Saves anything itself or decides a rule |
| **Farm rules** `farm/` | Decide what is allowed, and answer questions such as "who is in Group 2?" | Knows about buttons, files or the internet |
| **Checks** `farm/checks.dart` | Look at what is typed and what the farm already knows, and return a short warning with its reason | Blocks work that already happened, or fills in a dose |
| **Farm record** | Add one record to the list, whole or not at all | Changes or removes one |
| **Phone storage** `storage/` | Keep the list and the photos on the phone | Knows what a cow is |
| **Account** `account/` | Register, sign in, stay signed in | Holds herd records |
| **Output** `output/` | Turn a finished session into Excel, Word or a page | Works out results of its own |

**The checks have one home on purpose.** Gerrit wants the app to react to what it knows about the animal. When every check is a small rule in one place, a new one reaches all screens, and each can be tested without a phone.

## What every record carries

| Part | Example | Why it is there from the first day |
| --- | --- | --- |
| Its own ID | A long random number | Sending it twice does no harm |
| Farm, person | The farm and Ignus | Who did it stays true after someone leaves |
| Phone, number on that phone | Phone A, record 212 | Shows if one is missing |
| **Which records this phone already had, for each phone** | Phone A up to 211, phone B up to 40 | The only way to tell later whether two people worked without knowing of each other. It also works for two phones that link directly. |
| Day it happened, time it was saved | 3 January, saved 4 January 06:12 | Work written down a day later still lands on the right day |
| Kind and version of the record | Weighed, version 1 | Old records stay readable after the app changes |
| What was recorded | 0017, 348,500 g | |
| **What it changed** | The group of 0017 is now 2 | An older or newer app can work out the herd, also when it doesn't know this kind of record. [Why](lasting-code.md#1-a-record-says-what-happened-and-what-it-changed) |

The fourth and the last row cost almost nothing now and can't be added to old records afterwards.

## What the farm knows

| Thing | What is kept | Rules |
| --- | --- | --- |
| **Person** | Name, photo, link to the account, profile on this farm | Records point to the person, not the name, so a name can be removed when an account is deleted. |
| **Farm** | Name, own list of tag colours, and whether it is a sample | The sample farm is a farm of its own and is never mixed with real cattle. |
| **Camp** | Name | A place. |
| **Group** | Number or own name, camp since a date | A lasting set of cattle. Only a group has a camp. |
| **Animal** | Permanent ID, kind, birth date if known, breed, parents if known | The ID never changes. The kind is cow, heifer, bull, steer or calf, and a calf is a heifer calf or a bull calf. Breed is set once and can only be added where it was unknown. |
| **Tag** | Number as text, colour, from and until | A label on the animal. 0017 and 17 differ. A tag already in the herd is refused. A new tag keeps the history. |
| **Place in a group** | Group, from and until | One group at a time. History shows the group and camp of that day. |
| **Product** | Name, what it is for, dose on the label, youngest age, days no slaughter | The dose is ml for each animal, or ml for every so many kg. Days no slaughter are asked for vaccines too. Typed once and picked afterwards. A changed label becomes a new version. |
| **Bottle** | Product, batch, expiry | Compared with the real bottle before use. |
| **Session** | Groups, cattle, jobs and bottles at the start | The list is fixed at the start. An animal can be added, never dropped silently. |
| **Result** | Session, animal, job, value or reason for a skip | A dose keeps its own copy of the product, batch and label dose of that day. |
| **Correction** | Which result, new value, reason | Both stay. A dose taken back counts as not given. |

Weights are whole grams and shares of a breed are exact fractions, so nothing is lost by rounding.

**A breed is a list of parts that make one whole.** Gerrit chose eight parts in [design round 16](../design/mockups/2026-12-24-third-review/README.md#result), with up to four breeds typed in eighths.

| Case | What is kept |
| --- | --- |
| One breed | Bonsmara 1/1 |
| A mix | Bonsmara 5/8, Angus 3/8 |
| Partly known | Bonsmara 4/8, not known 4/8 |
| A mix nobody can say | "Not sure", without shares |
| Nothing filled in | No breed. This is not the same as "Not sure", and a breed can still be added. |
| A calf | Half of each parent, kept exactly, so shares can be smaller than an eighth and there can be more than four breeds |

One name, such as Bonsmara cross, is worked out for lists and Excel. No screen changes a saved breed. A wrong one found later is still open. The list can take a correction with a reason then, without changing older records.

The later jobs add their own kinds of record in the same way: treated, born, bought, sold, died, missing, counted, dipped, new tag and reminder. None needs a change to the ones above.

**No storage is made in advance for every kind of detail.** Gerrit asked this in round 16 about feed and rain. Because the list takes new kinds of record later, waiting costs nothing.

| Later detail | How it fits |
| --- | --- |
| A farmer's own Excel columns | The farmer's name for it and the typed value, on the animal. Shown and exported, never calculated with. |
| Feed and rain | New kinds of record about a group or a camp on a day |
| More from a [medicine label](../research/medicine-and-vet-visits.md): registration number, most in one place, not for pregnant animals | Extra parts of a new product version |
| A vet's visit | A record with the vet, cattle, medicine and what was said. The report is a photo added now or later. Its medicine is saved as ordinary doses, so days no slaughter count the same way. |

## Saving without signal

1. The farmer taps Save. The rules check it.
2. One line is added to the farm's file and the phone confirms that it is written.
3. Only then does the screen say it is saved. If writing fails, what was typed stays on the screen.
4. If the phone dies while writing, the half line is dropped at the next start. Everything before it stays.

Opening the app reads the list once. After that the farm is in memory, so searching and tapping don't wait for the file. Photos stand in the list too, made small, so that they are saved and sent like everything else. When a farm gets thousands of them, they need a place of their own and the list keeps only their name.

**Android's automatic copy to a Google account is switched off** for this version. A restored copy on a second phone would look like the same phone twice. Our own backup comes with sharing.

## How sharing fits

**Gerrit chose on 24 December to have it in Ignus's version.** The full design is in [how two phones share one farm](sharing.md).

1. Each phone sends the records the online service does not have. A repeat is recognised by its ID.
2. The service checks the person's access, gives each record the next number and stores it.
3. Each phone fetches what is new and works the farm out again, with its own unsent records on top.
4. If two phones changed the same thing without knowing of each other, both records stay and the app asks. The [cases](../plans/stages/2-field-mvp/field-mvp.md#when-two-phones-change-the-herd) are already designed.
5. **The farmer and the foreman are both asked, and the first answer counts.** If both answer without signal, the first to reach the online service counts. The other stays in the history.

**Close together without signal,** two phones can also swap records directly, like joining a Spotify Jam. Gerrit asked for this. A phone then also passes on what it got from the other one, so a lost phone loses only what it had not shared. The [research](../research/nearby-phones.md) says two Android phones can do it, and an Android phone with an iPhone only on the same Wi-Fi for now. It comes after sharing over the internet, because it stops working when people walk apart.

**Tried on a computer, 24 December 2026.** A [small model](../../design-lab/farm-record/model.mjs) let two phones work without signal and reconnect in both orders, also with lost replies. Nothing was lost or doubled, both phones ended the same, and the one real disagreement was asked. Two different answers ended as the first one on both phones. With a direct link the phones also stayed the same, and nothing was asked while they were close together. This tests the idea, not an app or a real network. The [earlier experiment](sync.md) did the same for weights with two simulated phones and a real database.

| Farm in the model | Records | File | Opened on the computer in |
| --- | --- | --- | --- |
| 100 cattle, 5 years | 10,100 | 2.7 MB | About 0.04 s |
| 1,000 cattle, 5 years | 101,000 | 27 MB | About 0.4 s |

A phone is slower, by how much is not measured. One file is ample for Ignus's farm. A database is worth it when a big farm opens too slowly, or when sharing is built.

**Profiles** for farmer, foreman and worker fit in two places: one rule that asks whether this person may do this, and separate pages in the screens layer. A profile belongs to a person on a farm, not to the account, because one person can be a farmer here and a worker there. The records stay as they are.

**The database behind it.** The [earlier database design](data-model.md) stays the guide for reports, owners and access on the online side. What changes is how it is filled: from the numbered records, so that it can always be rebuilt.

## What this costs

- More design now than a simple table of cattle.
- A mistake in an old record can't be wiped, only corrected. Deleting an account removes the person's name and closes the farm. What the law asks for beyond that must be checked before the Beta.
- Records are not locked with their own key on the phone. Android's own protection applies. Decide on more before real farm data.
