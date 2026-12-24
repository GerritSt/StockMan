---
title: Database architecture
summary: How permissions, animal history, job totals and forecasts fit together, with the legacy schema audit.
status: draft
share: false
updated: 2026-12-23
---

# Database architecture

**Since 24 December 2026,** [the farm record](farm-record.md) is the proposed model on the phone and the source this database is filled from. The tables below guide reports, owners and access on the online side.

## What the client expects

These names come from [models](https://github.com/GerritSt/StockMan/tree/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models) and [providers](https://github.com/GerritSt/StockMan/tree/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/providers). They do not establish which constraints or access policies are deployed.

| Relation | Observed behaviour | Decision or risk |
| --- | --- | --- |
| farmers, farms, camps | Auth user ID identifies a farmer. Farms use farmer_id and camps use farm_id. | Separate membership from ownership if several people work together. |
| cattle | ID, tag string, colour, sex, breed mix, dates, status, farm_id, camp_id and optional [group_name](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models/cattle_profile.dart). Creation adds location separately. | Keep leading zeros. Confirm tag reuse, transfers and uniqueness scope with farmers. Preserve history on moves. |
| weight_logs, treatment_logs | cattle_id and calendar date, plus kg or treatment and dosage | Date and value are insufficient for deduplication. Preserve separate observations. |
| pregnancies, calvings | Status on the animal, pregnancy records, cow_id and optional calf_id | Reconcile status names and distinguish a calving outcome from a live calf. |
| cattle_documents | Metadata and paths into cattle-documents. Profile photos use profile-images. | Check scoped reads, upload failures, orphan cleanup and signed link expiry. |

## Proposed database architecture

**Review in this order.** Start with the [farmer's job](../product/field-decisions.md), follow the [application commands](overview.md#from-commands-to-views), then challenge the relationships below. This is a logical PostgreSQL design for Supabase. The physical schema, current policies and migration remain unapproved. Keep the legacy relations intact until the [inventory and transition checks](transition.md) pass.

### Why store both current state and history?

A person scanning 0017 needs the current camp in one fast lookup. A person comparing two camps last month needs the camp at the time of weighing. Use normal relational tables for current state, append-only records for observations and changes, and rebuildable views for reports. Do not derive an old observation's farm by joining to the animal's current farm.

```mermaid
erDiagram
  BUSINESS ||--o{ MEMBERSHIP : includes
  BUSINESS ||--o{ FARM : contains
  MEMBERSHIP ||--o{ GRANT_SCOPE : receives
  FARM ||--o{ GRANT_SCOPE : limits
  FARM ||--o{ CAMP : contains
  BUSINESS ||--o{ ANIMAL : manages
  BUSINESS ||--o{ CATTLE_OWNER : records
  CATTLE_OWNER ||--o{ OWNERSHIP_PERIOD : holds
  ANIMAL ||--o{ OWNERSHIP_PERIOD : has
  ANIMAL ||--o{ IDENTIFIER : wears
  FARM ||--o{ CATTLE_GROUP : manages
  ANIMAL ||--o{ GROUP_MEMBERSHIP : joins
  CATTLE_GROUP ||--o{ GROUP_MEMBERSHIP : includes
  CATTLE_GROUP ||--o{ GROUP_PLACEMENT : occupies
  CAMP ||--o{ GROUP_PLACEMENT : hosts
  ANIMAL ||--o{ PARENT_LINK : offspring
  ANIMAL ||--o{ PARENT_LINK : parent
  FARM ||--o{ FIELD_SESSION : hosts
  MEMBERSHIP ||--o{ FIELD_SESSION : records
  FIELD_SESSION ||--|| SESSION_DEVICE : uses
  SESSION_DEVICE o|--o{ OBSERVATION : submits
  FIELD_SESSION ||--|{ JOB : includes
  TEMPLATE_REVISION ||--o{ JOB : configures
  JOB ||--o{ ROSTER_ITEM : expects
  ANIMAL ||--o{ ROSTER_ITEM : appears
  ANIMAL ||--o{ OBSERVATION : has
  JOB o|--o{ OBSERVATION : groups
  OBSERVATION ||--o| WEIGHT : measures
```

### Logical tables and invariants

Use UUIDs for stable IDs, including IDs created offline. Every tenant-owned row carries a business ID. Carry farm ID on scoped records. Use composite unique keys and foreign keys including those scopes to prevent accidental cross-business joins. Store instants as UTC timestamps with time zone, the effective local date and farm time zone used to assign it. Preserve the original precision for date-only imports.

| Relation | Essential fields beyond scope | Integrity rule |
| --- | --- | --- |
| businesses, memberships | Name, user ID, role, active interval | One active membership per business and user. The last active account administrator cannot be removed. |
| farms, farm_grants, camps | Farm time zone, membership, allowed capabilities, camp name | Grant references membership and farm in the same business. Camp references its farm. |
| animals | Animal ID, sex, birth date and precision, breed, lifecycle status, revision | Stable identity through retagging and moves. Exit by dated event, retain prior records. |
| cattle_owners | Business, owner ID, person or organisation, display name, optional reference to the operating business | Owner records are scoped to the register. No sign-in or permission follows from this link. |
| ownership_periods | Business, animal, owner, effective start and optional end, recorder, recorded time | Proposed single owner at a time. Enforce non-overlapping half-open intervals per animal and same-business references. Keep unresolved imports visibly unassigned. |
| identifiers | Animal ID, kind, display value, normalised lookup value, valid interval | Store tags as text. Confirm whether different owners use the same tag on one farm. Until the scope is agreed, preserve leading zeros, show all matches and require explicit animal selection. Enforce non-overlapping assignments within the agreed scope. |
| cattle_groups | Group ID, farm, number, optional name, status, revision | Propose a positive number unique among active groups on the farm. Display Group 1, Group 2 and so on, or the farmer's own name. Keep a stable ID and snapshot the number on rosters. Retire only after moving all members. |
| group_memberships | Animal, group, valid from and until, actor, change ID | One active group per active animal. No overlapping memberships for the same animal. |
| group_placements | Group, camp, valid from and until, actor, change ID | One camp per active group. Many groups can occupy the same camp. No overlapping placements for a group. |
| parent_links | Child ID, parent ID, role, source, recorder, recorded time, superseded link | One current known parent per child and role. Validate both ends and ancestry. Keep previous versions. |
| field_sessions | Session ID, farm, recorder membership, effective date, state, revision | [One active recorder](../adr/0008-single-recorder.md) across all jobs. Verify farm access and retain each observation's author. |
| session_devices | Session, device, snapshot revision, last receipt, final sequence, state | One recording phone per session in this proposal. Resume from the prepared copy. Check all sequences through finish before server closure. |
| activity_templates, activity_template_versions | Template, revision, type, field schema | Retain the published revision for each job. Distinguish [input formats and activity rules](activities.md#input-formats-and-activity-rules). |
| jobs, roster_items | Job ID, session, order, template revision, setup snapshot, type, farm, start, cutoff, state, list mode, target count, list source and time, animal, original tag, group and camp snapshot, skip reason | A confirmed list freezes unique same-farm IDs, even if empty. Count mode requires a nonnegative integer target. Open mode has neither. Only list mode permits roster rows. Validate the selected mode and membership atomically at start. Never reconstruct the list from current placement. |
| observations | Event ID, animal, membership and group placement at observation, optional job, actor, effective and receipt times, source, type, supersedes, reason | Preserve the farm at occurrence. Validate the placement and job scope at the effective time. One accepted successor per revision. Keep the original. |
| weights | Event ID, integer grams, original unit and raw reading reference | One positive weight per weighing event. No uniqueness on animal, date or value. |
| command_receipts | Actor, session device and local sequence when applicable, command ID, canonical payload digest, outcome, event ID, revision, receipt time | Unique business and command ID. Authorise before returning a previous result. |
| files, equipment_readings | Private object key, upload state, linked event, device ID, source reading ID | Check scope on file access. Deduplicate by stable device and source ID when available. Ambiguous matches wait for a person. |

### Group and camp history

[Decision 0004](../adr/0004-group-movements.md) makes the group the unit of camp placement. For an animal at time T, find the membership covering T, then the placement of that group covering T. Both intervals include their start and exclude their end. At exactly 09:00 the [example group](mvp-review.md#a-camp-move-before-weighing) is in River. A late upload for yesterday still resolves to Ridge. Preserve the recorded IDs and display values for past reports. Flag conflicting or missing history for review.

A whole-group move closes the group's previous stay and opens its new one. A transfer changes membership for the selected animals only. Derive the current camp from those records. Never maintain a separately editable camp on the animal. Filter by business and farm at both steps. A confirmed job freezes animal IDs independently of subsequent movements. Count each animal once at the chosen time and check for missing assignments before reporting totals.

Keep ownership independent. A change of owner within the same register can leave group and camp intact. On exit close the departing animal's membership, leaving the group's placement intact. External handovers need their own access review.

### Family links

[Decision 0005](../adr/0005-cattle-parentage.md) requires family trees. The proposed model stores one link from child to parent for each known role (`dam` or `sire`). Omit an unknown link. Index both child and parent so the same record answers ancestry and offspring queries. Link by permanent animal ID within the same business. Membership, location and tag changes never rewrite a link.

Validate permission to link both animals. Reject self-links, the same parent in both roles and any path from the proposed parent back to the child through current parent links. Serialize edits to a business's pedigree during this check so concurrent edits cannot create a cycle. Check known dates for impossible chronology. An authorised correction supersedes the previous link with a reason and rechecks the whole path. Apply read permissions at every step, including reverse lookups and counts. An inaccessible relative must reveal no identity or further relationships.

The cow in a [calving](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models/calving.dart) records who gave birth. Keep the outcome even without a registered calf. A confirmed link can cite the calving as evidence. Never automatically turn a pregnancy, a shared camp or a birth record into genetic parentage. See the [family walkthrough](mvp-review.md#follow-a-family).

**Later extensions.** Store treatment details in typed rows linked to observations. Keep recorded schedules separate from completed work. Link pregnancy checks, calving outcomes and zero or more registered calves. Model purchases, births, sales and deaths as effective-dated lifecycle events.

### Write contract

1. The phone supplies an event ID, a command ID, versioned content, scope and effective time. Derive the actor from the authenticated session. Validate business membership, capability and the records affected by the command on the server. For field observations check the original placement. Treat source device time as evidence, never as proof of authority.
2. Within a transaction reserve the unique command key. Concurrent identical submissions must wait for the first outcome. Compare canonical payloads including unit, actor and scope. Return the original receipt on an exact repeat. Different content under the same key produces a conflict. Do not overwrite the original.
3. Write the command's changes and successful receipt atomically. For an observation, include its typed detail and affected current state. Ensure the event type and required child row agree. A failed transaction leaves no partial weight. Track uploads independently after their parent is acknowledged.
4. A correction references the prior event and its expected revision, preserves the old value, records a reason and produces a new receipt. A second correction based on the same obsolete revision goes to review. A void is a reasoned change and drops the event from effective totals. The audit view still includes it.
5. For a group move, lock the group and validate its farm, destination, current placement and expected revision. Close the old placement and open the new one at the same instant. For a transfer, lock both groups in stable ID order and verify the selected memberships and both camps. Close and open the selected memberships together. Bump the affected group revisions on changes to either placement or membership. Commit the changes and receipt atomically. A retry uses the original command ID.
6. On a stale revision, show the revised counts and locations before reconfirmation. Hold backdated changes that conflict with later history for review. Validate a late offline weight against historical membership and placement plus current permission. Never resolve competing moves by the latest phone clock.

### Session results and totals

Use the [session workflow](activities.md#one-active-recorder). Verify that the authenticated member is the active recorder and the device belongs to this session. Validate business, farm, job and frozen list where applicable. A device sequence is unique within a session. A high sequence alone cannot prove that earlier entries arrived.

For a list job, derive a single effective status per job and animal from immutable attempts and their resolution history. Serialize updates to that pair. Keep distinct commands for competing answers, including an explicit conflict record when they cannot both stand. An authorised resolution references the competing IDs and reason. Replays do not create new attempts. Keep deliberate repeat observations outside the uniqueness rule for status.

With complete job lists, the session's remaining animals are the union of outstanding and conflicting IDs across jobs. Apply access and owner filters before aggregating. Display skips separately. For count or open jobs, show partial progress without claiming a complete missing list. A pending phone keeps results provisional even when the received list looks complete. Review [restart and replay](mvp-review.md#one-recorder-two-jobs).

### Queries a farmer can check

| Question | Derivation | What must be visible |
| --- | --- | --- |
| Who is missing? | Return unknown for count or open jobs. For a confirmed list, start with the frozen IDs. Subtract the union of distinct covered IDs and authorised skips. Flag a skip with a later valid observation for reconciliation and count the animal once. | Partition expected animals into weighed, skipped, conflicting and missing. Report visitors separately. Pending and rejected event counts are separate from animal counts. |
| How many cattle are here? | Opening head count + arrivals + births + purchases − departures − deaths − sales. Count a movement once per side, avoiding double classification of purchases and sales. | Date, scope, excluded exceptions and reconciliation to current placements. Within a business an internal transfer nets to zero. |
| Which animals gained slowly? | Latest two eligible distinct weighing days. Use the agreed representative reading for each day. Divide the change in kilograms by elapsed local days. | Both dates, weights, interval, threshold and eligible count. Retain all original readings. |
| When might they reach target? | For a positive rate below target, add the ceiling of remaining kilograms divided by daily gain to the latest measurement date. | Target, input dates and values, rate, model version, calculation cutoff, confidence limitations and excluded animals. |

**Starter forecast for review.** Use the latest accepted, unvoided reading per local day, with a stable ID tie-breaker. Withhold the estimate if same-time readings disagree. Proposed trial settings are 14–90 days between observations and a latest weight no older than 30 days at the report cutoff. Validate these settings with the farm. Show missing, stale, disputed, reached and non-positive gain as explicit states. Do not extrapolate an overdue date as current. Ask for a fresh weighing. Display an estimate only for eligible records and keep unconfirmed local alternatives separate.

For the [worked example](../product/field-decisions.md), 320,500 g to 348,500 g in 28 days implies 1,000 g/day. From 29 August, 31,500 g remaining takes 32 whole days. Correcting the second weight to 345,700 g changes the rate to 900 g/day and the remaining time to 39 days, or 7 October. Both readings remain auditable. The replacement alone contributes to the current estimate.

Compute on demand first. If storing a forecast later, keep animal, target, input event IDs, version, cutoff, output and reason for withholding. Invalidate dependent results on corrections, late events, target or access changes. Compare saved projections with later actual weights using only information known at each prediction date. Track eligible share, absolute error and systematic over- or underestimation by camp and season. Do not describe a slope as a calibrated probability.

### Access and physical design

- Deny access by default. Use a current membership plus the [capability matrix](access.md) on all table, function, report and storage paths. A scoped reader cannot mutate via a function. An account administrator sees only their business. Derive report rows under the caller's authority before aggregation.
- Scope PowerSync independently to the authenticated user's authorised farms and required columns. Keep a narrow publication. Do not synchronise raw grants, administrative data or every original file to a phone. A user at the destination farm does not acquire unrestricted access to the source farm's history.
- Start with indexes on user and active membership, membership and farm, active tag by farm and kind, animal and effective time, job and animal, and pending receipt lookup. Enforce membership, group placement and tag interval exclusions in the database. Inspect plans with realistic farm sizes before introducing partitions, rollups or a warehouse.
- Keep business data separate from the collaboration hub. Rehearse revocation, account switching, concurrent transfers, cross-farm tag reuse, two same-value observations, replay, correction and restore on synthetic fixtures. The [existing tests](sync.md) prove only a subset.

### Which owner's report includes a weighing?

Use the [mixed-herd example](mvp-review.md#one-camp-two-owners). Within the authorised business and farm, resolve ownership at the original observation time. A later change of owner or a correction to the recorded weight must not reassign that measurement. Use the report date for stock on hand. Flag gaps for review instead of guessing. Resolve ambiguous date-only changes before releasing owner reports.

A staff change updates membership or grants. A group move updates its camp placement. A sale within the same register closes one ownership period and opens the next in one transaction. A handover between independent businesses needs a separate transfer agreement and scoped data copy. A manager's access alone must not permit reassignment of cattle ownership.

### Decisions that change the schema

Use the [four-animal example](mvp-review.md) to decide correction rights and offline recovery for an interrupted session. A phone's local sequence can order results within one journal only. Keep event time, correction time and server receipt separate across devices.

Confirm the tag reuse and RFID uniqueness scope, how to handle temporary separation from a group, the right to correct, what transfers with a sale, the definition of a session roster and which weighing is representative. Approve the application flow and these rules before drafting migration SQL.

## Read-only audit before migration

Start with the [transition checklist](transition.md) and [metadata query](../../tools/inspect-legacy.sql). The [SQL exercise](../../design-lab/postgres/model.sql) is a proposal for comparison and has no integration with the current backend.

1. Identify the development project and obtain a schema-only export privately. Review functions for embedded settings before versioning anything. Exclude rows, owners, credentials and storage objects.
2. Compare tables, keys, foreign keys, indexes, row-level policies, triggers, grants, bucket rules and realtime publications to the client calls. Record drift and missing constraints.
3. Rebuild a disposable database from reviewed SQL. Seed two synthetic farms with the same tag, an owner, a restricted member and an unrelated user. Verify allowed operations and cross-farm denial for tables and files.
4. Test revoked access and unauthenticated reads. Document recovery and rollback before proposing a change. Never apply the baseline to the live project as a setup step.
