---
title: Farmers' Afrikaans
summary: Each person chooses Afrikaans or English, and one short file holds the farm words, so that changing a word changes the whole app.
updated: 2026-12-26
---

# Farmers' Afrikaans

## What it does

- **Choose Afrikaans or English** on the first page, or later on the profile under **Language (Taal)**. The app starts in the language of the phone and remembers the choice.
- **Each person has their own.** One phone can be in Afrikaans and another in English on the same farm. The records are the same.
- **Files follow the phone.** Excel, Word and print come in the language of the person who makes them, and StockMan reads its own Excel file back in both.
- **Say it your way.** In Afrikaans, Send feedback has one more choice: **Ons sê dit anders.**

![The first page, the farm, the work and an animal](pictures/afrikaans-pages-1.png)

![A new session, a treatment, feedback and the choice on the profile](pictures/afrikaans-pages-2.png)

## How to change a word

1. Open [`farm_words.dart`](../../stockman/lib/words/farm_words.dart). It has the farm words, with other choices beside the ones that farmers may argue about.
2. Change the word on the right, such as `'mother': 'ma'` to `'moer'`.
3. Run the tests. They open every page in Afrikaans and say when a word no longer fits.

The word then changes on every page, in every button and in every file. A whole sentence is changed in `lib/words/afrikaans/`, where each one stands beside its English.

Gerrit can also choose on his [word page](https://github.com/GerritSt/StockMan/blob/development/docs/design/mockups/2026-12-25-farmers-afrikaans/README.md) and leave the file to Claude. His first two choices are in: **trop** for the herd and **groep** for a group.

## Still in English on purpose

**About 60 texts on doses, bottles and days without slaughter.** A wrong word there can hurt an animal or a person who eats the meat. Their Afrikaans is written and waits in `afrikaans/medicine.dart`. After Gerrit has checked them, `medicineIsChecked` becomes `true` and they are in.

## Where to look

- `stockman/lib/words/words.dart` finds the text for the language of now.
- `stockman/lib/words/farm_words.dart` has the farm words.
- `stockman/lib/words/afrikaans/` has the sentences, one file for each part of the app.
- `stockman/lib/screens/start/pick_language.dart` is the choice.

## How it was tested

All tests of the app passed on the computer. New ones:

- Every text of the app has its Afrikaans, with the same numbers and names in it.
- Every page opens in Afrikaans for a farmer, a foreman and a worker, also on a very small phone with letters 1.3 times as large.
- The same work in both languages gives the same records.
- The Excel file of a farm in Afrikaans loads into an empty farm, which then has the same herd.
- What nobody checked about medicine stays in English.

The photos of cattle, the farm and people were built at the same time, and have their Afrikaans too.

Not tried on a phone yet, and no farmer has read it.

## What I decided

- **The English sentence stays in the code, with the Afrikaans in a list beside it.** The plan had a new name for every text. This way the code still reads like the screen, and all older tests stayed as they were.
- **Records keep one fixed word for a ready answer,** such as Lame. Each phone shows it in its own language, so older records need no change.
- **What someone typed is never translated.**
- **Numbers keep the point,** as in 348.5 kg, because scales and the keys of the app have it.
- **"without Cattle, Medicine and Everything else"** has a comma now, in English too. It said "and" twice.

## Still open

- Gerrit checks the texts on medicine, beside the English.
- Ignus reads the farm words. The most doubtful are ma or moer, os or tollie, and plaatjie or oormerk.
- The steps for 2 January are written in English. Choose English for that test, or follow them by place.
