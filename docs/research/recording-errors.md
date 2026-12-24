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

Reviewed [the ActivityBook](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) and [session screen](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/session_view.dart) at 7d296d1. Weights must be positive with at most three decimal places. Product and batch must be present. The vaccination button names the animal and requires an explicit tap. An existing result needs a correction reason and a matching predecessor. A valid-looking number can still be wrong. Neither a tap nor a photo proves that a treatment was given.

## Start with one recorder and a prepared list

| Risk | Proposed check before saving | Limit |
| --- | --- | --- |
| 17 and 0017 are both in the list | Show the full tag with group or distinguishing details next to the action. Ask for an explicit match. Let the recorder set an uncertain reading aside without attaching it to either animal. | A correct weight linked to the wrong animal can pass every value check. |
| Enter 3480 instead of 348 kg | Keep kg fixed and show the full value in the save button. Compare with the last dated weight and time elapsed if available. Ask for a fresh reading on a surprising change. | A real change, old history or a first weighing needs judgement. No universal cutoff has been chosen. |
| Enter 384 instead of 348 kg | Try a blind second entry on flagged readings or compare the manual entry with a fresh scale image. Show both if they differ. | Both values can be plausible. Never silently substitute the expected value. |
| Touch the wrong control | Keep selecting an animal separate from confirming an action. Test hold to confirm against a single labelled button. Keep the next action away from the previous save position. Ignore repeated taps. | A hold costs time. Keep an accessible alternative. A weight never implies vaccination. |
| Type the wrong batch once for a whole list | At setup, compare product and batch with the current bottle. Try scanning or a label photo with independent entry. Show both fields throughout. On a bottle change, recheck the batch before continuing. | If the batch changes, preserve earlier entries and start a new job for remaining animals. A product code alone cannot verify a batch. |

Stop invalid formats and ambiguous assignments. Flag unusual but possible results and let the recorder recheck or leave the job pending. Preserve a confirmed exceptional measurement and how it was verified. Keep unchecked drafts out of completed counts, reports and later comparisons.

## When a camera helps

A stored photo is useful during review. To prevent entry errors, use it before saving. Select the animal first, frame only the current scale display, check units and stability, then compare a fresh on-device reading with the typed value. On disagreement, inspect the display again. On unreadable digits, retry or use an explicit manual check. Discard the image after checking unless retention is separately agreed. A previous frame must never follow the next animal.

Compare three modes. Manual entry works on any scale. A phone camera could read older displays without a data link. A compatible indicator supplying a new stable weight alongside a confirmed animal ID removes retyping. In every mode check the animal, clear the previous reading and distinguish a retry from two animals that happen to weigh the same.

## Evidence checked on 21 December 2026

- [Google ML Kit for Android](https://developers.google.com/ml-kit/vision/text-recognition/v2/android) documents a bundled recogniser and the effect of focus and resolution. This offers an offline experiment. Accuracy on segmented displays, glare and decimal points at the crush remains unknown.
- [GS1 identifier 10](https://ref.gs1.org/ai/10/) represents a lot or batch. Check which fields are actually encoded on local packaging. Preserve leading zeros and letters.
- [Tru-Test 5000 series release notes, page 9](https://us.tru-test.com/sites/default/files/2024-10/5000%20series%20Software%20Release%20Notes_v4.3.3.pdf#page=9) show stable-weight recording with an ID requirement as an option. This illustrates a workflow. Compatibility with StockMan and the equipment at a pilot farm is unverified.

## Small comparison

Run the [same synthetic list](kraal-workflows.md) offline in alternating order with manual checks, camera checks on exceptions and camera checks on every animal. Include a plausible transposition, a missing decimal, an obscured display, an old reading, similar tags, a legitimate outlier, two equal weights, an interruption after weighing and a batch change. Compare against independently recorded answers. Count mistakes saved, mistakes caught, false warnings, unreadable photos and seconds per animal. Count the animals affected by a batch error too. Stop if a wrong animal is silently credited. No field measurements yet.
