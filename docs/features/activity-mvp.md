---
title: Try the Flutter Activities MVP
summary: Record work from a confirmed cattle list, recover a session and export an Excel copy from one phone.
status: draft
share: true
updated: 2026-12-19
---

# Try the Flutter Activities MVP

The first build answers one question. Can the person at the crush leave with a completed list that saves typing that evening? The screen design can change after review. See the [original interaction study](activities.md) and the [deferred ideas](../plans/product-experience.md#nice-to-haves).

**Test with invented records first.** This build keeps activities on one device. It does not post them to the shared herd, populate the existing animal history or synchronise them with another phone. Keep the normal register and paper backup. Export before clearing data, replacing a device or removing the app.

### Sample downloads

**The app on this page has been replaced.** The new app is described in [How the code is laid out](../../stockman/README.md). This page stays as the record of the first trial. Its sample downloads have stopped. [StockMan checks](https://github.com/GerritSt/StockMan/actions/workflows/checks.yml) also supplies a separate example workbook made by the export test. Look under Artifacts. The downloads are ZIP files retained for 14 days. The workbook uses four invented cattle, with one corrected weight, a skipped vaccination and incomplete rows.

## Try it in five minutes

1. Use the sample app. Under **Start a session**, select **Weigh**, then **Vaccinate**. Enter a made-up product and batch. Choose **Sample Farm / Ridge** and select the four loaded tags. Check the selection before starting.
2. Search **17**. Choose **0017** using the colour and ID. Enter **348,5** kg. Save the weight. Leave vaccination outstanding and return to the list. One weight should appear, with no vaccination implied.
3. **Pause**, close the sample, reopen and resume. Find 0017 again. Skip vaccination with reason **Needs review**. Correct the weight to **348.7** and give a reason. Check the original in entry history.
4. Complete or explicitly skip both jobs for each remaining animal. Review each job's totals. The session counts distinct animals still needing any action. A skip stays separate from completed work.
5. Open **Review and export**. Export an Excel copy. Check that 0017 is distinct from 17, the corrected weight is numeric, skipped cattle are visible and unused results remain outstanding. Check the reasons before locking. A locked session is read-only in this build.
6. **Reuse activities**. Confirm a fresh roster and new product and batch. Previous results must stay in the first session. Try adding **Inspect hooves** with choices **OK, Recheck** and editing its name after starting a session. The earlier session keeps its original template.

## Look up an animal

Open **Activities → Cattle register**. Choose a camp to load its list, or choose a dated list from a saved session. A saved list contains only the selected animals. It stays available if the camp lookup fails. A saved tag or camp describes that session and may have changed since.

1. Search for **17** in Ridge. Check the colour and animal ID before choosing **0017**. An exact match appears before partial matches. Two animals with the same tag require a choice.
2. Open the animal. Review the latest recorded weight and open work on this phone. A skip stays visible and never counts as a vaccination. Expand a corrected result to check the previous value and reason.
3. During entry, tap the history icon beside the tag. Go back to continue without losing the draft. Only saved results appear in history.

The card reads this user's local Activities records across camps on one farm. It omits other phones, the old online weight and treatment logs, and results on other farms.

## What is included

- Weighing, explicit vaccination confirmation, an ear-tag check and custom confirmation, choice or short-note templates. The order you tap the activities determines the capture order.
- A selected subset of tagged animals from one camp. Only animals you confirm are expected. The app cannot certify that a network response contains the entire camp. If uncertain about a tag, leave it outstanding.
- An account-specific local journal with frozen activity definitions and cattle IDs, reasoned skips and corrections. Confirmed records survive closing the session. Unsubmitted fields are temporary. A repeated real measurement requires another session in this version.
- One new workbook per export, with a row per animal and activity. Includes IDs, current outcomes and times in UTC. No source workbook is opened or modified. Worksheet columns remain provisional until we see an example.

## How to judge the trial

Measure preparation, time per head, wrong matches, skipped actions, correction effort and evening retyping. Stop on a silent wrong-animal save, lost confirmed data or exposure across users. Compare one combined pass with separate jobs. Look at what the farmer needs to do with a skip after the animals have left the kraal.

## Limits

The sample uses two invented camps. The signed-in app uses the existing herd read and needs a connection to prepare a new list. Capturing against a saved list is local. Availability after restart in the signed-in app still depends on the existing login session. Access revocation, shared closure, real-device recovery and data protection on shared phones need validation before a pilot. This is not a complete clinical register. No automated schedules, AI, equipment, workbook import or predictive reports are included.
