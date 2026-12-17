---
title: Application architecture
summary: How to trace a record today and what must change before a field pilot.
status: draft
share: false
updated: 2026-12-17
---

# Application architecture

## Account ownership

[Decision 0002](../adr/0002-business-account.md) is accepted. Individual sign-ins receive access within a farming business. [Role assignments](access.md) are proposed. Do not infer a business ID from an auth ID. The existing mobile client still uses legacy farmer ownership.

## Current product

Start at [main.dart](../../stockman/lib/main.dart). Flutter loads bundled settings, initialises Supabase and routes on authentication state. [MainPage](../../stockman/lib/src/Pages/main_page.dart) asks the farmer service for the profile, takes the first farm and camp, then fetches one camp's cattle. Swipe navigation exists. Herd data uses network requests and manual refresh.

Follow [AddCattlePage](../../stockman/lib/src/Pages/Home/add_cattle_page.dart) → [CattleDbService](../../stockman/lib/src/providers/cattle_db_service.dart) → optional initial weight → optional document uploads. These are independent writes. If a weight fails after creation the animal may already exist. A failed herd read currently returns an empty list. Preserve both cases as regression scenarios.

[CattleInfoPage](../../stockman/lib/src/Pages/Home/cattle_info_page.dart) edits details and pregnancy status, reads weight and treatment history and opens documents. Providers exist for calvings and pregnancies. The Activities handlers are empty, and Statistics and Change log are placeholders. An auth stream does not update the herd.

## Proposed boundary

Keep widgets focused on entry and immediate feedback. A farm-scoped repository would read from local storage, commit an event and its outbox entry together, then let a separate worker exchange changes with the server. Authorisation belongs on the server. See [data and roles](data-model.md), [sync scenarios](sync.md) and [stack proposal](../adr/0001-field-client.md).

## Systems that stay separate

The [hub](../../site/README.md) is a Cloudflare Worker with D1, Access and a live update channel for project collaboration. It has no authority over cattle. The static [preview](../design/mockups/README.md) is a third surface. A hub login, questionnaire answer or mock record is never a production farmer account or herd event.

## Before accepting this design

Inspect deployed schema and access controls, agree the first workflow and target devices, and demonstrate restart, replay, revocation and recovery on a disposable backend. Capture the decision and rejected alternatives. No migration, hosting change or offline guarantee is implied by this draft.
