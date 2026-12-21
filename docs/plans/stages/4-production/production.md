---
title: Stage 4 · What production is
summary: A new customer can start, finish and get help through a supported public release.
status: draft
share: true
updated: 2026-12-22
---

# Stage 4 · Production

**Can a new customer start, finish and get help through the public product?** Production is the first version anyone can install and rely on.

**Agreed.** Production follows Beta and needs Gerrit's separate approval for the exact build and platform. Recording deaths and sales belongs in this stage, decided on 22 December 2026. **Proposed.** Everything else on this page.

## Who it is for

A commercial beef farmer who has never spoken to the founders. This includes [managers who keep cattle for other owners](../../../adr/0003-managed-cattle.md).

## What it should do

Everything Beta does, and the following.

1. **Protect the register.** A new farm can sign up, recover access, assign a manager, remove a worker and restore a backup.
2. **Run without a founder.** Setup, permissions, errors, export and deletion requests are clear to someone new.
3. **Be supported.** A named person owns support, and a bad update can be rolled back.

[Product experience](../../product-experience.md#production--a-product-farmers-can-rely-on) holds the full requirements and the current gaps.

## Activities

- **Proposed now:** the activities proven in Beta.
- **Decided by Gerrit on 22 December 2026:** record a death, and sell an animal, including sending it to slaughter. Animals that have left drop off the list, so a session shows fewer cattle as missing when they are not. This sets the scope and does not approve building.
- **Others:** none chosen yet. Add one here when Gerrit assigns it to this stage.
- **After the first public release, same decision:** births, purchases and moves. Until then new calves and moves still come from the spreadsheet.
- **Already agreed for the product:** [group movements](../../../adr/0004-group-movements.md) follow with moves. [Family trees](../../../adr/0005-cattle-parentage.md) have no decided stage. The proposal is that they need not delay the launch.

## What it leaves out of the first release

Births, purchases and moves come after launch. Wider livestock modules, forecasting and connections to scales or readers stay on the [later list](../../product-experience.md#nice-to-haves).

## Before it starts

1. Beta is accepted.
2. The [store checklist](production-testing.md#store-checklist) is complete for the chosen platform.
3. The support owner is named. An update, a recovery and a rollback have been rehearsed.
4. Billing is settled before anyone is charged.
5. Gerrit approves the exact build and platform.

## Done when

A new farm can install, set up access, complete the session, export its records and reach support without private help from the founders. Review the first failures and support requests before letting more farms in.

## To decide

- Android first, or both stores together?
- Which business publishes the app and owns the store accounts?
- What does it cost, and what happens to a farm's records when it stops paying?

Next: [how production is tested](production-testing.md).
