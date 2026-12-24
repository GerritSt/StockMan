---
title: Extending cattle activities
summary: Versioned forms, per-job outcomes and typed effects for one recorder per session.
status: draft
share: false
updated: 2026-12-21
---

# Extending cattle activities

The local MVP is in development. [One person at a time](../adr/0008-single-recorder.md) records the session. The architecture remains a proposal. Read the [farmer walkthrough](../features/activities.md) first. The [sample](../../design-lab/activities/stockman-activities.html) is a disposable interaction test. Keep the production client in Flutter. No database migration or server behaviour is approved here.

## What the Flutter build does today

[ActivitiesPage](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/Activities/activities_page.dart) owns a nested navigator keyed to the authenticated user. The existing repository supplies permitted camps and validates cattle IDs on load. The operator explicitly selects a subset. A loaded response does not prove full camp coverage. [Session setup](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/setup.dart) freezes a minimal roster of animal IDs, tags, groups and colours. Each session covers one camp. The sample uses a different application ID and seeded camps.

[ActivityBook](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/activity_book.dart) applies a validated journal command only after a successful write. An animal can have one effective outcome per session and template ID. Each template appears at most once per session. An edit publishes a new revision. A correction references its predecessor and includes a reason. Local locking is final. The job ID in this build is the pair of session and template IDs.

[PhoneJournal](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/journal.dart) appends a newline-delimited versioned command and flushes it in the app support directory. It checks the owner, sequence and event identity on replay. A torn final frame is excluded and removed on the next append. Invalid complete records block opening. An uncertain write requires reopening. This is an interim single-device store, without application-level encryption, server receipts, backup or a sync queue. Review retention, device access, revocation, compaction and migration before using real records. Do not simply run a second writer beside this one.

[Workbook export](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/workbook.dart) creates a new XLSX with inline text for tags and a numeric weight cell. Results reflect the latest effective entry. The local history preserves earlier values. The export is a report, not a restorable database backup.

## Multi-field custom activities under review

