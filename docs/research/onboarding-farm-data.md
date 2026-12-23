---
title: Where is a farm's cattle data now?
summary: The places South African farmers keep cattle records, how each could get into StockMan and which to support first.
status: draft
share: true
updated: 2026-12-23
---

# Where is a farm's cattle data now?

Gerrit asked on 23 December 2026 for quick and easy onboarding, from very small farms to bigger ones. He agreed the order below the same day. The rest is research and a proposal, and nothing here approves app code. [How the loading works and its phases](../architecture/farm-data-loading.md) are on their own page.

## The short answer

**Read any Excel file, and make a tag quick to add when there is no file.** Those two cover the most ground for the least work. Excel holds the farmer's own lists, and it is also how the main South African cattle programs hand over their data. A paper book or a farmer's memory needs no file at all, only fast typing.

| Order | Where the records are | How they get in | When |
| --- | --- | --- | --- |
| 1 | The farmer's own Excel or CSV file | Choose the file, check what the app understood, load | First farm's week |
| 2 | Paper book, loose notes or memory | Set the shared details once, then type one tag after another. Or add each animal when it comes through the crush. | First farm's week, for cattle the file misses. It then serves farms without a file. |
| 3 | Another cattle program | Export to Excel or CSV there, then as 1 | Before other testers, tried with a real file from each program they use |
| 4 | A photo of a book page or printed list | The app reads the photo and the farmer checks every row | Beta, if testers with books find typing too slow |
| 5 | Files from a scale or tag reader | As 1, matched on the tag | Production, with scales and tag readers |
| 6 | Breed society and national systems | As 1 if the farmer can get a file. A direct link later. | Production |

## Who keeps what

