# 0004 - Move cattle between groups and groups between camps

**Product direction agreed by Gerrit on 20 December 2026.** On 23 December 2026 he confirmed that groups are usually numbered from 1 to 6 and that the whole group moves between camps, as Ignus had asked. The farmer can change a group's name. An animal kept apart gets a group of its own. The constraints and storage design below are proposed.

## Decision

Cattle belong to groups. The farmer can move individual animals between groups and place or move a whole group between camps on the same farm. A group has its own identity and stays together when it moves. A confirmed job list records which animals were expected for a particular task.

## Why

The [current profile](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models/cattle_profile.dart) stores a camp and an optional group name. A label alone gives the farmer no reliable way to move a group as a unit. Separately maintaining each animal's camp would introduce a second location that can disagree with the group's camp.

## Proposed first rules

Give each active animal one current group and each group one current camp. Several groups can share a camp. If three calves stay behind, transfer those three to a group in the original camp before moving the rest. To move just one animal, choose a destination group. A group can contain a single animal.

Keep dated membership and camp histories. Resolve the animal's camp at the time of a weighing through both histories. Preserve ownership, family links and confirmed job lists through either action. See the [worked move](../architecture/mvp-review.md#a-camp-move-before-weighing) and [data model](../architecture/data-model.md#group-and-camp-history). Temporary exceptions and transfers between farms remain open.
