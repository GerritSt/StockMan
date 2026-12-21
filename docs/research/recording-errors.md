---
title: Preventing recording mistakes at the crush
summary: Compare manual checks, photography and direct scale input for one recorder.
status: draft
share: false
updated: 2026-12-21
---

# Preventing recording mistakes at the crush

**21 December 2026.** Which mistakes can a single recorder catch before the animal leaves, without slowing down every normal entry? Prevention comes first. Keep corrections available when a mistake gets through. The [owner setting](../adr/0009-farm-verification.md) is agreed. See [Verification at the crush](../features/verification.md) for the proposed defaults, effort estimates and development order. The options below are proposals.

## What the app checks

Reviewed [the ActivityBook](../../stockman/lib/src/features/activities/activity_book.dart) and [session screen](../../stockman/lib/src/features/activities/session_view.dart) at 7d296d1. Weights must be positive with at most three decimal places. Product and batch must be present. The vaccination button names the animal and requires an explicit tap. An existing result needs a correction reason and a matching predecessor. A valid-looking number can still be wrong. Neither a tap nor a photo proves that a treatment was given.

## Start with one recorder and a prepared list

| Risk | Proposed check before saving | Limit |
| --- | --- | --- |
| 17 and 0017 are both in the list | Show the full tag with group or distinguishing details next to the action. Ask for an explicit match. Let the recorder set an uncertain reading aside without attaching it to either animal. | A correct weight linked to the wrong animal can pass every value check. |
| Enter 3480 instead of 348 kg | Keep kg fixed and show the full value in the save button. Compare with the last dated weight and time elapsed if available. Ask for a fresh reading on a surprising change. | A real change, old history or a first weighing needs judgement. No universal cutoff has been chosen. |
| Enter 384 instead of 348 kg | Try a blind second entry on flagged readings or compare the manual entry with a fresh scale image. The first entry stays hidden under [decision 0010](../adr/0010-weight-recheck.md). | Both values can be plausible. Never silently substitute the expected value. |
| Touch the wrong control | Keep selecting an animal separate from confirming an action. Test hold to confirm against a single labelled button. Keep the next action away from the previous save position. Ignore repeated taps. | A hold costs time. Keep an accessible alternative. A weight never implies vaccination. |
| Type the wrong batch once for a whole list | At setup, compare product and batch with the current bottle. Try scanning or a label photo with independent entry. Show both fields throughout. On a bottle change, recheck the batch before continuing. | If the batch changes, preserve earlier entries and start a new job for remaining animals. A product code alone cannot verify a batch. |

Stop invalid formats and ambiguous assignments. Flag unusual but possible results and let the recorder recheck or leave the job pending. Preserve a confirmed exceptional measurement and how it was verified. Keep unchecked drafts out of completed counts, reports and later comparisons.

## Testing a weight prediction

**21 December 2026 · Proposal for manual weighing.** Can we catch a plausible typing slip with fewer interruptions than a narrow weight limit? [Hidden re-entry](../adr/0010-weight-recheck.md) is agreed. The following experiment is separate from the [basic read-back](../../tasks/2026-12-21-weight-confirmation.md). No thresholds have been validated on a farm.

