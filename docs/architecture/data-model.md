---
title: Database architecture
summary: How permissions, animal history, job totals and forecasts fit together, with the legacy schema audit.
status: draft
share: false
updated: 2026-12-20
---

# Database architecture

## What the client expects

These names come from [models](../../stockman/lib/src/models) and [providers](../../stockman/lib/src/providers). They do not establish which constraints or access policies are deployed.

| Relation | Observed behaviour | Decision or risk |
| --- | --- | --- |
| farmers, farms, camps | Auth user ID identifies a farmer. Farms use farmer_id and camps use farm_id. | Separate membership from ownership if several people work together. |
| cattle | ID, tag string, colour, sex, breed mix, dates, status, farm_id, camp_id and optional [group_name](../../stockman/lib/src/models/cattle_profile.dart). Creation adds location separately. | Keep leading zeros. Confirm tag reuse, transfers and uniqueness scope with farmers. Preserve history on moves. |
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
  ANIMAL ||--o{ PLACEMENT : occupies
  CAMP ||--o{ PLACEMENT : locates
  FARM ||--o{ FIELD_SESSION : hosts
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
| placements, movements | Animal, source, destination, effective interval, actor, revision | One open placement per active animal. Use half-open intervals. No overlapping stays. Each camp belongs to the stated farm. |
| field_sessions, activity_templates, activity_template_versions | Session, farm, business, template, revision, field schema | [Draft activity design](activities.md). Group jobs within one farm. Retain published revisions for old sessions. |
| jobs, roster_items | Job ID, session, order, template revision, setup snapshot, type, farm, start, cutoff, state, list mode, target count, list source and time, animal, skip reason | A confirmed list freezes unique same-farm IDs, even if empty. Count mode requires a nonnegative integer target. Open mode has neither. Only list mode permits roster rows. Validate the selected mode and membership atomically at start. Never reconstruct the list from current placement. |
| observations | Event ID, animal, placement, optional job, actor, effective and receipt times, source, type, supersedes, reason | Preserve the farm at occurrence. Validate the placement and job scope at the effective time. One accepted successor per revision. Keep the original. |
| weights | Event ID, integer grams, original unit and raw reading reference | One positive weight per weighing event. No uniqueness on animal, date or value. |
| command_receipts | Actor, command ID, canonical payload digest, outcome, event ID, revision, receipt time | Unique business and command ID. Authorise before returning a previous result. |
| files, equipment_readings | Private object key, upload state, linked event, device ID, source reading ID | Check scope on file access. Deduplicate by stable device and source ID when available. Ambiguous matches wait for a person. |

**Later extensions.** Store treatment details in typed rows linked to observations. Keep recorded schedules separate from completed work. Link pregnancy checks, calving outcomes and zero or more calves to the dam. If the [camp move example](mvp-review.md#a-camp-move-before-weighing) requires overlapping groups, consider dated group memberships within the permitted scope. Keep physical placement separate. Model purchases, births, sales and deaths as effective-dated lifecycle events. A sale closes a placement. No automatic disclosure of business history to a buyer.

### Write contract

1. The phone supplies an event ID, a command ID, versioned content, scope and effective time. Derive the actor from the authenticated session. Validate active membership, capability and original placement on the server. Treat source device time as evidence, never as proof of authority.
2. Within a transaction reserve the unique command key. Concurrent identical submissions must wait for the first outcome. Compare canonical payloads including unit, actor and scope. Return the original receipt on an exact repeat. Different content under the same key produces a conflict. Do not overwrite the original.
3. Write the observation and typed detail, affected current state and successful receipt atomically. Ensure the event type and required child row agree. A failed transaction leaves no partial weight. Track uploads independently after their parent is acknowledged.
4. A correction references the prior event and its expected revision, preserves the old value, records a reason and produces a new receipt. A second correction based on the same obsolete revision goes to review. A void is a reasoned change and drops the event from effective totals. The audit view still includes it.
5. A move locks the current placement, checks the expected revision and validates both ends. Close the old interval and open the new one together. If another operator moved the animal first, show both destinations. Never resolve a move just by the latest device clock. If a late offline weight predates the move, validate the historic placement plus current permission or hold for review.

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
- Start with indexes on user and active membership, membership and farm, active tag by farm and kind, animal and effective time, job and animal, and pending receipt lookup. Enforce placement and tag interval exclusions in the database. Inspect plans with realistic farm sizes before introducing partitions, rollups or a warehouse.
- Keep business data separate from the collaboration hub. Rehearse revocation, account switching, concurrent transfers, cross-farm tag reuse, two same-value observations, replay, correction and restore on synthetic fixtures. The [existing tests](sync.md) prove only a subset.

### Which owner's report includes a weighing?

Use the [mixed-herd example](mvp-review.md#one-camp-two-owners). Within the authorised business and farm, resolve ownership at the original observation time. A later change of owner or a correction to the recorded weight must not reassign that measurement. Use the report date for stock on hand. Flag gaps for review instead of guessing. Resolve ambiguous date-only changes before releasing owner reports.

A staff change updates membership or grants. A camp move updates placement. A sale within the same register closes one ownership period and opens the next in one transaction. A handover between independent businesses needs a separate transfer agreement and scoped data copy. A manager's access alone must not permit reassignment of cattle ownership.

### Decisions that change the schema

Use the [four-animal example](mvp-review.md) to decide session ownership, movement history and correction rights. A phone's local sequence can order results within one journal only. Keep event time, correction time and server receipt separate across devices.

Confirm the tag reuse and RFID uniqueness scope, whether an animal can be temporarily unplaced, the right to correct, what transfers with a sale, the definition of a session roster and which weighing is representative. Approve the application flow and these rules before drafting migration SQL.

## Read-only audit before migration

Start with the [transition checklist](transition.md) and [metadata query](../../tools/inspect-legacy.sql). The [SQL exercise](../../design-lab/postgres/model.sql) is a proposal for comparison and has no integration with the current backend.

1. Identify the development project and obtain a schema-only export privately. Review functions for embedded settings before versioning anything. Exclude rows, owners, credentials and storage objects.
2. Compare tables, keys, foreign keys, indexes, row-level policies, triggers, grants, bucket rules and realtime publications to the client calls. Record drift and missing constraints.
3. Rebuild a disposable database from reviewed SQL. Seed two synthetic farms with the same tag, an owner, a restricted member and an unrelated user. Verify allowed operations and cross-farm denial for tables and files.
4. Test revoked access and unauthenticated reads. Document recovery and rollback before proposing a change. Never apply the baseline to the live project as a setup step.
