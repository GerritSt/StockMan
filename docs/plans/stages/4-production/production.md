---
title: Stage 4 · What production is
summary: The finished version on both stores, which farmers can rely on and pay for.
status: draft
share: true
updated: 2026-12-22
---

# Stage 4 · Production

**Can a farm rely on StockMan as its register?** People already use the app in Beta. Production is the finished version, listed on the App Store and Google Play without a test label.

**Agreed.** Production follows Beta and needs Gerrit's separate approval for the exact build and platform. Recording deaths and sales belongs in this stage, decided on 22 December 2026. **Proposed.** Everything else on this page.

## Who it is for

A commercial beef farmer who has never spoken to the founders. This includes [managers who keep cattle for other owners](../../../adr/0003-managed-cattle.md).

## What it should do

Everything Beta does. Sign-up, backup, access, deletion and support moved to Beta, because strangers arrive there. Production adds the following.

1. **Be the farm's register.** A farm can stop keeping its own list beside StockMan.
2. **Be a normal store app.** iPhone users install from the App Store, without TestFlight or a build that expires.
3. **Be paid for,** if Gerrit decides to charge, with clear terms for a farm that stops paying.
4. **Keep its promises.** Support hours, updates and recovery have held up through Beta.

[Product experience](../../product-experience.md#production--a-product-farmers-can-rely-on) holds the full requirements and the current gaps.

## Activities

- **Proposed now:** the activities proven in Beta.
- **Decided by Gerrit on 22 December 2026, stage to confirm:** record a death, and sell an animal, including sending it to slaughter. Animals that have left drop off the list, so a session shows fewer cattle as missing when they are not. He chose this before launch, and then moved public access to Beta. He still has to say if these move with it. This sets the scope and does not approve building.
- **Others:** none chosen yet. Add one here when Gerrit assigns it to this stage.
- **After the first public release, same decision:** births, purchases and moves. Until then new calves and moves still come from the spreadsheet.
- **Already agreed for the product:** [group movements](../../../adr/0004-group-movements.md) follow with moves. [Family trees](../../../adr/0005-cattle-parentage.md) have no decided stage. The proposal is that they need not delay the launch.

## What it leaves out of the first release

Births, purchases and moves come after launch. Wider livestock modules, forecasting and connections to scales or readers stay on the [later list](../../product-experience.md#nice-to-haves).

## Before it starts

1. Beta is accepted.
2. The problems found in Beta are repaired, and an update, a recovery and a rollback have worked on the new build.
3. The [store checklist](production-testing.md#store-checklist) is repeated for both stores.
4. Billing is settled before anyone is charged.
5. A Beta farm can move to production and keep all its records.
6. Gerrit approves the exact build and platform.

## Done when

New farms install from both stores and rely on StockMan without private help from the founders. Beta farms have moved over with their records intact. Review the first failures and support requests before letting more farms in.

## To decide

- What must Beta show before StockMan may replace a farm's own register?
- What does it cost, and what happens to a farm's records when it stops paying?

Next: [how production is tested](production-testing.md).
