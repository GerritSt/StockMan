---
title: One animal at any time: treat, new tag, missing, death and a reminder
status: done
done: 2026-12-25
phase: Build
who: Unclaimed
estimate: 3
actual: 1
order: 21
created: 2026-12-24
from: Gerrit asked on 24 December 2026 to add the other activities to Ignus's version
branch: feature/team-animal-jobs
story: P2
design: docs/design/mockups/2026-12-24-fourth-review/README.md
outcome: The farmer opens an animal anywhere and records what happened to it, without a session.
contract: The animal card and its forms. They save through farm/treatment.dart, farm/attention.dart, farm/in_and_out.dart and changeTag, and undo through farm/undo.dart.
acceptance: From the card of 0017 the farmer can treat, give a new tag, mark missing and found, record a death, set a reminder with a day and time, and answer a check. Each can be undone right after saving. A treatment and a death have a last look first. A dose far from the label is typed twice. Closing with something typed asks first. A worker sees no death.
depends: 2026-12-24-other-jobs-record
owns: stockman/lib/screens/herd/animal_card.dart stockman/lib/screens/herd/animal_details.dart stockman/lib/screens/herd/change_group.dart stockman/lib/screens/together/first_tag.dart stockman/lib/screens/people/product_sheet.dart stockman/lib/screens/people/medicine_page.dart stockman/test/screens/herd/animal_card_test.dart docs/build-log/animal-jobs.md stockman/lib/screens/herd/animal_jobs/treat.dart stockman/test/screens/herd/animal_jobs/treat_test.dart
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. After trying it, Gerrit wrote: "I am not seeing the other activities in the ignus mvp, can you add those as wel".

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then [The other common jobs](../docs/plans/stages/2-field-mvp/mvp-code-design.md#the-other-common-jobs) in the code design.

**Look at.** Open the [final design](../docs/design/mockups/2026-12-24-fourth-review/README.md) by its `index.html` in a browser. Under **All steps**, go through "One animal, any time" and "What needs attention". The words, order and forms there are what Gerrit reviewed. Its source is in `src/2-app.js` and `src/6-medicine.js`. The [common jobs](../docs/design/common-activities.md) say what each job asks and changes.

**Build.**

- The buttons on the card: Treat, New tag, Change group, Remind me, Birth, Sell, Missing and Death. Birth and Sell open `openBirth` and `openSell` of task 22, which are plain pages until then.
- A form for each inside the card, one file each in `animal_jobs/`.
- What needs attention on this animal at the top of the card, with its button.
- The card of an animal that was sold or died, with its history and **Put back in the herd**.
- Treat and Dip as uses of a product on the Medicine page.

**Fixed.** Tag with colour wherever an animal is named, and the button repeats the tag or the number of cattle. Every button asks `may` first. Records are only written through `FarmBook`. Nothing typed is lost when saving fails.

**You decide.** How each page is built. Write down in the build log what you chose and why.

**Failure to prevent.** A treatment or a death stands on the wrong animal.

**Outside this task.** Photos, places to inject, the label sheet.

**Before you finish.** In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Make pictures at 360 pixels and look at them beside the design. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/animal-jobs.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: worker-20dc597b. The farmer opens an animal anywhere, sees at the top what waits for it, and records what happened: a treatment, a new tag, another group, a reminder, missing, or a death. Each is a small form inside the card, with the tag of the animal above it and its number on the button. A treatment with medicine and a death show everything once more before they are saved. After saving, the card closes and Undo stands at the bottom of the page. An animal that was sold or died keeps its card, and a farmer or foreman can put it back in the herd. Failure to prevent: a treatment or a death on the wrong animal. Not here: photos, places to inject, the label sheet, the pages for birth and sell, and the list on the Work page. Proof: each job saved, undone, refused without anything lost, and left halfway, as farmer and worker, with the look-alike 17 untouched, and pictures beside the design at 360 and 320 pixels.

Evidence: `flutter analyze` is clean, `dart format --line-length 110` changes nothing, and all 849 tests pass, together with seven jobs in a session and the pages for a birth and a sale. The tests in `test/screens/herd/animal_jobs/` save and undo each job, as farmer and worker, with a full phone, with a sale on another phone while a form is open, and 320 pixels wide with letters 1.3 times as large. Twenty-nine faults put in on purpose are all caught. Pictures at 360 pixels were laid beside the final design. The last look before saving is one part now, in `screens/look/last_look.dart`, also for a sale and a purchase. Not tried on a real phone. See the [build log](../docs/build-log/animal-jobs.md).

Next: the Work page can open an animal with `openAnimal(context, id)`, or straight at its check with `job: AnimalJob.check`. For Ignus: is one reminder for each animal enough?
