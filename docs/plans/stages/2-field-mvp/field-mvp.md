---
title: Stage 2 · What the field MVP is
summary: One farm completes a real working day while its normal register stays in charge.
status: draft
share: true
updated: 2026-12-22
---

# Stage 2 · Field MVP

**Does the result match a real working day on one farm?** The field MVP is the first time a farmer uses StockMan on real cattle. The founders are there and the farm's normal register stays the official record.

**Agreed.** This stage follows Alpha, one person records at a time, and the activities below. **Proposed.** Everything else on this page, including the pilot itself.

## Who it is for

One commercial beef farm that has agreed to take part. The person at the crush records. The farmer checks the result that evening.

## What it should do

1. **Find the right animal** from a list prepared for that farm and camp.
2. **Record once**, with weighing and vaccination kept separate.
3. **Catch costly mistakes** before saving, and correct them with a reason afterwards.
4. **Keep working** through lost signal, a restart and a slow phone.
5. **Keep records private to the farm**, and let a second authorised phone read what was received.
6. **Show what is left to do** before the cattle leave.
7. **Finish the spreadsheet** in one agreed layout, with nothing typed twice.

[Product experience](../../product-experience.md#mvp--one-complete-working-day) tracks each of these against what the app does today.

## Activities

**Agreed by Gerrit on 22 December 2026 and widened by him on 23 December**, from the [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md). This sets the scope and does not approve building.

- **From Alpha:** weigh and vaccinate. Record the vaccine's expiry date with the product and batch.
- **Straight after Alpha:** print a finished session or save it as Word, next to Excel. The [design](../../../design/brief.md#when-something-goes-wrong-or-changes) is agreed.
- **New, animal by animal:** check ear tags, inspect an animal (such as hooves, eyes or udder), score body condition, deworm and check pregnancy.
- **New, on their own page:** treat, dip, birth, death, buy, sell, move, count, new tag and missing.

Gerrit chose to have all 17 jobs ready before the farm starts, knowing that it starts later. The [draft design](../../../design/common-activities.md) shows how each works and what is not settled. Births, purchases, sales and deaths change StockMan's own list. The farm's register stays the official record, and simple birth and pregnancy records are not full breeding management.

## What it leaves out

Several people recording in the same session, store release, billing, full breeding management, forecasts, scales and readers, and moving the farm's whole register into StockMan. See the [trial boundaries](../../../product/prd.md#trial-boundaries).

## Before it starts

1. Alpha is accepted and Gerrit has approved the scope of this stage.
2. The [business account](../../../adr/0002-business-account.md), [design](../../../architecture/overview.md) and [data model](../../../architecture/data-model.md) have been reviewed before any backend work. Connect one job first, then prove independent weights and vaccinations.
3. [Farm access](../../../architecture/access.md), corrections, offline recovery, sync, backup and restore work with invented data. The [farm-wide checks](../../../features/verification.md) are confirmed.
4. The farm has consented and knows its own register stays in charge.
5. One named contact for farm support and one for technical problems, kept in private notes.

## Done when

Every row reconciles, nothing was retyped, the seven trial stories and the [field scorecard](field-mvp-testing.md#field-scorecard) pass, and the farmer wants to use it again. If the spreadsheet is right but the farmer would go back to paper, find out why before adding farms.

## To decide

- Which farm, which working day and which spreadsheet layout?
- How does the app get onto the farm's phone?
- Who may correct a weight during a session and after it closes?
- How long may a phone work without signal before it must check access again?

Next: [how the field MVP is tested](field-mvp-testing.md).
