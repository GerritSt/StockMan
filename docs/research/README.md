---
title: StockMan research
summary: Evidence for decisions about the farmer's work, mobile capture and synchronisation.
status: draft
share: false
updated: 2026-12-25
---

# StockMan research

| Question | Evidence and implications | Next check |
| --- | --- | --- |
| What makes the phone feel fast? | [Flutter, storage and performance](mobile-stack.md#what-makes-the-phone-feel-fast) | Profile lookup, local saves, journal replay and Excel export on hardware. |
| What blocks the stores, and how do testers get the app? | [The app against both stores' rules](store-readiness.md) | Build a store file with a newer Flutter and read it, and build the iPhone app on GitHub's Mac. |
| What happens from the office to the kraal and back? | [Cattle lists, weighing and vaccination](kraal-workflows.md) | Rehearse the printed list and evening Excel update with synthetic records. |
| Which mistakes can be caught at the crush? | [Recording errors](recording-errors.md) and [ranked checks](../features/verification.md) | Compare manual checks with scale photos, including time per animal and errors missed. |
| Could StockMan estimate a weight? | [Weight estimates](weight-estimates.md) | Test against two past weighings of the same group. |
| Where is a farm's cattle data now, and how does it get in? | [Onboarding farm data](onboarding-farm-data.md) | Look at the first farm's headings, then load three invented files. |
| Can a photo do the farmer's typing? | [Gerrit's direction, which AI, which photos first, and how a vet could come in](photo-help.md) | Sort and read invented photos with four models, and compare with typing. |
| How do farmers say it in Afrikaans? | [Words from auctions, magazines and medicine leaflets](farmers-afrikaans.md) | Five farmers choose or correct the words on the page or on paper. |
| What does a medicine label say, and what is kept of a visit of the vet? | [Medicine and vet visits](medicine-and-vet-visits.md) | Photograph three bottles on the first farm and ask how the vet sends results. |
| Can two phones share a session without signal? | [Phones close together](nearby-phones.md) | Try two Android phones and an iPhone at a crush, also over a hotspot. |
| How are breeds and crosses recorded? | [Breed records](breed-records.md) | Ask Ignus how their list and auction papers write a cross. |
| Which jobs do livestock farmers do, and when should StockMan support each? | [Livestock activities](livestock-activities.md) | Stages agreed. Ask Ignus which three jobs his family does most. |
| How can farmers change activities safely? | [Activity templates](activity-templates.md) | Try a combined session, edit a template and verify the old records. |
| What should run on the phone, web and server? | [Mobile technology, hosting and sync](mobile-stack.md) | Measure a cold load, a small incremental sync and a recovery on real phones when field testing resumes. |
| How can we review changes on a phone? | [Local Flutter testing](local-flutter.md) | Reload a change and recover a saved record offline. |

Read the [proposed field trial](../product/field-decisions.md) and [offline evidence](../architecture/sync.md) alongside these notes. Research informs the [decision log](../adr/README.md). A finding alone does not approve a design.

Maintain one file per question or topic. Include the date, linked sources, direct evidence, interpretation, uncertainty, product impact and the next way to test it. Update this index and link from affected docs. Keep names, contact details, actual spreadsheets, private account links and raw interview material out of the public repository.
