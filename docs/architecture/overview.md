---
title: Application architecture
summary: How a phone capture reaches the herd register, a second device and an explained forecast.
status: draft
share: false
updated: 2026-12-21
---

# Application architecture

See the [product priorities](../plans/product-experience.md) and [phone performance review](../research/mobile-stack.md#what-makes-the-phone-feel-fast) for the first workflow, timing targets and where to measure delays.

## Phone demo

Both Android launches enter through [main.dart](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/main.dart). [Demo](../development/phone.md) starts before loading development settings or initialising Supabase. It injects local [farm data](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/demo/demo_data.dart) and per-user journals into the same MainPage and forms. Changing users replaces the navigator. The sample locations, change log and head counts are local previews. Demo role checks do not establish hosted permissions. Development keeps the existing authenticated backend and its original app ID.

## Account ownership

[Decision 0002](../adr/0002-business-account.md) is accepted. Individual sign-ins receive access within a farming business. [Role assignments](access.md) are proposed. Do not infer a business ID from an auth ID. The existing mobile client still uses legacy farmer ownership.

[Decision 0003](../adr/0003-managed-cattle.md) includes managers and cattle kept for other owners. The proposed app selects the operating business and authorised farm first. Within that scope ownership is a reporting dimension. Keep ownership selection out of routine weighing. See the [mixed-herd example](mvp-review.md#one-camp-two-owners).

## Groups and family trees

[Group movements](../adr/0004-group-movements.md) and [family links](../adr/0005-cattle-parentage.md) are agreed product requirements. The following phone workflow is proposed.

- **Move group.** Select Group 1, check the current camp and headcount, choose River and confirm the effective time and resulting camp counts. If some animals stay behind, transfer them to another group in Ridge first. Reconfirm when the membership has changed since preview.
- **Change group.** Select one or more animals and a destination group on the farm. Show its camp before saving. This also moves the selected animals if the two groups are in different camps. Keep the source and destination groups in place.
- **Prepare a job.** Choose a camp or a group. Confirm the animal list once. When resuming, keep the original list and show refreshed locations separately with their last update time. A transfer never marks a job done or skipped.
- **Open Family.** Show known parents and offspring on the animal card. Tap a relative to continue the tree within the user's access. Allow each parent to be added later. Check matching tags and identity before confirming a link. Avoid requiring pedigree details at weighing.

See [two moves and a family](mvp-review.md#a-camp-move-before-weighing) and the [proposed history rules](data-model.md#group-and-camp-history). The current Flutter app does not implement these workflows.

## Current product

Start at [main.dart](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/main.dart). Flutter loads bundled settings, initialises Supabase and routes on authentication state. [MainPage](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/main_page.dart) hosts [HerdWorkspace](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_workspace.dart). Its [repository](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) requests the user's farms and camps. It opens a sole location directly and requires a choice for multiple locations. Selecting a different scope replaces the old list and clears selection. Reload locations after changing farm setup. Swipe navigation exists. Herd data uses network requests and manual refresh.

Follow [AddCattlePage](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/Home/add_cattle_page.dart) → [CattleDbService](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/providers/cattle_db_service.dart) → optional initial weight → optional document uploads. The [registration coordinator](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/registration.dart) distinguishes a confirmed animal from unconfirmed child writes. It tries remaining documents without repeating creation. If the very first response is lost, the user still has to reconcile the herd. No client-only change can make these writes atomic.

Herd read errors reach a retry state. The repository rejects missing IDs, mismatched locations and duplicate IDs. Edits and deletes from the herd use the animal ID, farm and camp and require a returned row. These client filters cannot enforce authorisation. Check server policies and returning privileges before a pilot.

[CattleInfoPage](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/Home/cattle_info_page.dart) edits details and pregnancy status, reads weight and treatment history and opens documents. Providers exist for calvings and pregnancies. [Activities](activities.md) reads a confirmed subset of a loaded camp and saves a local session, including corrections and a separate Excel export. Statistics and Change log remain placeholders. An auth stream does not update the herd.

### Read an animal's local history

The [Activities register](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/cattle_register.dart) can load a camp from the existing repository or open a frozen session roster on this device. An [animal history](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/features/activities/animal_history.dart) is a read-only projection of the open user's book. Filter by farm and animal ID, retain each job's revisions, and order effective results by the original journal sequence. A later correction therefore leaves a newer weighing in first place. The register does not write to the legacy profile or to a second store.

The phone currently scans matching sessions for a single selected animal. Measure on large histories before introducing indexed local queries. Review the [shared weighing decisions](mvp-review.md) before connecting this view to server records.

## Proposed application

**Start with the job.** [Follow one weighing session](../product/field-decisions.md) from a quick entry to an explained estimate. The primary client is Flutter on Android and iOS. Reuse the same domain logic and design components in Flutter Web, with layouts designed for a larger screen. Keep all management actions available on the phone. Use a single modular application and one PostgreSQL backend until operations show a specific reason to split them.

**Decision status.** The business account, managed cattle, group movement and family tree requirements are agreed. Flutter first is the working direction. The module boundaries, upload protocol, forecast rules and rollout below are proposals. PowerSync is the leading sync candidate. The [isolated results](sync.md) cover synthetic workloads. Existing product widgets still call online services.

### How a record moves

```mermaid
flowchart TD
  M["Phone"] --> F["Flutter features"]
  W["Web"] --> F
  E["Tag reader or scale"] --> D["Device adapter"]
  D --> U["Job commands and validation"]
  F --> U
  U --> R["Farm-scoped repositories"]
  R --> L["Local SQLite and upload queue"]
  L -->|"Pending commands"| C["Upload connector"]
  C -->|"Authenticated writes"| P["Supabase Postgres"]
  P -->|"Published changes"| S["PowerSync"]
  S -->|"Allowed farm rows"| L
  P --> V["Scoped reports and estimates"]
  V -->|"Online detail"| R
  L -->|"Local views"| F
```

The diagram shows the proposed mobile path. Web shares commands and queries. Start with online reads and the same authenticated write contract on shared browsers. Keep persistent browser caching off until isolation and logout have been verified. On a disconnected browser, make the limitation explicit and preserve an unsent draft in the open page. Never indicate a durable save before confirmation.

### Responsibilities and interfaces

| Area | Owns | Must keep separate |
| --- | --- | --- |
| Session and access | Supabase Auth, selected business, allowed farms, device lock and last verified access | An identity is never a business key. Switching user closes the previous store and streams. |
| Herd | Tag and RFID resolution, animal card, group membership, camp history, parentage | One permanent animal ID survives moves and replacement tags. |
| Jobs | Session roster, capture, batch preview, corrections, missing animals | Reweighing adds history. Retry reuses the same event ID. |
| Transfers and lifecycle | Origin and destination checks, count changes, exits and audit | A change of camp is distinct from an ownership change. |
| Insights | Coverage, exceptions, trend inputs, forecast explanations, exports | Drill down with the same filters and permissions as the summary. |
| Platform adapters | Local database, network connector, attachments, camera, reader and scale | No vendor SDK or server key in a screen or calculation. |

Keep each feature's widgets, controller, domain rules and repository interface together under `lib/src/features/<feature>/` as work is approved. Bind implementations at app startup. Begin with immutable view state and small controllers using Flutter listenable objects and streams. Use one local query stream per view, cancel it on a scope change and discard late responses. Keep network state, local-save state and server receipt distinct.

### Activity sessions

[Decision 0008](../adr/0008-single-recorder.md) limits each session to one recorder at a time. The recorder can switch jobs on a prepared phone and [resume offline](activities.md#one-active-recorder). Other authorised people can review received results or run their own sessions. [Simultaneous recording](../plans/product-experience.md#nice-to-haves) is optional future work.

[Decision 0009](../adr/0009-farm-verification.md) sets one verification level per farm and activity. The owner can change it for everyone. Review [offline changes](activities.md#verification-settings) before implementing the [ranked checks](../features/verification.md).

The [activity design](activities.md) keeps several independent jobs in a session. Each job pins a template revision and an eligible list. The [trial](../features/activities.md) runs separately from the app. Preserve typed domain handlers for anything that changes farm state.

### From commands to views

| User action | Contract | Data the view needs |
| --- | --- | --- |
| Move a group | `moveGroup(groupId, campId, asOf, expectedRevision)` | Farm, current camp, roster revision, member count and preview of both camps |
| Change group | `transferMembers(animalIds, fromGroup, toGroup, asOf, revisions)` | Selected IDs, both groups and their camps, updated counts |
| Open family | `familyOf(scope, animalId)` | Permitted direct parents and offspring by stable ID |
| Start a session | `startSession(scope, selection, jobs)` | Authorised farm, location context, start mode, list or target if supplied, selection time and sync status |
| Finish the session | `finishSession(sessionId, finalSequence)` | Recorder, outstanding jobs, skips, pending receipts and rejected entries |
| Scan or type 0017 | `resolveIdentifier(scope, value, asOf)` | Matching active assignments, animal ID, camp, last accepted weight |
| Save 348.5 kg | `recordWeight(job, animal, grams, eventId)` | Local event, actor, original farm, observed time, pending status |
| Check the camp | `watchProgress(sessionId, jobId)` | Distinct covered, skipped and conflicting IDs plus upload state. Only a confirmed list supports missing and unexpected IDs. |
| Correct | `correctWeight(originalId, expectedRevision, grams, reason)` | Previous value, authorisation, replacement, reason and receipt |
| Review gain | `growthSummary(scope, window, target)` | Eligible observations, gaps, exclusions, data cutoff and calculation version |

Model a confirmed list, a count target and open recording as separate start modes. An incomplete download is a load error. Never silently fall back to an open job. Confirm a change of scope. Compute list membership from stable IDs across authorised camps within the selected farm. A cross-camp observation needs confirmation and does not move the animal. Keep any anonymous headcount separate from animal histories.

The phone should return to capture after a local commit. On web, keep the animal list beside the history and let the user compare two camps. Carry the same scope, units, date range and cutoff into a drill-down or export. Phone and web totals must reconcile when they use the same accepted records. Display a pending overlay when local results differ.

### Save, reconnect and recover

1. **Open.** First use needs online sign-in and a verified initial download. Cache authorised identifiers, any selected roster, current location, recent measurements and pending work. Load older details on demand. Label incomplete history. A first load without signal must explain what is unavailable.
2. **Capture.** Convert decimal kilograms to integer grams. Generate one UUID for the observation. Commit the local row and the PowerSync queue entry together. The SDK queue is the proposed single upload queue. Show “Saved on this phone” only after commit. Keep the editable input on disk-full or validation failure.
3. **Upload.** A connector submits immutable commands to an authenticated Supabase function. Derive the actor from the session. Recheck farm, permission, animal and revision at commit. A replay returns the original receipt. An ID collision with different content requires review. See the [transaction design](data-model.md#write-contract).
4. **Reconcile.** Retry temporary failures with bounded backoff. On permanent rejection preserve the original in a private review store before advancing the queue. Dependent writes wait for the parent receipt. Continue unrelated writes. Upload files separately and track incomplete attachments. Never retry a rejected event under another login.
5. **Refresh.** PowerSync delivers authorised changes, including corrections. Reconcile by event ID and stream results to the active screen. Cache “as of” time and mark shared totals partial if a device still has unconfirmed work. Do not treat silence from an offline phone as evidence of completion.

An offline device cannot learn of a fresh revocation. Decide the maximum offline interval and shared-device unlock rule before the pilot. On expiry lock access and preserve pending data for the original identity. On reconnection revalidate before sending or exposing the cache, remove revoked data from visible searches, reports and files and isolate unsent work. Test these behaviours separately from table access.

### Calculations and equipment

Keep counts and progress available locally. Use an authorised server query for complete history and comparisons. Start with plain SQL views or functions under caller permissions. Cache versioned results only when measurement shows a need. A correction invalidates the affected animal, time window and dependent totals. A phone can show a provisional local estimate from sufficient cached evidence with its cutoff. Never silently mix it into a confirmed business total.

Manual input, camera, Bluetooth readers and scales should all propose the same draft measurement. Keep the original unit, source and device reading ID. Pair one stable reading with one confirmed animal. If a tag is ambiguous or a scale disconnects, allow manual fallback and display the source. Always deduplicate re-delivery of the same device reading. Automatic acceptance needs its own decision.

### Change the existing product in small steps

1. Keep [HerdRepository](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/herd_repository.dart) as the seam. Introduce an authorised business context alongside the legacy implementation and compare reads on a disposable dataset. Never infer a membership from the signed-in user's ID.
2. When server integration is approved, connect one job behind a feature switch. Start with a fixed roster, manual entry, corrections and reconciliation. Compare with the [trial stories](../product/prd.md). Route each workflow through one write path during cutover. Check the session recorder on every submission.
3. Derive the animal history and missing list from the same observations. Add the web comparison view using the same query contract. Add target estimates only after coverage and forecast review. Retire old providers one at a time using the [transition plan](transition.md).

Proposed field targets at the 95th percentile are under 100 ms for local lookup and durable save, under 200 ms for ordinary navigation, under two seconds to a usable cached herd and under five seconds for connected peer visibility. Record device, dataset, network and sample size. Count lost, duplicated or leaked rows separately. A single integrity failure blocks a pilot regardless of speed.

### Environments and operation

Use disposable services and synthetic fixtures in CI, isolated development accounts for devices and a separate production environment only after approval. Keep server credentials outside the app. Version database migrations and sync rules together. Track queue age, rejected commands, replication lag, stale results, storage and traffic by environment. Avoid tags, tokens, payloads and personal details in diagnostics. Rehearse backup restore, rebuilding the replica and replaying pending work before cutover.

## Systems that stay separate

The [hub](../../site/README.md) is a Cloudflare Worker with D1, Access and a live update channel for project collaboration. It has no authority over cattle. The static [preview](../design/mockups/README.md) is a third surface. A hub login, questionnaire answer or mock record is never a production farmer account or herd event.

## Verification boundary

The [disposable lab](../../design-lab/README.md) includes SQL exercises with simulated actors and separate Flutter tests with synthetic Supabase Auth users. The product has no dependency on the lab. The [transition plan](transition.md) describes how to check a real development schema privately and how to reconcile legacy records before making a deployment decision.

## Before accepting this design

Inspect deployed schema and access controls, agree the first workflow and target devices, and demonstrate restart, replay, revocation and recovery on a disposable backend. Capture the decision and rejected alternatives. No migration, hosting change or offline guarantee is implied by this draft.