| Farm | Where records probably are | How sure |
| --- | --- | --- |
| **Very small**, 1 to 10 cattle | Memory, loose paper, a brand on the animal | Fairly sure, from a study of sheep farmers |
| **Small to middle**, tens of cattle | A record book, loose paper, some Excel | Same study. No cattle figures found. |
| **Commercial family farm**, about 50 to a few hundred | Excel and printed lists, a pocket book at the crush | One farm only, [as reported to us](kraal-workflows.md#what-happens-on-one-farm) |
| **Bigger or stud farm** | A cattle program, breed society records, files from the scale | From what the programs sell, not from a count of users |

**What the numbers say.**

- A [2025 study of 53 smallholder sheep farmers](https://ajic.wits.ac.za/article/download/24980/25386/158748) in the Western Cape found 43% relying on memory, 43% on loose paper, 25% on a record book and 8% on a computer. None used a farm app. They could give more than one answer. They were chosen from stronger farmers in support programmes, so others may keep less.
- Half of them named a lack of training and digital skills as a barrier. About a quarter named weak network, and about a quarter the cost of data.
- The 2022 census counted 565,444 households with cattle. About 61% had 1 to 10 and only about 15,000 had more than 100, [as reported by Livestock Market](https://livestockmarket.co.za/lesaka/missing-half-of-the-national-herd.html). We did not check the census report itself.

**What we could not find.** No survey says how many South African commercial cattle farmers use Excel, paper or a program. The order above rests on the sheep study, one farm and what the programs can export.

## What each source holds

| Source | Usually has | The farmer still adds | What goes wrong |
| --- | --- | --- | --- |
| **Own Excel file** | Tag, sex, birth date or year, breed, mother, sometimes weights | Groups and the camp of each group | See [messy files](#what-a-real-excel-file-looks-like) |
| **Paper or memory** | Tag, cow or bull, maybe age | Everything, but only the tag is needed to start | Unreadable tags, cattle long gone |
| **BenguFarm** | Full history. [Reports export to Excel](https://www.bengufarm.co.za/index.php/faqs). | Groups, if the report leaves them out | A report has a title and totals around the list |
| **HerdMASTER** | Full history. [Excel import and export](https://www.lrf.co.za/herdmaster/herdmaster-5-features/). | The same | Many columns StockMan does not need |
| **AgriHerd** | Animals, camps, weights. [Reports export to CSV](https://agriherd.co.za/livestock-management-software-south-africa.php). | Not known | It does not say if the animal list itself can be exported |
| **Breed records** (SA Stud Book's Logix, BREEDPLAN) | Pedigree, birth, weights | Groups, commercial cattle that are not registered | We found no public page on how a farmer downloads a herd |
| **Scale or tag reader** | Tag, weight, date | The animals themselves | A scale file is a weighing, not a herd list |
| **National systems** (LITS and RMIS) | Tag number, vaccination or movement | Nearly everything else | Still being rolled out, and only tagged cattle are in them |

BenguFarm, HerdMASTER and AgriHerd facts come from their own pages. We have not opened a file from any of them.

## What a real Excel file looks like

We have not seen the first farm's file. These are the problems to expect, and the proposed answer to each.

| In the file | What the app does |
| --- | --- |
| Headings in Afrikaans or English, in any order, below a title | Suggests what each column is and lets the farmer change it. **No template to fill in.** |
| 0017 stored as 17, or both present | Keeps what the cell shows. Never joins 0017 and 17 by itself. |
| The same tag twice | Shows both rows and asks. Tag colour can tell them apart. |
| Sold and dead cattle still in the list | Uses a status column if there is one. If rows are only coloured or crossed out, it says so and asks. |
| One sheet per group, camp or year | Asks which sheets to load and whether the sheet name is the group. |
| A column for every weighing | Offers the dated weights as history. A weight without a date is not loaded. |
| 03/04/2025 | Reads it as day first, and shows one example to confirm. |
| Only a birth year, or "about 5 years" | Keeps the year and does not invent a day. |

## How it should feel

**Proposed.** Four steps for a file:

1. **Choose the file.** From the phone, or open it in StockMan straight from WhatsApp or email.
2. **Check the columns.** The app shows its best guess with the first few cattle.
3. **See the result before saving.** Such as "84 cattle ready, 3 to check". The three can wait. The 84 load.
4. **Done.** All cattle stand under **No group yet**, ready for [sorting into groups](../plans/stages/2-field-mvp/field-mvp.md#putting-the-herd-into-groups-the-first-time). A group column or sheet fills this in.

**Undo** takes the whole load back until work has been recorded on those cattle. **Loading again** adds only new cattle and asks before changing any.

Without a file:

- **Type tags quickly.** Choose "cows, red tags, Group 1" once, then only type numbers. Each one is saved as it is entered.
- **Start at the crush.** Type a tag the app does not know, tap **Add**, and carry on weighing. The first working day then builds the herd list.

**Targets to test, not promises:** 100 cattle from an Excel file in 10 minutes and 100 typed tags in 20 minutes, both without help. An ear tag is the only thing that must be there.

### Where StockMan can be better

Others load files too, but ask the farmer to change the file first. [KraalBook](https://www.kraalbook.co.za/load-herd), a South African app, asks for its own template saved as CSV. It does show rejected rows first and skips cattle that are already in, which is worth copying. [CattleMax](https://help.cattlemax.com/article/596-cattlemax-spreadsheet-import) also wants CSV and exact words from its lists. [AgriWebb](https://help.agriwebb.com/en/articles/3401324-import-individual-animals) lets the farmer match columns, but on a computer. [Herdwatch](https://herdwatch.com/?p=16657) offers to type everything in for the farmer, free.

**StockMan's chance is the farmer's own file, unchanged, on the phone.**

## What can wait, and why

- **Photo of a page.** It sounds easiest for a farmer with a book, but handwriting makes wrong tags and every row must be checked. The photo may also have to go to an outside service, which needs the farmer's consent. First measure how long typing takes.
- **Notes or voice.** AgriWebb launched [draft records from a typed or spoken note](https://www.agrionline.co.za/agri-news/i/98110084/ai-farm-diary-turns-paddock-notes-draft-livestock-records-south-africa) in South Africa in September 2026. It records work done, not a herd list. It belongs with the voice idea on the [later list](../plans/product-experience.md#nice-to-haves).
- **Full history from another program.** Bring in the cattle and dated weights. Leave old treatments and pedigrees in the old program until farmers ask.
- **Cattle without tags.** StockMan follows single animals, so a farm that only counts heads does not fit yet. This shuts out many of the smallest farms. Beta is for commercial beef farmers, so it can wait.

### Watch the national systems

Tagged cattle and digital records are becoming normal, which helps StockMan. Since [June 2025](https://www.africanfarming.com/2025/06/27/livestock-movement-rules/) cattle that move need an ear tag with their own number, and movement records are kept for five years. The [voluntary foot-and-mouth vaccination scheme](https://www.sanews.gov.za/south-africa/government-gazettes-voluntary-fmd-vaccination-scheme) of May 2026 asks for a brand or tattoo, a unique ear tag and a digital traceability system. RMIS, the red meat industry's platform, [connects to the farmer's own program](https://rmis.co.za/services/traceability/), with HerdMASTER and AIMS among those listed. Government says its own system, LITS, will [work with existing ones](https://pmg.org.za/committee-meeting/43446/).

**One thing to do now:** let an animal carry both the farm's tag number and an official one. The [planned data model](../architecture/data-model.md#logical-tables-and-invariants) already allows several identifiers.

## What it means for building

- **The app has no way to load a list today.** It can already open the phone's file picker, and it writes Excel files itself. Reading them is new.
- **Reading Excel is possible on the phone, without signal.** [excel_plus](https://pub.dev/packages/excel_plus) says it reads both new and old Excel files on Android and iPhone. We have not tried it. Check 0017, dates and an old file before choosing it.
- **The animal needs more fields.** Its card has tag, colour, sex, breed, birth date, group and note. Mother and an official tag number have no place there yet.
- **Keep farm files private.** The file stays on the phone, only the chosen columns are saved, and tests use invented files.

## Questions for the first farm

For the talk with Ignus around 4 January 2027:

1. Could we see the headings and a few rows, with the numbers changed?
2. Is each animal one row, with its own tag? Are sold and dead cattle still in the file?
3. Is there one sheet or several, and does any column or sheet show the group?
4. Are old weights in it, and with dates?

## What would change this order

- Most of the other testers keep books and not Excel. Then quick typing gets the effort first and the photo moves up.
- Typing 100 tags takes far longer than 20 minutes. Then try the photo before Beta.
- Testers come from one cattle program. Then make that program's file load without any questions.

Next test: three invented files, one tidy, one messy with Afrikaans headings and one exported by a cattle program, loaded by someone who did not build it.
