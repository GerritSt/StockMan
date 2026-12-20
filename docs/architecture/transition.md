---
title: Moving from personal ownership to businesses
summary: Safe checkpoints, validation evidence and rollback limits for an eventual cutover.
status: draft
share: false
updated: 2026-12-20
---

# Moving from personal ownership to businesses

**Design only.** The client and lab have different contracts. Never run the lab SQL on Supabase. Keep farm mappings, access exports, account identifiers, row counts and exceptions private.

## 1. Establish the baseline

Run [the metadata inventory](../../tools/inspect-legacy.sql) only in a fresh, read-only session against an authorised development project with access to the catalog. It reports the nine client relations, missing expected fields, data types, policy counts, foreign keys, uniqueness and realtime publication. It does not establish whether a policy is correct. Check policy predicates, effective grants, triggers, RPCs and storage rules privately. Verify cattle-documents and profile-images separately. Review actual use of optional fields before declaring a mismatch a defect.

Rebuild a disposable copy from reviewed schema-only migrations. Pin the project and schema revision in the private run log. Rehearse restore from backup in isolation. Stop if the environment or restoration path is unclear.

## 2. Agree who owns what

Record the operating business and the cattle owner separately. For a mixed herd, ask which animals belong to which owner and from what date. Leave unsupported assignments unresolved. Never infer ownership from the original login, the farm, or the person who recorded a weighing. See the [mixed-herd example](mvp-review.md#one-camp-two-owners).

| Legacy input | Candidate mapping | Hold for review if… |
| --- | --- | --- |
| farmers.id | Auth subject and person profile | Missing identity, duplicate identity or incomplete registration |
| farms.farmer_id | Explicit owner-confirmed business and membership | Ownership is inferred solely from a shared email, name or login |
| camps.farm_id | Existing farm under the assigned business | Farm is missing or maps to more than one business |
| cattle.id, farm_id, camp_id | Preserve animal ID, current location and tag text | Camp belongs elsewhere, tag collision or ambiguous transfer |
| cattle.group_name and camp_id | Map each verified group to a farm-specific number and starting camp with the farmer. Preserve the source label for reconciliation. Reconcile each animal once at the cutover date. | Missing label, same label in different camps or a proposed group spanning farms |
| calvings.cow_id and calf_id | Preserve birth evidence and verify each proposed parent link separately. | Missing animal reference, disputed identity or unclear genetic parentage |
| Historical child records | Stable source table and source ID to event mapping | Orphan, unknown date precision or time zone, or ambiguous cow/calf |
| Documents | Verified metadata, parent and private object path | Missing object, public access or a path outside the farm |

Check the [group and camp history](data-model.md#group-and-camp-history) against original camp totals. Never project today's groups onto past weighings. Keep unknown historical membership explicit. Preserve unlinked calving outcomes without creating placeholder animals.

Do not merge farms automatically. Keep a reviewed mapping for every farm and a list of exceptions. Preserve calendar-only dates as dates. Never invent a recorder, observation time or weight precision for old data. Record provenance and reconcile every source ID before retrying an import.

## 3. Rehearse without changing production

1. Add the proposed relations alongside legacy tables in the disposable database. Deny access by default. Use verified user identity, never the lab session setting. A tenant key on a request is a selector, not proof of permission.
2. Backfill in restartable batches using unique source IDs. Check counts by business, farm and source type, then compare individual IDs, values, units, dates and parent links. A second pass must add zero duplicates. Require zero unresolved ownership or orphan exceptions before switching reads.
3. Test access as account administrator, farm manager, recorder, reader, revoked member and unrelated user through the actual client API and signed document URLs. Verify that changing logins also removes stale selections and device caches.
4. Shadow-read and compare. Choose a short write pause or a reviewed catch-up protocol. Account for offline devices and unsent work before enabling a new writer. Require a named operator, reconciliation evidence and explicit deployment approval.

## 4. Recover deliberately

Before the first new write, revert the read switch and verify the original totals. Afterwards, pause both writers, retain unsent local data, reconcile committed events and assess backwards compatibility. Do not restore an older backup over new records or promise a rollback without a replay path. Keep the old schema until the agreed retention and recovery checks pass.

## Evidence to return

Record a sanitised pass, fail or unknown for each checkpoint, the tested revision, the failing synthetic scenario and the responsible reviewer. No definitive migration can be written from Dart models alone.
