# 0002 · The farming business holds the account

**Accepted by Gerrit · 17 December 2026**

## Context

One owner can manage several farms. People doing the work can change, work on just one farm or have different responsibilities. Linking the herd permanently to the first person who registered makes handover difficult.

## Decision

The StockMan account represents the farming business. Each farm belongs to one business. People sign in individually and receive access to specific farms through their membership. A sole farmer with one farm uses the same structure. The business is the natural boundary for a future subscription.

## Consequences

- Replacing a farm operator must preserve the herd and the identity of past recorders.
- Never infer organisation-wide access from knowing a business ID or having access to one farm.
- A device must separate work by user, business and farm. Select an animal by stable identity within that scope.
- The existing farmer-to-farm link is legacy input. It cannot determine which farms should share a business or who may administer it.

## Alternatives and limits

A personal account couples data ownership to a login. One account per farm fragments a multi-farm operation. Both would make handovers and shared access harder. This record settles ownership only. Role names, billing rules, cross-farm movement, expiry of offline access and implementation choices remain proposals.
