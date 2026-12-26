---
title: Stage 3 · What Beta is
summary: The app goes on Google Play and Apple's TestFlight so anyone can start using it.
status: draft
share: true
updated: 2026-12-25
---

# Stage 3 · Beta

**Will farmers find it, start on their own and come back?** Beta puts StockMan in the stores as a test version that anyone can join.

**Decided by Gerrit on 22 December 2026.** Beta is where the app goes on the Play Store and the App Store for people to start using it. The activities below are agreed too. On 23 December he placed the first farm and the other testers before it, in the [field MVP](../2-field-mvp/mvp-to-stores.md). **Proposed.** Everything else on this page.

## Who it is for

Any commercial beef farmer who wants to try it, on Android or iPhone. They know it is a test version.

## How it opens

| Phone | How people get it |
| --- | --- |
| Android | An open test. People find it on Google Play and join. |
| iPhone | Install Apple's TestFlight app, then open our public link. |

**Apple does not allow a beta on the App Store itself.** The App Store listing comes with [production](../4-production/production.md). See [the store rules](../../../research/store-readiness.md#public-beta-rules).

## What it should do

Everything the [field MVP](../2-field-mvp/field-mvp.md) does. The other testers have already tried starting alone, access and leaving. Strangers will now put real records in, so all of these must work before it opens.

1. **Start without a founder.** A farm can install the app, sign up, set up its account and prepare its first list.
2. **Repeat easily.** A second session on another day needs no new explanation.
3. **Keep records safe.** Unsent work and history survive an update, a lost phone and a restore from backup.
4. **Control access.** A farm can recover its account, assign a manager and remove a worker. Another farm sees nothing.
5. **Keep owners apart.** A manager can give each cattle owner a report of only their own animals.
6. **Let people leave.** A farm can export its records and ask for its account to be deleted.
7. **Offer help.** Clear errors and a support route that does not need a founder standing there.

## Profiles for farmer, foreman and worker

**Moved into [Ignus's version](../2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january) by Gerrit on 24 December 2026.** Who may do what is in [how two phones share one farm](../../../architecture/sharing.md#profiles). For the Beta they are made ready for farms with staff, with what the test weeks showed.

His starting point:

- **Farmer and foreman have the same permissions.** Permissions stay loose for now.
- **A worker can start sessions and work with the cattle.**
- **The main difference is what each one sees.** Each profile gets its own views and pages.

**Still to design:** the pages for each profile, and what a worker can't do.

## Photos that do the typing

**Gerrit's direction of 25 December 2026.** One general place to take photos. The app works out what the photo is, reads it, stores it in the right place and offers the right next step. AI does this in the background and is not a marketing point, because farmers may not trust it with their information. A chat helper in the same place, and a photo with a short report straight to a vet, are for [later](../../product-experience.md#nice-to-haves).

**Suggested, not decided:**

- Start it in Beta, with the medicine label, then a written page about cattle that are already in the herd.
- The farmer checks a draft before anything is saved. Typing always works.
- The app says plainly, before the first photo, which outside service reads it.
- It names no disease and no treatment.
- A [trial with invented photos](../../../research/photo-help.md#try-it-before-building) decides whether it is built at all.

The reasons, costs and rules are in the [research](../../../research/photo-help.md). The [plan for the photo helper](photo-helper.md) says what the farmer sees. He picked how a photo is checked, the name Show StockMan, a place at the top and a camera on the full screen. How the AI does its work, in which [stages and with which backend](photo-backend.md), is a proposal. He decided that the AI only proposes and the farmer saves. None of this approves building.

## Activities

**Agreed by Gerrit on 22 December 2026**, from the [activity list](https://github.com/GerritSt/StockMan/blob/development/docs/research/livestock-activities.md). This sets the scope and does not approve building.

- **From the field MVP:** all its activities.
- **No new job.** On 23 December 2026 Gerrit moved deaths, sales, deworming, dipping and counting to the field MVP. They must still pass [their checks](beta-testing.md#checks) on the Beta build before it opens.
- **Sales:** the page only knows about treatments recorded in StockMan, so it must never call an animal safe to slaughter.

## What it leaves out

The App Store listing, charging without a separate decision, new modules, forecasts and equipment. See the [later list](../../product-experience.md#nice-to-haves).

## Before it starts

1. The field MVP is accepted, including the other testers.
2. The problems found there are repaired and tested on a new build.
3. The [checks before opening](beta-testing.md#checks) pass, including deaths and sales.
4. The full [store checklist](beta-testing.md#store-checklist) is complete, and a bad update can be undone.
5. Someone is named to answer farmers, with hours they can keep.
6. Gerrit approves the exact build for each store.

## Done when

New farms sign up, finish a session and come back for a second one without private help. Their records reconcile and no critical failure is unresolved. Set the number of farms and the period before Beta opens.

## To decide

- May a farm rely on Beta, or must it keep its own register beside it? Suggested: keep the register, and say so when people join.
- Which countries can join first? Suggested: South Africa only.
- Is Beta free? Suggested: yes.

Next: [how Beta is tested](beta-testing.md).
