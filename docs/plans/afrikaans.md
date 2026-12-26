---
title: StockMan in farmers' own Afrikaans
summary: How the app gets a second language in the words farmers use, how those words keep improving, and in which order it is built.
status: living
share: true
updated: 2026-12-26
---

# StockMan in farmers' own Afrikaans

**Built on 26 December 2026, on [feature/ignus-version](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/docs/build-log/afrikaans.md).** Gerrit said on 25 December: "add afrikaans language using the most reasonable dialect while keeping a way for us to easily adjust words", and wanted it in the copy of 26 December. What was built differs from this plan in four places, see below. He first asked on 25 December 2026: "something that will build trust with farmers is if the app is in their home language Afrikaans, and such Afrikaans that contains their dialect, words they us that is not necessarily correct when translating from English. Some of these farmers really don't like English never mind understanding it."

## What was built otherwise

| The plan | What was built, and why |
| --- | --- |
| After 4 January | In the copy of 26 December, because Gerrit asked for it. The first page asks the language, so the test of 2 January can still be done in English. |
| Every text gets a new name, and a small function when something is inside | The English sentence stays in the code and the Afrikaans stands beside it in a list. The code still reads like the screen, and the tests of the English stayed as they were. A test names a text without Afrikaans. |
| New fixed names for the ready answers in records | The English word is the fixed name, and each phone shows it in its own language. Older records need no change. |
| Ons sê dit anders opens a list of words | It is a fourth choice in Send feedback, where the farmer types the word. A list can come later. |

**The texts on doses, bottles and days without slaughter are in Afrikaans since 26 December 2026.** Gerrit agreed after reading the eight main ones. The whole list stands under Medisyne on the [word page](../design/mockups/2026-12-25-farmers-afrikaans/README.md).

**Words Gerrit chose so far:** trop for the herd, and groep for a group.

## The short answer

1. **Settle 62 words first,** with Gerrit and then Ignus. The [word page](../design/mockups/2026-12-25-farmers-afrikaans/README.md) is ready.
2. **One good farmers' Afrikaans for everyone.** No choice of region.
3. **Every text of the app in one place,** once in English and once in Afrikaans. The 62 words stand apart, so that changing one changes every screen.
4. **A farmer can say "Ons sê dit anders" in the app.** Gerrit decides, and the change comes with the next update.
5. **Build it after 4 January.** The copy for the test on 2 January stays English.

## How big it is

Counted in `feature/ignus-version` at `904f627`.

| What | How many |
| --- | --- |
| Different texts that a person can see | About 1,300, or 4,300 words |
| Of those, with a number, tag or name inside | About 370. Afrikaans needs another order of words in many of them. |
| About medicine, doses, bottles, pregnancy and slaughter | About 90 |
| Files that hold them | About 175 |

The count comes from reading the code by computer, so it is close and not exact.

## How it works for the farmer

- **Choosing.** The first page asks **Afrikaans** or **English,** before signing in. It starts with the language of the phone, but asks anyway, because many Afrikaans people have an English phone. It can be changed on the profile at any time.
- **For each person, not for the farm.** The father can use Afrikaans and a worker English, on the same herd. A sale recorded in one language shows in the other.
- **What someone typed stays as it was typed.** Notes, names of groups and camps, and names of medicine are never translated.
- **Files and print** come in the language of the person who makes them. StockMan reads its own Excel file back in both.
- **Without signal.** Both languages are inside the app. Nothing is fetched.

## How the code holds it

**Suggested: plain Dart, without a translation package.** `lib/words/` gets one list of every text, with an English and an Afrikaans version beside each other.

- A text with something inside is a small function, so each language makes its own sentence: "Move 14 cattle to River" and "Skuif 14 beeste na River".
- The app does not compile while a text is missing in one language.
- The 62 words are one short file, each with the forms it needs, such as ent, geënt and entstof.
- Flutter's own calendar and buttons [know Afrikaans already](https://api.flutter.dev/flutter/flutter_localizations/kMaterialSupportedLanguages.html).

**The alternative** is Flutter's standard way, with a file of texts for each language. Outside translators know it. But one text can't use another there, so a changed word would have to be changed in every sentence. We have no outside translator, and changing words is the point.

### Three things to put right first

