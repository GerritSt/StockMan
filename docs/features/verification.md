---
title: Verification at the crush
summary: What to check before saving a weight or vaccination, and which safeguards to build first.
status: draft
share: true
updated: 2026-12-21
---

# Verification at the crush

**Agreed on 21 December 2026.** StockMan supplies a default for each activity. The farm owner can change it for everyone recording that activity on that farm, including the owner. In a combined session, weighing and vaccination can have different rules. [Individual settings](../plans/product-experience.md#nice-to-haves) can wait.

**Recommendation.** Start with the animal, the bottle and the action being confirmed. These checks work on an ordinary phone and can catch errors before the animal leaves. A photo of the right weight still leaves a bad record if it belongs to the wrong animal.

The levels, default choices and build order below are proposals. The [current phone build](activity-mvp.md) already checks positive kg, requires a product and batch, names the animal on the confirmation button and protects previous results. It has no owner settings yet.

## What the owner would choose

Open the farm, choose an activity and select a level. Show exactly what the recorder will be asked to do. Offer **Restore default** for that activity.

| Proposed level | Weigh | Vaccinate |
| --- | --- | --- |
| Basic | Check the tag, value and kg before saving. | Check the product and batch at setup. Confirm each animal explicitly. |
| Standard · suggested default | Also show the last dated weight. Ask for hidden re-entry on a suspicious weight. | Also recheck the label when changing bottles. Use a deliberate confirmation for each animal. |
| Strict | Require an independent second reading for every weight. Start with hidden re-entry from the display. | Re-enter the batch from each bottle with the first entry hidden. Require a distinct confirmation step per animal. |

Keep invalid values, unresolved identities and accidental duplicate saves out of completed records at every level. A surprising weight can be genuine. Allow a recheck or leave it pending. A skip needs a reason. A pending result, a skip and a completed job must remain distinguishable.

**Example.** At North Farm the owner sets Weigh to Strict and leaves Vaccinate on Standard. When either the owner or a worker weighs 0017, each must verify the weight. Neither has to repeat the batch for every animal. South Farm keeps its own settings. Restoring the weighing default at North leaves vaccination unchanged.

For a simple custom check, use the same pattern. Basic requires an explicit answer, Standard also flags an unexpected response and Strict asks for a second deliberate check. Keep a custom “Vaccinated” tick separate from the dedicated vaccine record.

## When to read the scale again

**Agreed.** When a manual weight looks suspicious, [hide it and ask for a fresh entry](../adr/0010-weight-recheck.md). **Proposed for Standard.** Use the animal's recent history to decide when to interrupt. Keep the estimate off the keypad and never fill in a reading for the recorder.

Suppose 0017 weighed 300, 316 and 332 kg at 30-day intervals. Another 30 days at the same rate suggests about 348 kg. A change in feed, water intake or calving can make the estimate poor. The [trial rules](../research/recording-errors.md#testing-a-weight-prediction) use invented tolerances.

| What the recorder types | Proposed response for this example |
| --- | --- |
| 348.5 kg | **Save 348.5 kg for 0017**. One tap. |
| 354 kg | Save normally. Swapping digits gives 345, but both readings fit. |
| 384 kg | Recheck. The reading is well away from the estimate and a single swap gives 348. |
| 3480 or 34.8 kg | Recheck the scale, unit and tag. A shifted decimal could explain the gap. |
| 390 kg | Recheck even without a likely typo. A genuine 390 must still be recordable. |

**Proposed interaction.** On Save, replace the form with **Tag 0017 · Read the scale again** and an empty kg field. Hide the estimate, first reading, change and any suggested correction. Offer **Check reading** and **Leave outstanding**. Compare in grams, so 348,50 and 348.5 agree. Two matching entries save once, even for a surprising result. On a mismatch, say **Readings differ. Check the tag and scale.** Ask for a fresh blind reading. Accept two consecutive matches or leave it outstanding. Never choose the value nearest the estimate.

Keep each attempt tied to the same farm, animal, session and job. Leaving or restarting before verification clears the attempts and leaves that job unresolved. A correction keeps its previous saved result until a verified replacement succeeds. On a write error show the failure and allow retry. Only a successful local save completes weighing. Vaccination stays independent.

## Development order

Read from the top down. The ranking estimates mistakes avoided, animals affected and time saved at the crush against engineering effort, field friction and dependence on equipment. It assumes a phone, a manual scale display and intermittent signal. It is a judgement to test. No farm error rates or build times have been measured.

**Effort per row** estimates one developer's time for a first working version with focused checks, assuming its prerequisites exist. Small means up to two days, medium means three to five days, large means one to two weeks and very large means more than two weeks. Shared work overlaps. Hardware procurement, farm trials and rollout are extra. A high-value feature can rank late if few farms can use it yet. Within a group, prefer a check that prevents a wrong entry over one that only helps explain it later.

### First build · protect every session

| Rank and method | Farmer value | Effort and difficulty |
| --- | --- | --- |
| 1. Show full tag and distinguishing details beside Save | High. Keep 17 and 0017 distinct. Show group, colour, breed or sex where known. Require an explicit choice for similar matches. | Small. Reuse the animal card and preserve leading zeros. |
| 2. Check product and batch against the bottle | High. One typo could affect 100 animals. Enter once, read back both fields and keep them visible. Never prefill a previous batch on reuse. | Small. Extend the existing setup and confirmation screens. |
| 3. Separate selection from confirmation | High. Opening a row cannot tick it. Label the action with the tag, prevent rapid repeat taps and keep the next action away from the same spot. | Small. Check slow saves and fast taps. |
| 4. Show the exact weight on Save | High. Display “Save 348.5 kg for 0017”. Keep units fixed, handle comma and point and flag misplaced decimals. | Small. Reuse the existing numeric checks and test formatting. |
| 5. Warn on a repeat or an animal outside the list | High. Show the earlier result or wrong group before proceeding. Require a deliberate new weighing or correction. | Small for the current list. Cross-session checks need history. |
| 6. Confirm success and clear the last animal | Medium. Give a visible receipt and optional vibration or sound after saving. Keep unfinished jobs visible. Require a fresh animal selection on exit. | Small. Test interruptions, muted phones and repeated input. |
| 7. Change bottle without rewriting history | High. Recheck the label on each bottle. If the batch changes, start a new job for remaining animals and preserve the earlier batch. | Medium. Protect the boundary across pause and restart. |
| 8. Leave uncertain work pending | High. Set aside an unreadable tag or disputed reading. Review outstanding animals, skips and possible duplicates before release. | Medium. Recover drafts offline and exclude them from completed totals. |

### Next · make the checks adjustable

| Rank and method | Farmer value | Effort and difficulty |
| --- | --- | --- |
| 9. Compare with the last dated weight | High when history exists. Show change and elapsed time. Flag unusual gains, losses or values outside a reviewed range. Allow first weights. | Medium. Handle stale history, short intervals and genuine outliers. |
| 10. Ask for blind re-entry | High. Hide the first number. Read the scale or bottle again. For weight disagreements keep the next entry blind. | Medium. Keep both attempts tied to the same animal or bottle. Repetition costs time. |
| 11. Try hold to confirm | Medium. A short hold can catch a stray tick. Provide a clearly labelled accessible alternative. | Small. Test release, cancellation and use with gloves. |
| 12. Offer farm-wide activity levels | High. The owner can adopt stricter checks where errors matter without slowing every job. | Large. Requires owner permissions, saved defaults, offline rules and consistent enforcement. Build the local selection first. |
| 13. Try swipe to confirm | Medium. Compare with holding when hands are wet or gloved. | Small. Avoid competing with page swipes. Provide a button alternative. |
| 14. Try a second confirmation | Low for routine ticks. Useful when accepting an exception or changing a batch. Show the actual value again. | Small. Frequent prompts invite automatic tapping. |

Try one confirmation gesture at a time. Combining hold, swipe and a pop-up adds work without giving the recorder new information. The settings design starts with the first build. Rank 12 covers making it work across the farm once the individual checks exist.

### Then · pilot the methods that need data or equipment

| Rank and method | Farmer value | Effort and difficulty |
| --- | --- | --- |
| 15. Compare a fresh bottle photo with the entered label | High for long batches. Check product, lot and expiry where printed before the first animal. | Medium. Keep the current bottle in view and handle unreadable labels. |
| 16. Scan a product barcode or 2D code | High where labels encode the right fields. Check batch separately if the code identifies only the product. | Medium. Test real packaging, missing fields and leading zeros. |
| 17. Display an existing animal photo | Medium. Helps distinguish similar tags if a current picture exists. | Medium. Make the right image available offline and flag old images. |
| 18. Compare with similar cattle | Medium. Flag an outlier among animals of similar age, sex and group. | Large. Small or mixed groups can produce misleading warnings. |
| 19. Compare the scale with a photo before saving | Medium. Show the fresh display image beside the typed weight. Start with exceptions and compare with every animal. | Medium. Prevent reuse of an old frame. Taking a photo can slow the line. |
| 20. Read the scale display with the camera | High if reliable. Read digits on the phone to fill the weight or independently compare a typed weight. | Large. Test glare, segmented displays, units and missed decimal points offline. |
| 21. Read the bottle label with the camera | Medium. Suggest product, batch and expiry from printed text. Highlight uncertain characters for visual review. | Large. Labels curve and formats vary. Never guess a lot number. |
| 22. Scan printed ear tags | Medium on farms with compatible tags. Try QR or barcodes before recognising visible numbers. | Medium for codes. Dirt, movement and tag formats limit use. |
| 23. Read the result aloud or try voice entry | Medium with gloves. Read back “0017, 348 kilograms” or compare spoken digits with the display before saving. | Medium for read-back. Large for offline voice entry in a noisy kraal. |
| 24. Connect a scale directly | High for compatible farms. Accept a fresh stable weight over Bluetooth or a supported link and confirm the animal. | Very large. Device protocols, reconnects and stale readings need testing. |
| 25. Read electronic tags with RFID | High where electronic tags are in use. Check the scanned ID against the farm and session list. | Very large. Pair readers, handle nearby tags and allow manual recovery. |
| 26. Recognise ordinary tag numbers with the camera | Medium. Suggest a match on farms without scannable codes. Show close alternatives. | Very large. Test moving animals, damaged tags and similar digits. Never assign silently. |
| 27. Retain photos for later review | Low for prevention alone. May help resolve a disputed weight or batch later. | Large. Agree who can see images, how long to keep them and how to handle offline storage. |
| 28. Pair the reader and scale automatically | High at equipped kraals. Match one confirmed tag with one fresh stable reading and reset between animals. | Very large. Prove safe recovery from missed tags, stale weights and disconnects first. |
| 29. Allow different settings by person | Limited for an initial small team. Revisit when farms demonstrate a need for different checks on the same job. | Large. Requires clear precedence, staff changes and offline enforcement. [Deferred](../plans/product-experience.md#nice-to-haves). |

## What would change the order?

**Before buying or connecting anything**, identify the farm's scale and reader models and inspect sample labels. Move direct capture up if the equipment is common and a supported connection is available. If the scale has no data output, compare camera entry with manual checks. If most errors are wrong tags, prioritise identification first.

**Trial with invented records.** Alternate the order of manual checks, photos only on warnings and photos for every weight. Include 17 versus 0017, 348 typed as 384, two animals with the same weight, a repeated tap and a bottle change after animal 40. Verify animals 1–40 retain their original batch. Repeat after a restart with no signal.

Measure wrong records saved, errors caught, animals affected, false alarms, unreadable images and seconds per animal including setup and cleanup. Stop on a silent wrong-animal save. Keep the quickest approach that catches the planted errors reliably. A match between a photo and an entry cannot prove that the right animal was selected or that a vaccination happened.

See the [activity walkthrough](activities.md), [field trial](../product/prd.md) and [research behind the comparison](../research/recording-errors.md).
