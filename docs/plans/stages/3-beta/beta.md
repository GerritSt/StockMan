---
title: Stage 3 · What Beta is
summary: The app goes on Google Play and Apple's TestFlight so anyone can start using it.
status: draft
share: true
updated: 2026-12-22
---

# Stage 3 · Beta

**Will farmers find it, start on their own and come back?** Beta puts StockMan in the stores as a test version that anyone can join.

**Decided by Gerrit on 22 December 2026.** Beta is where the app goes on the Play Store and the App Store for people to start using it. The activities below are agreed too. **Proposed.** Everything else on this page, including a short step with invited farms first.

## Who it is for

Any commercial beef farmer who wants to try it, on Android or iPhone. They know it is a test version.

## How it opens

| Step | Who can join | Google | Apple |
| --- | --- | --- | --- |
| 1 · Invited | Three farms, plus extra testers if Google requires them | Closed test | TestFlight by invitation |
| 2 · Public | Anyone | Open test, which people can find on Google Play | TestFlight with a public link |

**Apple does not allow a beta on the App Store itself.** iPhone users install Apple's TestFlight app and open our link. The App Store listing comes with [production](../4-production/production.md). Google may also require the invited step first. See [the store rules](../../../research/store-readiness.md#public-beta-rules).

## What it should do

Everything the [field MVP](../2-field-mvp/field-mvp.md) does, and the following. Strangers will put real records in, so these must work before the public step.

1. **Start without a founder.** A farm can install the app, sign up, set up its account and prepare its first list.
2. **Repeat easily.** A second session on another day needs no new explanation.
3. **Keep records safe.** Unsent work and history survive an update, a lost phone and a restore from backup.
4. **Control access.** A farm can recover its account, assign a manager and remove a worker. Another farm sees nothing.
5. **Keep owners apart.** A manager can give each cattle owner a report of only their own animals.
6. **Let people leave.** A farm can export its records and ask for its account to be deleted.
7. **Offer help.** Clear errors and a support route that does not need a founder standing there.

## Activities

**Agreed by Gerrit on 22 December 2026**, from the [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md). This sets the scope and does not approve building.

- **From the field MVP:** all its activities.
- **New, ready before the public step:** record a death, and sell an animal, including sending it to slaughter. Animals that have left drop off the list, so they no longer show as missing. The invited farms can start without it. The sale page only knows about treatments recorded in StockMan, so it must never call an animal safe to slaughter.
- **New, any time in Beta:** deworm, dip or spray, and count the herd. The public step need not wait for them.

## What it leaves out

The App Store listing, charging without a separate decision, new modules, forecasts and equipment. See the [later list](../../product-experience.md#nice-to-haves).

## Before it starts

**Before the invited step**

1. The field MVP is accepted and that farmer wants to use StockMan again.
2. The problems found there are repaired and tested on a new build.
3. Store accounts, signing and the [checklist items](beta-testing.md#store-checklist) that the test channels need are ready.

**Before the public step**

4. The invited farms pass [their checks](beta-testing.md#checks).
5. Deaths and sales work and are tested.
6. The full store checklist is complete, and a bad update can be undone.
7. Someone is named to answer farmers, with hours they can keep.
8. Gerrit approves the exact build for each store.

## Done when

New farms sign up, finish a session and come back for a second one without private help. Their records reconcile and no critical failure is unresolved. Set the number of farms and the period before the public step opens.

## To decide

- Which three farms go first, and should they differ in size or in how they work?
- May a farm rely on Beta, or must it keep its own register beside it? Suggested: keep the register, and say so when people join.
- Which countries can join first? Suggested: South Africa only.
- Is Beta free? Suggested: yes.
- Which business owns the store accounts?

Next: [how Beta is tested](beta-testing.md).