Flutter already supports ordered activities, reuse and single custom answers (confirmation, choice or text). The [Alpha design](../design/brief.md#choosing-activities) adds a form with several answers, including numbers with units, in the HTML study. Keep one effective result per session, animal ID and activity ID. Snapshot the form revision and stable field IDs, labels, order, options, units and required flags. Validate the entire answer set before writing one journal event. Preserve blanks and skip reasons. Keep built-in weight and vaccination rules separate. A custom numeric field cannot update a weight history or stock ledger.

Before implementation, settle the Excel layout for individual fields. Verify old journal commands still replay, revised forms preserve earlier answers, corrections replace a whole result with a reason, and a restart reproduces the same progress and export. These are design considerations outside the current release work list.

## Four separate concepts

1. **Activity type** defines what a result means. The app owns stable keys such as `weight`, validation, units, authorisation, history and effects. A label never selects a handler.
2. **Template revision** is an immutable, business-owned description of one activity. It chooses a supported type, display label, approved optional fields, stable choice codes and shared prompts. Publish edits as the next revision. Archive instead of deleting a referenced revision.
3. **Field session** represents a pass through the kraal. Each selected activity creates a distinct **job**. Jobs may share a location, printed list and animal lookup. Each has its own version, eligible animals, setup values, progress and permissions.
4. **Observation** is one recorded result for one job. A reasoned skip is a separate outcome. Neither identifies an action on a sibling job. Keep history even if a label, tag or template changes.

## Verification settings

[Decision 0009](../adr/0009-farm-verification.md) gives the owner a farm-wide choice per activity. [Methods and suggested levels](../features/verification.md) remain proposals.

**Proposed implementation for review.** Resolve a farm setting by farm and stable activity ID, falling back to the StockMan default only when the farm has no override. Renaming a template must not reset its checks. Validate the owner's authority and farm scope when saving changes. Keep a revision and show the effective rule at setup. A missing download is different from a known default.

Apply changes to new jobs after refresh. Keep the revision used by each prepared job so an offline restart resumes consistently. If an older phone submits work after a change, preserve the original result and flag any unmet check for review. Never silently relax a required check or discard unsent work. Agree how existing jobs adopt changes before implementation.

## One active recorder

Proposed workflow for a connected backend. Bind the session to its recorder and prepared phone. Check the farm and job permissions before accepting results. Another member may view permitted records or start a separate session. Never grant recording access from a report.

The recorder can switch jobs and resume a prepared list offline within the authorised period. Preserve the roster, pinned templates, setup and local saves. On reconnect, verify access and upload under the original identity. A lost phone or change of recorder needs a recovery decision. Never infer a handover from silence.

Before confirming closure on the server, account for commands through the last local sequence and review outstanding outcomes and skips. Retrying Finish must be safe. Keep incomplete uploads visible. The current local lock is independent of this proposed server step.

## Joining and finishing a shared session

**Deferred.** The [two-phone option](../plans/product-experience.md#nice-to-haves) would require online joining, a verified list per device and separate receipts before closure. See [0007](../adr/0007-online-joining.md). The MVP needs no participant list or join command.

## Input formats and activity rules

The four [initial input formats](../features/activities.md#ways-to-enter-a-result) describe fields. Adjust them as activities are built, retaining support for earlier template versions. The activity type defines what those answers mean. Keep session setup, per-animal answers and the resulting operation separate. Each template version declares which fields are shared, which apply per animal and which are required. A blank is outstanding. Skips and corrections have their own reason and author.

| Field | Current Flutter example | Proposed design |
| --- | --- | --- |
| Confirmation | `confirmation` and `vaccination` | The same tick can record a sighting or confirm a specific job. Only a validated vaccine job carries product and batch. |
| Measurement | `weight` | Validate units, precision and limits for the specific activity. Preserve integer grams for weights. |
| Single choice | `choice` | Save a stable option code against the pinned version. |
| Short text | `note` | Require bounded text for a finding. Allow optional notes on other types. |

A numbered group selects animals. A tick list describes how the operator records results. Anonymous tallies, identified lists and open recording use different progress rules. Keep operations affecting the register behind the dedicated handlers below.

## UI contract

| Owner | Responsibilities |
| --- | --- |
| Activity catalogue | Expose permitted types and published templates. Offer a preview and a future-only edit. An unknown revision opens read-only until supported. |
| Session controller | Freeze the selected revisions, set job order, resolve the animal once, expose the eligible jobs, resume work and review the list. |
| Input widgets | Render supported controls for setup or individual capture. Field IDs, choice codes and units travel with values. Human labels may change. |
| Job handler | Validate typed input and produce a domain command. Register each type once at app startup. Avoid switches in the menu, session controller and worksheet. |
| Local repository and upload service | Commit each event and queued command together. Check scope and permissions again at acceptance. Return receipts and project the latest effective outcomes. |
| Worksheet adapter | Map stable IDs to the chosen workbook layout outside the activity definition. Preserve source row identity and text tags. Export a separate preview, never infer completion from a blank. |

### Extension paths

**A farm adds an informational activity.** Use a supported form such as confirmation, text or a single choice. Set its label, options, shared prompt and optional per-animal note. Preview, publish and reuse the existing informational handler. Store typed answers with bounded size and stable field IDs. No arbitrary scripts, formulas or table names are allowed. A farm label such as “Move” cannot alter a camp. Prevent confusing imitations of managed operations in the production editor.

**A developer adds a new operation.** For [group movements](../adr/0004-group-movements.md), provide separate handlers for moving a group to another camp and transferring selected animals to another group. Check both locations, current membership, permissions and group revisions before committing the previewed change. Add integration tests for a stale destination, a conflicting move, retry and access loss. Migration may be necessary for a genuinely new domain effect. Existing activity forms and rendering should not need edits.

**An owner revises a template.** Keep the type fixed. Save a new version with optimistic concurrency on the parent revision. New jobs use the new version. Earlier sessions use their frozen one, including offline and after retirement. Never change the meaning of a stored code. Add a new code or type instead. Reusing a session copies template identities and order only. Require fresh setup values and explicit list confirmation.

## Proposed data additions

| Entity | Essential fields and constraints |
| --- | --- |
| activity_templates | Business, template ID, type key, current published revision, retired time. Authorise editing separately from recording. |
| activity_template_versions | Template ID and integer revision, schema version, display name, ordered field definitions, actor, publish time. Immutable after publication. |
| field_sessions | Business, farm, ID, recorder membership, effective date, list reference, state and revision. One active recorder across all jobs. |
| session_devices | One recording device per session in this proposal. Keep snapshot version, last receipt, final sequence and reconciliation status. |
| jobs | Session, job ID, order, template ID and revision, typed setup snapshot, eligibility and state. Multiple jobs can use one template. |
| roster_items | Unique job and animal, original row reference, original display tag. Never use the tag as a database key. Confirm duplicates before freezing membership. |
| observations and outcomes | Job, animal, event ID, operator, session device, local sequence, time, source and revision. A correction points at the event it replaces. Store a reasoned skip independently of a domain measurement. |

Use scoped foreign keys across business, farm, job and animal. A typed weight row continues to own integer grams. Keep clinical facts and moves in their domain tables. Only bounded informational answers and display metadata need flexible fields. A new custom field must not silently change a standard report. Reconcile this proposal with [the logical schema](data-model.md) before any SQL.

## Failure and replay rules

Check [preventable recording mistakes](../research/recording-errors.md) before committing a result. Retrying an upload protects the stored value but cannot detect a typo at the crush. Camera checks remain a proposal.

- Reconcile against the same session, job and animal. Results for different jobs coexist. A replay of one command returns its receipt. If two independent commands claim the same unanswered item, retain both as evidence and mark the item conflicting. Do the same for a tick competing with a skip or two corrections to one predecessor. Count no disputed result as complete until authorised resolution. Never use upload order to choose the winner or infer two treatments. A deliberate repeat measurement remains a separate observation.
- Confirm an animal before capture. Commit each job independently. If the phone dies after saving a weight, vaccination is still outstanding. Resuming should open the unfinished job with no action pre-confirmed.
- Preserve the template revision, original job setup and event ID in the local command. Retry the same payload with the same ID. A real reweigh has a new ID. A correction has a new ID, a target revision and a reason. Keep the audit chain.
- For each verified job list, partition eligible IDs into done, skipped, conflicting and outstanding. Unexpected IDs are separate. Pending counts are overlays on events. A rejected event cannot establish completion. The session's remaining headcount is the union of outstanding and conflicting IDs across jobs. Never sum job headcounts.
- Allow a local pause with no loss of committed results. Display partial results while uploads are outstanding. Check pending events, unresolved exceptions and permissions before server closure. Preserve skips for follow-up. Reopening or correcting a closed session needs an explicit authorised flow.
- The existing [KraalCheck](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/kraal_check.dart) assumes a single weighing per job scope. Extract a neutral per-job coverage calculation before reuse. Feed it resolved outcomes keyed by job ID, never a whole multi-job session. Preserve the existing replay and farm tests.
- Cache approved definitions with the working set. Unknown or unsupported types must preserve data and explain why entry is unavailable. Enforce all required fields and domain invariants at the server even if a client is stale.

## Boundaries of the demonstration

The trial runs a single synthetic operator with a fixed, verified four-animal list. It indexes a template once per session. A real session needs independent job IDs. The demo uses visible option strings and a simple event chain, saves to browser storage when available and otherwise stays in memory. It has no authentication, real offline guarantees, cross-device updates, real herd access, workbook integration, server validation or post-close corrections. It records information only. Do not enter real farm data.

Before integrating the local workflow with a production backend, choose one job and prove idempotent upload, recovery, revocation, history projection and conflict handling. The existing standalone coverage experiment models remote outcomes. The local book has no remote state and only tracks effective local outcomes.

Run `node tools/check-activities.mjs` from the repository root with Node 24 and Google Chrome, or set `CHROME` to a compatible executable. The check opens local, synthetic pages at 360 and 1100 pixels. It exercises registration, setup, reordered reuse, invalid entries, independent results, skipped work, corrections, paused versions, review and closure. It does not replace physical field testing.
