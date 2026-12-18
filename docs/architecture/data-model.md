---
title: Herd data and access
summary: Observed database calls, proposed ownership rules and a schema audit.
status: draft
share: false
updated: 2026-12-17
---

# Herd data and access

## What the client expects

These names come from [models](../../stockman/lib/src/models) and [providers](../../stockman/lib/src/providers). They do not establish which constraints or access policies are deployed.

| Relation | Observed behaviour | Decision or risk |
| --- | --- | --- |
| farmers, farms, camps | Auth user ID identifies a farmer. Farms use farmer_id and camps use farm_id. | Separate membership from ownership if several people work together. |
| cattle | ID, tag string, colour, sex, breed mix, dates, status, farm_id and camp_id. Creation adds location separately. | Keep leading zeros. Confirm tag reuse, transfers and uniqueness scope with farmers. Preserve history on moves. |
| weight_logs, treatment_logs | cattle_id and calendar date, plus kg or treatment and dosage | Date and value are insufficient for deduplication. Preserve separate observations. |
| pregnancies, calvings | Status on the animal, pregnancy records, cow_id and optional calf_id | Reconcile status names and distinguish a calving outcome from a live calf. |
| cattle_documents | Metadata and paths into cattle-documents. Profile photos use profile-images. | Check scoped reads, upload failures, orphan cleanup and signed link expiry. |

## Agreed ownership and proposed keys

[Decision 0002](../adr/0002-business-account.md) puts the business above farms. The current client still reads farms by farmer ID. Use the [access scenarios](access.md) to review the proposed replacement before changing any queries.

| Object | Candidate identity | Protect this relationship |
| --- | --- | --- |
| Business | business ID | Stable when people leave or ownership changes |
| Membership | business + user | Individual identity, active status and business role |
| Farm | business + farm | A farm belongs to exactly one business |
| Farm access | business + user + farm | Both membership and farm must belong to this business |
| Camp | business + farm + camp | A location belongs to one farm |
| Animal | business + stable animal ID | Current farm and camp must agree. Tag is text and may change. |
| Observation | business + event ID | Original farm, animal, actor, versioned content and observation time survive retries |

Treat movements separately. The reference model keeps the farm fixed while allowing a change of camp. A later transfer design must preserve the farm on past events, avoid granting a new farm access to the originating farm's other animals and distinguish movement from sale. The owner of historic records after a sale remains open.

## Proposed rules to test

Stable animal identity survives a new tag or camp. Keep farm ownership separate from location. A camp must belong to the selected farm. Record moves with source, destination and effective time. Decide whether a sale transfers history before implementing transfers. Prefer a recorded departure over hard deletion for real animals.

Require an active business membership and a permitted farm scope. Start with an owner managing membership and corrections, a recorder entering observations, and a reader viewing allowed history. These are candidate capabilities. Ask who works unattended, whether devices are shared and whether a vet needs persistent access.

## Read-only audit before migration

Start with the [transition checklist](transition.md) and [metadata query](../../tools/inspect-legacy.sql). The [SQL exercise](../../design-lab/postgres/model.sql) is a proposal for comparison and has no integration with the current backend.

1. Identify the development project and obtain a schema-only export privately. Review functions for embedded settings before versioning anything. Exclude rows, owners, credentials and storage objects.
2. Compare tables, keys, foreign keys, indexes, row-level policies, triggers, grants, bucket rules and realtime publications to the client calls. Record drift and missing constraints.
3. Rebuild a disposable database from reviewed SQL. Seed two synthetic farms with the same tag, an owner, a restricted member and an unrelated user. Verify allowed operations and cross-farm denial for tables and files.
4. Test revoked access and unauthenticated reads. Document recovery and rollback before proposing a change. Never apply the baseline to the live project as a setup step.