| Found | Why it matters | Repair |
| --- | --- | --- |
| **23 ready answers are saved as English words,** such as Lame, Needs review and Wrong animal | An Afrikaans phone would show and save something else than an English one for the same thing | Save a fixed name and show the words. Old records are read as the same names. **Before the first real cattle.** |
| **Sentences are glued together and their first letter made small** in dozens of places | Works in English only | Each language makes the whole sentence |
| **The printed page uses a built-in font** | It may miss a sign, such as the ’ in ’n | Print every Afrikaans letter in a test |

## How the words get better

**In the app.** Under Send feedback on the profile stands **Ons sê dit anders.** It opens the list of main words. The farmer taps one, types their own, and sends it with WhatsApp or whatever the phone offers. This is the feedback page that exists, with one more choice. Nothing from the farm goes along.

**Deciding.** Gerrit decides, as a native speaker, with Ignus beside him.

1. Farmers on two different farms say the same: it becomes the app's word.
2. One farmer says it: it goes in a list of other words. The app then understands it in an Excel list, as [it does already](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/stockman/lib/farm/list/farmer_words.dart) for oormerk and plaatjie.
3. Every choice is written down with who said it by farm and area, never by name.

**Reaching everyone.** With the next update of the app. Changing words over the internet is faster, but then a medicine word could change on a phone that nobody tested.

### One Afrikaans, or a choice

| | For | Against |
| --- | --- | --- |
| **One farmers' Afrikaans. Suggested.** | One thing to check. Everyone who helps a farmer sees the same words. | Now and then a word that a farmer knows but doesn't use |
| A choice of region | Feels local | We found [no source](../research/farmers-afrikaans.md#regions) that says which region uses which word. Every version has to be checked, and a farmer has to know which region they are. |
| Own words for each farm | Exactly theirs | Two people who help each other see different words, and medicine words could be changed too |

**If farmers keep disagreeing** about a handful of words, such as trop or groep, those few can later get a choice on the farm. Medicine words never do.

## Texts that a person must check

**About 90, on medicine, doses, bottles and slaughter.** Claude writes them, Gerrit reads each one, and someone who doses cattle reads them with a bottle beside them, a vet if one will. Farmers can suggest other words for these, but they change only after the same check.

**The danger is real.** "No slaughter until 7 Jan" means that 7 January itself still counts: the app blocks that day too. "Nie voor 7 Jan nie" would allow slaughter one day too early. So the text says **tot en met 7 Jan.** The English has the same weakness, and "up to and including 7 Jan" would be safer there too.

The South African leaflets and labels that were read in Afrikaans say [onttrekkingsperiode](../research/farmers-afrikaans.md#medicine-and-slaughter). Gerrit, who speaks Afrikaans at home, did not know the word. So the app says **Mag vir 21 dae nie geslag word nie**. A plain sentence wins from the word on the label.

## The order

| | Piece | When | Hours, first estimate |
| --- | --- | --- | --- |
| 0 | Gerrit and Ignus settle the words | From now, through January | – |
| 1 | Save fixed names for the 23 ready answers | After 4 January, before real cattle | 2 |
| 2 | Move all texts to one place, still in English | After 4 January, once no other session changes screens | 10 |
| 3 | Write the Afrikaans, and check the 90 | After 0 and 2 | 5 |
| 4 | Choosing a language, dates, files and print | After 2 | 4 |
| 5 | Ons sê dit anders | Last | 3 |

[The task](../../tasks/2026-12-25-farmers-afrikaans.md) follows these pieces. Where the language is chosen and Ons sê dit anders get a small design round first, as the [design rules](../design/rules.md) ask.

**Not in each other's way.** Piece 2 touches almost every screen. One session is finishing the simple features and one is checking that all screens feel the same. So piece 2 waits until both are in, goes folder by folder, and each folder is merged the same day.

**How we know that nothing broke.** The tests look for the English words in more than 1,000 places. They must pass unchanged after piece 2. After piece 3 every page is opened in Afrikaans on a small phone with large letters, because Afrikaans is often longer.

## Why not in the copy for 2 January

Building stops on the evening of 1 January, the words are not settled, and a half translated app is worse for trust than an English one. Ignus can help with the words on paper or on the page in the meantime.

## To decide

- Gerrit: the medicine texts he has not read yet. The 20 that say something new stand first on the [word page](../design/mockups/2026-12-25-farmers-afrikaans/README.md).
- Ignus: the words marked as unsure, first of all os or tollie, ma or moer, and plaatjie or oormerk.
- Who reads the medicine texts with a bottle in hand, beside Gerrit?
