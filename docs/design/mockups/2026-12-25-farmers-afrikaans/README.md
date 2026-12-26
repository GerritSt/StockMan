---
title: "Farmers' Afrikaans: the words, and three screens"
summary: A page where Gerrit, Ignus and other farmers choose or type the words for the app, with three screens in Afrikaans beside the English.
status: draft
share: false
updated: 2026-12-26
---

# Farmers' Afrikaans: the words, and three screens

**The app is in Afrikaans since 26 December 2026, with these words.** The page stays open for corrections. Part of [the plan](../../../plans/afrikaans.md). Open [index.html](index.html) in a browser. All cattle, people and medicine are made up.

This is no round of three designs. The screens look as they do today and only the words change.

- **Woorde.** 39 words to choose, and 23 that are probably right. Each word has a suggestion, other words, where it was seen, and a place to type your own. **Nog onseker** marks the 22 that Claude doubts most.
- **Medisyne.** Every text in the app about doses, bottles and slaughter, English beside Afrikaans. The 20 to read slowly stand first. Each can be changed.
- **Skerms.** Three screens that use the chosen words at once. A tap on a word goes back to it.
- **On paper.** [Three pages to print](words-on-paper.pdf), with room to write.

![The work page](1-work-page.png)

![One animal at the crush](2-one-animal.png)

![The last look before a dose](3-last-look-at-a-dose.png)

## Without an account

The shared page saves answers only for someone who is signed in and may write to it. For anyone else they stay on that phone, and **Kopieer my antwoorde** gives a text to paste in WhatsApp. The paper works without a phone.

## Checked

A computer chose words, typed its own, filled in a part at once, changed a sentence, saw the words change on the screens, and joined answers from two phones. Nothing falls off the page at 320, 360 and 1,200 pixels. The Medisyne part was only tried by running its code, not looked at in a browser. Not tried on a real phone.

## Change it

The words are in [src/words.py](src/words.py) and the medicine texts in [src/medicine.py](src/medicine.py). In `src/`, run `python3 build.py` for the page and `python3 paper.py` for the paper as a web page to print.

## Result

- **Gerrit, 25 December 2026:** the herd is **trop**, and Group 1 is **Groep 1**. Both are in the app. Nothing answered yet on the other words.
- **Gerrit, 26 December 2026:** a thumbs-up on the 8 medicine sentences, and on putting all 65 texts in that Afrikaans. He gets the full list on the page to check.
- **Gerrit, 26 December 2026,** after reading it: "I have no idea what onttrekkingsperiode mean. just do something with 'slag'". He chose **Mag vir 21 dae nie geslag word nie**. It is in the app. The [paper](words-on-paper.pdf) still has the old word.
- **Gerrit, 26 December 2026,** asked whether **slagdatum**, **lotnommer** and **etiket** should become plainer: "no these are fine". All three stay, so nobody has to ask again.
- **Gerrit, 26 December 2026,** in his review of the settings: Join a farm is **Sluit aan by ’n plaas**.

Save each answer here in the farmer's own words, with the area and never the name.
