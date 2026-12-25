---
title: Write down a visit of the vet
summary: Which vet came, what was done with which cattle, the medicine with its days no slaughter, and the report as a photo now or later.
updated: 2026-12-25
---

# Write down a visit of the vet

**This is in Ignus's version since 25 December,** together with [loading a list from Excel](load-excel-list.md). Gerrit said “Yes, bring them in”. The copy that has both is `mvp.7`.

## What it does

**Vet's visit on the Work page opens one form.** The button at the bottom says what is still missing. A vet who came before can be picked. A visit can be about some cattle, or about none when the vet only gave advice.

![An empty form, choosing the cattle, a filled form, and the last look at the medicine](pictures/vet-visit-form.png)

**Medicine has its own last look.** It names the cattle, the medicine, who gave it and until when there is no slaughter. Only then it is saved. Every animal that got it shows the slaughter date, the same as after the farmer's own medicine.

**The report is a photo.** Take it now, or choose one that came by WhatsApp. When it comes later, the visit waits under Needs attention until the photo is there. The visit and its report stand on the card of each animal.

![The Work page afterwards, a report that comes later, the card of 0017, and the report](pictures/vet-visit-after.png)

## Where to look

- `stockman/lib/farm/vet_visit.dart` has what is remembered of a visit, and the rules.
- `stockman/lib/screens/work/vet/` has the form, the last look and the report.
- `stockman/lib/screens/words/vet_words.dart` has the sentences.

## How it was tested

Every vet, animal and report was invented.

| Tried | Result |
| --- | --- |
| A visit with medicine for two cattle, on a normal and on a very small phone | Nothing is saved before the yes. Only those two get the slaughter date. |
| An animal that already had a later slaughter date | The later date stays |
| A visit of last week, written down today | The days count from the visit |
| The app closed and opened, then the report added | Everything is there once |
| Undo right after saving | The visit, its medicine and the slaughter date are gone. The history still shows that it was undone. |
| A full phone while saving | The form stays, with the photo on it, and trying again works |
| The steps for this on 2 January, on the sample farm | Each did what the page says |
| Two phones without signal, one adds the photo and one says there is no report | The photo stays on both |

**Not tested:** the camera of a real phone, and how long a photo takes to reach the second phone with weak signal.

## What I decided

- **Take a photo asks where it comes from.** The design left that to the phone. The app has to ask it itself.
- **A report that never comes can be put away** with No report. Otherwise it would wait for ever.
- **A photo is made smaller,** to 1600 dots on its long side. A page can still be read, and it can be sent with weak signal.
- **When two phones disagree about a report, the photo counts,** so that it is never lost.
- **Vet's visit is the seventh button on the Work page.** So the lists on that page start one row lower.
- **A missing animal can't be chosen** for a visit, the same as for a dip or a treatment.
- **A worker does not get the button yet,** because the agreed page is that of the farmer. The rules already allow it.

## Still open

- **Results for each animal,** such as who is pregnant. They go into a session with that job.
- **A PDF report** can't be added, only a photo.
