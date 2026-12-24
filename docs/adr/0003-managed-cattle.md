# 0003 - Support people managing cattle for others

**Product scope accepted by Gerrit on 19 December 2026.** The implementation options below are proposals.

## Context and decision

StockMan must work for an owner-operator, an appointed farm manager and an operation keeping cattle for another owner. Keep the [farming business account](0002-business-account.md). Distinguish the business responsible for the register, the owner of each animal, the person doing the work and the place where the animal is kept.

A change of manager must preserve the register and authorship. A move between camps need not change cattle ownership. Recording someone as an animal's owner grants no automatic access to a farm.

## Evidence and options

The [current herd repository](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) reads farms through a user ID. The [local history](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/animal_history.dart) groups one user's results by farm and animal. Neither establishes who owns the cattle. One account per cattle owner would split a mixed herd into separate jobs. Treating the account holder as the owner of every animal would misstate stock totals.

## Proposed first release

Default new cattle to the operating business in a self-owned herd. When adding cattle for someone else, select an owner once for the batch. Keep the owner as a person or business record without requiring a login. A manager signs in with their own account and receives explicit farm permissions. Keep capture equally short for both types of herd.

The extra ownership history makes past reports reproducible. It also requires rules for corrections, incomplete imports and handovers. Review the [mixed-herd example](../architecture/mvp-review.md#one-camp-two-owners), [permissions](../architecture/access.md) and [data model](../architecture/data-model.md) before implementation. Direct owner access, joint ownership, pricing and transfers between independent business accounts remain open.