**Evidence checked 21 December 2026.** [Angus New Zealand](https://angusnz.com/our-resources/how-to-use-the-data/pays-to-weigh/) explains variation with grazing and gut fill. [Meat & Livestock Australia, p. 76](https://www.mla.com.au/contentassets/4ab3ba681c1d4505ae2d70ea8ca3d91e/b.nbp.0641_final_report.pdf#page=76) illustrates how drinking can distort apparent gains. [FAO](https://www.fao.org/4/x5469e/x5469e08.htm) also identifies pregnancy and calving. A [touchscreen number-entry study, 2016](https://www-users.york.ac.uk/paul.cairns/pubs/Tu_IwC2016.pdf#page=10) observed swaps, substitutions, missing and extra digits and decimal errors. Its participants were not a farm sample. These sources motivate test cases and provide no StockMan error rate or cutoff.

**Reference.** Use only [eligible prior readings](../architecture/activities.md#verification-settings). For a simple trial with three comparable points, estimate daily change as (latest kg − oldest kg) / elapsed days. Add that rate times days since the latest weighing to the latest kg. Check that the middle reading supports the trend. Allow loss. Test against using the latest weight alone. Do not extrapolate a growth rate indefinitely or across a known change such as calving. With long gaps, noisy data or a changed group, widen the range or abstain. With one previous weight show it and its date. With no useful reference keep the normal tag and kg checks and use only independently reviewed limits if available. No silent herd average. Later compare similar animals' gains over the same period to account for a shared change of feed.

**Synthetic trial only.** For the [0017 example](../features/verification.md#when-to-read-the-scale-again), 32 kg in 60 days gives 348 kg after another 30 days. Test these bands for this example only.

1. Within 5% of the estimate inclusive, accept an otherwise valid entry normally. A swap alone is weak evidence.
2. Over 5% through 12% inclusive, ask for re-entry only if swapping one adjacent pair of integer digits yields a valid value within 5% and at least halves the absolute error. Preserve fractional digits, reject new leading zeros and ignore identical swaps. A 384 reading differs by 36 kg and 348 by zero. A 370 reading passes this trial even though some errors could produce it.
3. Beyond 12% in either direction, recheck regardless of the explanation. Factor-of-ten slips generally fall here. Avoid searching every possible replacement digit. That can make almost any value look suspect. Never use a candidate as the saved weight.

**Sanity check.** Enumerate every whole kg from 307 to 389 inclusive, the 83 integers in the outer band. A swap into the inner band alone flags 26 values, including 354. The combined rule flags 12 (313–316, 324–325, 373–375 and 383–385). A narrow 5% cutoff alone flags 48. These counts describe possible inputs, not probabilities. A real 384 still triggers and a mistaken 354 can slip through. Hidden re-entry cannot resolve a wrong animal or an inaccurate scale.

**Next test.** Use independently verified, time-ordered readings with permission. Predict each from earlier data only, split by weighing interval and class, and measure the distribution of actual errors on held-out sessions. Compare last weight, simple trend and trend plus swaps. Plant typos separately. Report missed errors by type, unnecessary rechecks per 100 correct readings and seconds added. Test a first weight, same-day reweigh, correction, calving, drought and long gaps. Decide when history is comparable and how often interruptions are acceptable before choosing production limits.

## When a camera helps

A stored photo is useful during review. To prevent entry errors, use it before saving. Select the animal first, frame only the current scale display, check units and stability, then compare a fresh on-device reading with the typed value. On disagreement, inspect the display again. On unreadable digits, retry or use an explicit manual check. Discard the image after checking unless retention is separately agreed. A previous frame must never follow the next animal.

Compare three modes. Manual entry works on any scale. A phone camera could read older displays without a data link. A compatible indicator supplying a new stable weight alongside a confirmed animal ID removes retyping. In every mode check the animal, clear the previous reading and distinguish a retry from two animals that happen to weigh the same.

## Evidence checked on 21 December 2026

- [Google ML Kit for Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android) documents a bundled recogniser and the effect of focus and resolution. This offers an offline experiment. Accuracy on segmented displays, glare and decimal points at the crush remains unknown.
- [GS1 identifier 10](https://ref.gs1.org/ai/10/) represents a lot or batch. Check which fields are actually encoded on local packaging. Preserve leading zeros and letters.
- [Tru-Test 5000 series release notes, page 9](https://us.tru-test.com/sites/default/files/2024-10/5000%20series%20Software%20Release%20Notes_v4.3.3.pdf#page=9) show stable-weight recording with an ID requirement as an option. This illustrates a workflow. Compatibility with StockMan and the equipment at a pilot farm is unverified.

## Small comparison

Run the [same synthetic list](kraal-workflows.md) offline in alternating order with manual checks, camera checks on exceptions and camera checks on every animal. Include a plausible transposition, a missing decimal, an obscured display, an old reading, similar tags, a legitimate outlier, two equal weights, an interruption after weighing and a batch change. Compare against independently recorded answers. Count mistakes saved, mistakes caught, false warnings, unreadable photos and seconds per animal. Count the animals affected by a batch error too. Stop if a wrong animal is silently credited. No field measurements yet.
