---
title: Store texts and pictures (draft)
summary: What people read and see on Google Play and at Apple, in English and Afrikaans, for the test version.
status: draft
share: true
updated: 2026-12-24
---

# Store texts and pictures

> **Draft for Gerrit and Ignus to change.** Claude wrote it on 24 December 2026. It names only what the app in `feature/ignus-version` can do today. Add a job here only when it works in the version that is uploaded. **StockMan is the working name.** Check that the name is free before anything is made with it.

**Afrikaans.** Google Play takes an Afrikaans listing. The App Store doesn't, so iPhone users see the English one. The app itself speaks only English today, and the Afrikaans text says so.

## Google Play · English

**Name** (30 characters at most)

```text
StockMan: cattle records
```

**Short description** (80 at most)

```text
Weigh, vaccinate and find any animal. Works at the crush without signal.
```

**Full description** (4,000 at most)

```text
Your herd, on your phone.

StockMan is a record book for cattle farmers. Write down each weight and vaccination once, at the crush, and take the finished list home.

THIS IS A TEST VERSION. Keep your own register next to it, and tell us what is wrong or missing.

AT THE CRUSH
• Choose the groups and the jobs, then work through your cattle one by one
• Type a tag and get the right animal. 0017 and 17 stay two animals.
• See who still has to be weighed or vaccinated
• Confirm each dose yourself, with its product, batch and expiry date
• Get a warning when a weight looks unusual
• Skip an animal or correct a mistake, with the reason kept

WITHOUT SIGNAL
• Sign in once, then work without internet
• Everything is saved on your phone first
• Close the app halfway and go on where you stopped

YOUR HERD
• Put cattle in groups, and move a whole group to another camp
• Open an animal to see its history

AFTERWARDS
• Take the result as Excel, as Word or on paper
• Nothing to type again

TOGETHER
• Invite people with a code
• Choose what each person may do: farmer, foreman or worker
• With signal, everyone sees the same herd

Try it first with the sample farm. Its cattle are invented.

No adverts. We don't sell your information.
```

## Google Play · Afrikaans

**Naam**

```text
StockMan: beesrekords
```

**Kort beskrywing**

```text
Weeg, ent en kry enige bees dadelik. Werk by die drukgang sonder sein.
```

**Volledige beskrywing**

```text
Jou kudde, op jou foon.

StockMan is 'n rekordboek vir beesboere. Skryf elke gewig en inenting net een keer neer, by die drukgang, en vat die klaar lys huis toe.

HIERDIE IS 'N TOETSWEERGAWE. Hou jou eie register langsaan, en sê vir ons wat verkeerd is of kortkom. Die app self is nou nog net in Engels.

BY DIE DRUKGANG
• Kies die groepe en die take, en werk dan jou beeste een vir een deur
• Tik 'n oorplaatjie in en kry die regte dier. 0017 en 17 bly twee diere.
• Sien wie nog geweeg of ingeënt moet word
• Bevestig elke dosis self, met die produk, lotnommer en vervaldatum
• Kry 'n waarskuwing as 'n gewig vreemd lyk
• Slaan 'n dier oor of maak 'n fout reg, en die rede word gehou

SONDER SEIN
• Teken een keer in, en werk dan sonder internet
• Alles word eerste op jou foon gestoor
• Maak die app halfpad toe en gaan aan waar jy opgehou het

JOU KUDDE
• Sit beeste in groepe, en skuif 'n hele groep na 'n ander kamp
• Maak 'n dier oop om sy geskiedenis te sien

NA DIE TYD
• Kry die uitslag as Excel, as Word of op papier
• Niks om weer in te tik nie

SAAM
• Nooi mense met 'n kode
• Kies wat elkeen mag doen: boer, voorman of werker
• Met sein sien almal dieselfde kudde

Probeer dit eers met die voorbeeldplaas. Die beeste daar is uitgedink.

Geen advertensies nie. Ons verkoop nie jou inligting nie.
```

## Apple

Only the test texts are needed for TestFlight. The rest is for the App Store, at production.

**What to test** in TestFlight

```text
Open the sample farm. Start a session with one group and choose Weigh and Vaccinate. Weigh an animal, then close the app and open it again without internet. Is everything still there? Finish the session and save it as Excel. Tell us where you got stuck.
```

**Beta description**

```text
StockMan is a record book for cattle farmers. Weigh and vaccinate at the crush, also without signal, and take the finished list home as Excel, Word or on paper. This is a test version, so keep your own register next to it.
```

**Name** (30 at most)

```text
StockMan: cattle records
```

**Subtitle** (30 at most)

```text
Weigh and vaccinate your herd
```

**Keywords** (100 at most)

```text
cow,livestock,farm,herd,beef,weigh,vaccine,ear tag,camp,kraal,ranch,register,offline,bees,boer
```

**Description:** the English text above, without the capital headings if they look too loud there.

## Other fields

| Field | Proposed |
| --- | --- |
| Category | Business at both stores |
| Countries | South Africa only for the test and the Beta, as [suggested before](../plans/stages/3-beta/beta.md#to-decide) |
| Price | Free. An app that was once free on Google Play [can't become paid](https://support.google.com/googleplay/android-developer/answer/6334373?hl=en). A subscription inside a free app stays possible. |
| Default language | English (South Africa) if offered, otherwise English (United Kingdom) |
| Support email and website | **[on the business's own domain]** |

## Pictures

Take them from the app on a phone, in the **sample farm,** never from a real farm. Hide names and email addresses of real people.

| | Google Play | Apple |
| --- | --- | --- |
| Icon | 512 by 512, PNG | 1024 by 1024, inside the app |
| Wide picture | 1024 by 500, no transparency | None |
| Phone pictures | 2 to 8. At least 4 with a short side of 1080 or more to be recommended by the store. | 1 to 10, of 1206 by 2622 or 1179 by 2556 |
| iPad pictures | Not needed | Only if the app runs on iPad, 2064 by 2752 |

**One set of phone pictures of 1206 by 2622 fits both stores.** Sizes from [Google](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) and [Apple](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/), read on 24 December 2026.

| | Picture | Words on it, English | Afrikaans |
| --- | --- | --- | --- |
| 1 | The number pad with **Save 348.5 kg for 0017** | Weigh at the crush | Weeg by die drukgang |
| 2 | The session list with work still to do | See what is left | Sien wat oorbly |
| 3 | Confirming a dose with product and batch | Confirm every dose | Bevestig elke dosis |
| 4 | The herd list with 0017 and 17 | Find the right animal | Kry die regte dier |
| 5 | The farm page with groups and camps | Know where each group is | Weet waar elke groep is |
| 6 | A finished session as an Excel file | Take the list home | Vat die lys huis toe |

**Still missing:** the real logo. The project has only a simple ear tag as a stand-in, and the iPhone project has no icon at all. A logo and a wide picture go through a design round with Gerrit.
