---
title: StockMan product experience
summary: What works on the phone, what a farmer must finish in the MVP and what comes after public release.
status: draft
share: true
updated: 2026-12-25
---

# StockMan product experience

**First goal agreed on 21 December 2026. Perfect one experience.** A commercial beef farmer prepares a list on the phone, weighs and vaccinates in one pass with no signal, knows exactly what still needs attention and finishes the usual spreadsheet without typing the results again.

The [local Activities build](../features/activity-mvp.md) is the starting point. **MVP** means a complete experience for invited farmers. **Production** means a supported public release and the wider product that follows. **Nice-to-haves** need evidence before they get development time. The proposed order and targets below are open for review. [Accepted decisions](../adr/README.md) still apply. The [release roadmap](roadmap.md) tracks distribution and checks.

**Goal of the MVP, proposed on 23 December 2026.** One family runs its cattle work on StockMan for a week and wants to keep it. See the [goal, features and path to the stores](stages/2-field-mvp/field-mvp.md#the-goal).

**Release target.** The [field MVP](stages/2-field-mvp/field-mvp.md), since Gerrit ended Alpha on 23 December 2026 without its phone test. Alpha's eight checks are the [first test of the MVP](stages/2-field-mvp/field-mvp-testing.md#one-person-one-phone). Each stage is defined in [its own folder](stages/README.md).

## What to build first

**Next demo.** In Sample Farm, pick a confirmed list. Find 0017 beside 17, save 348.5 kg and leave vaccination open. Restart offline. Show the operator the right animal, its saved weight and the one job left to do. Confirm vaccination once and check both results in the export.

Start by timing this on an ordinary Android phone. Keep the full tag, distinguishing details, value and unit on the save action. Make the product and batch visible at confirmation. A simple, fast correct entry should need no further prompt. Interrupt only for a real risk. See [verification at the crush](../features/verification.md).

## MVP · one complete working day

Each row is required for the proposed field MVP. Read down for development order. Begin storage and access work alongside capture. **Local** means available to try on one device. **Partial** means a narrower version exists. **Open** means the result still needs building or proof in the app. A check passes only with evidence from the relevant build.

| Priority | What works today | What the farmer must be able to do |
| --- | --- | --- |
| 1 · Identify the animal | **Partial.** Search a selected camp list and open a local animal card. | Prepare the right farm and numbered group or camp. Confirm the expected list. Distinguish 0017, 17 and duplicate tags by animal details. Keep unexpected arrivals separate. A failed load must never look like an empty herd. |
| 2 · Record once | **Local.** One recorder, multiple independent jobs, four input formats and reusable templates. | Select once, weigh and vaccinate separately, one-handed. Keep the next action clear after a save. Never let selecting a row, a rapid second tap or a saved weight confirm a treatment. Preserve the original job when a template changes. |
| 3 · Prevent costly mistakes | **Partial.** Positive weights, required product and batch, explicit confirmation, skips and corrections. | Read back the exact kg and tag, compare with a dated prior weight where available, recheck a suspicious entry and change bottles without changing earlier doses. Apply the owner's farm-wide check for each activity. Keep the previous value, reason, person and time on correction. |
| 4 · Survive interruptions | **Partial.** Prepared work uses a local journal. New camp loads require connectivity. | Continue offline, restart, recover confirmed results and distinguish saved here, pending upload, rejected and synced. Show a failed save. Never silently drop a pending record or promise recovery of unsent data from a lost phone. |
| 5 · Trust shared results | **Open.** Sync has run separately in a lab. The live client still uses legacy ownership. | Sign in separately under a business, limit access by farm, keep one recorder per session and let another authorised phone see received results. Reconnect after a lost reply without duplicates. Verify backup, restore, sign-out, revoked access and farm separation. |
| 6 · Know what is left | **Partial.** Counts, outstanding filter, local history and reasoned skips. | Review each job by animal on the phone. Separate unseen, unexpected, partially done, explicitly skipped and unsent. Only call a tag missing against a verified list. Resolve outstanding work or record a reason. Never count a skip as a dose. |
| 7 · Finish the spreadsheet | **Partial.** A new workbook exports one row per animal and job. | Load and preview one agreed list format, resolve ambiguous matches, keep text tags and source order, and return a separate checked results sheet. Correct on the phone. No retyping or edits to the original file. Keep [one owner per animal](../architecture/mvp-review.md#one-camp-two-owners). A manager must be able to export only that owner’s cattle before sharing any mixed-herd results. |

**How to spend development time.** Start with 30% on capture and identification, 25% on reliability and access, 20% on preventing errors, 15% on history and unfinished work, and 10% on setup and Excel. These are planning weights. A wrong animal, false treatment, exposed record or lost save takes priority over the percentages.

## When the MVP is ready

The [field scorecard](stages/2-field-mvp/field-mvp-testing.md#field-scorecard) holds the pass conditions, beside the [seven trial stories](../product/prd.md). All checks are pending. The [stage definition](stages/2-field-mvp/field-mvp.md) says who the MVP is for and what must be true before it starts.

## Production · a product farmers can rely on

**Required before strangers use it.** Since 22 December 2026 the public arrives in [Beta](stages/3-beta/beta.md), so everything here except billing is due before the public Beta. Carry forward every MVP check. The following are additional public launch requirements. The [store checklist](stages/3-beta/beta-testing.md#store-checklist) separates Android and iOS.

| Priority | Current gap | Public release outcome |
| --- | --- | --- |
| 1 · Protect the register | Access, sync and recovery still need end-to-end proof. | A new farm can onboard, recover access, assign a manager, remove a worker and restore a backup. Upgrading preserves pending work. One owner per animal and a manager-prepared report keep mixed herds accurate. |
| 2 · Run without a founder present | Today's launches serve development and demonstration. | Clear setup, permission explanations, sample data separate from real records, useful errors, export, deletion requests, accessible controls and a support route tested by an independent user. |
| 3 · Operate a release | No launch approval. | Signed packages, verified privacy statements, field performance evidence, diagnostics without identifiable cattle data, tested migration and rollback, staged rollout and a named support owner. Settle billing and entitlements before charging. |

**Production expansion, in order.** These support the wider product. They do not all have to ship before a focused public launch.

1. **Herd register.** Replace group labels with dated movements between [numbered groups and camps](../adr/0004-group-movements.md). Preserve old sessions. Link [parents and offspring](../adr/0005-cattle-parentage.md) through ownership and location changes. Both are accepted product requirements with implementation pending.
2. **Management insight.** Go from local history to authorised, shared animal timelines, measured weight gain and group comparisons with dates, missing readings and sample sizes. Keep phone actions complete. Use the web for wider comparisons.
3. **Equipment.** If manual entry limits throughput, support one proven reader or scale and keep manual fallback. Test a disconnect, a repeated signal and a changed tag before generalising. Specific equipment remains optional until selected.

## Nice-to-haves

Keep these outside the MVP. Revisit an idea when the stated problem appears. Record evidence and a scope decision before moving it up.

| Idea | What it might help a farmer do | Revisit when | First experiment |
| --- | --- | --- | --- |
| Farm map | See the farm, its camps and which cattle are in each one. Gerrit's idea on 23 December 2026. The place follows from [the camp each group is in](stages/2-field-mvp/field-mvp.md#groups-and-camps), not from GPS on the animals. | Groups and their camps have stayed correct through the first farm's week | Draw the camps by hand over a simple outline, without signal. Move Group 1 and check that its cattle appear in the new camp. Compare how fast someone finds a group with the plain list. |
| Different verification levels by user | Tailor checks for a particular user and activity. The [initial design](../features/verification.md) uses the same level for everyone on that farm. | A farm can show where the common rule costs time or misses errors | Test an owner-defined exception, removal and return to the farm rule after an offline restart. |
| Multiple people recording in one activity session | Divide one job by animal or weigh and vaccinate at separate stations. On 23 December 2026 Gerrit leaned to one person per session for now, because most farms have a single chute. Later a session should be “a living thing between session workers”, such as for inspections, joined over the internet or Bluetooth, like a Spotify Jam. The [research](../research/nearby-phones.md) says what works between phones. The [MVP](../adr/0008-single-recorder.md) has one recorder at a time. | One recorder slows the team down at the crush or during inspections | [Join two phones online](../features/activities.md#one-session-on-two-phones), record offline and reconnect in either order. Check attribution, duplicate ticks and a missing phone. |
| Join a shared session offline | Let a late arrival join at a kraal without signal. The [initial design](../adr/0007-online-joining.md) covers continuing offline after joining online. | Farms regularly need someone to join after leaving coverage | Try joining a second phone with invented cattle. Verify farm access, the same confirmed list and no duplicate session after reconnecting. |
| External owner login | Let an owner check their own cattle directly | Managers repeatedly need to send updated reports | Prove access stays limited to that owner's cattle in a mixed herd. |
| Shared ownership | Record percentage interests in one animal | A pilot farm actually needs split ownership | Try one jointly owned bull and verify that herd totals count it once. |
| Scheduled activities | Plan the next session, assign work and see what is coming up | The recorder repeatedly rebuilds the same dated list | Prepare a suggested list from a farmer-chosen date. Require confirmation before starting. |
| Reminders and follow-ups | Return to an unresolved animal without keeping a separate diary | Farmers can show missed follow-ups after sessions | An optional due list with snooze, completion and cancellation. No automatic messages. |
| Send a sick animal's photo to a vet | Reach a vet with a photo and a short report. Gerrit's idea on 25 December 2026, "for the future". The [research](../research/photo-help.md#straight-to-a-vet-later) has the rules for vets and who offers it already. | Farmers use photos in StockMan, and a registered vet wants to take part | Suggested: one page of facts from the animal's record, sent to the farmer's own vet by WhatsApp. No diagnosis. Ask vet and farmer if it saved a call or a trip. |
| AI assistance | Ask a question about the herd or draft a short handover. On 25 December 2026 Gerrit placed a chat helper in the [one place for photos](stages/3-beta/beta.md#photos-that-do-the-typing), in the future. | Records have stable meanings, useful history and access boundaries | Answer “Which cattle did we skip?” with the source records. Compare with a deterministic filter. Keep any write behind explicit review. |
| Camera entry | Reduce typing with gloves on | Measured time or wrong-tag errors justify another input path | Test similar tags. Never save a guessed identity. |
| Voice session assistant | Open a session and say the tag, weight and “vaccinated” with both hands busy. The phone handles routine entries offline. A larger online assistant answers questions about the herd. | The [one-phone checks](stages/2-field-mvp/field-mvp-testing.md#one-person-one-phone) have passed, and measured time or wrong-tag errors justify another input path | Say 0017 and 17 with 348.5 kg in Afrikaans and English over kraal noise, with no signal. Show each entry large and read it back before saving. Never save a guessed identity or count a misheard word as a dose. Compare time and errors with the keypad. |
| Forecasts and comparisons | Plan sale groups or identify animals needing another measurement | There are repeated dated weights with comparable management groups | Show assumptions and sample size. Check predictions against later readings before using them for decisions. |
| Reader and scale connections | Capture a tag and stable weight directly | A pilot farm identifies its actual hardware and bottleneck | Compare one reader and scale with manual entry. Test disconnects and duplicate signals. |
| Named favourites | Launch a typical set of activities in one tap | Reusing the previous session order proves insufficient | Save an ordered combination without inheriting prior outcomes, product or batch. |
| Rich Excel mapping | Accommodate different workbook layouts and formula columns | We have examples of more than one real layout | Preview changes to a copy and reconcile unmatched identifiers. Keep originals untouched. |
| Full breeding, feedlot and finance modules | Manage a wider business in one place | A repeat customer identifies a specific job worth replacing | Start with one report and measure the remaining manual work. |
| Other livestock species | Use the same workflow outside commercial beef | Several farms show the same unmet need | Map one different identifier, workflow and animal history before reusing cattle rules. |
| Extensive dashboard customisation | Adapt the home screen to a role | Repeated work cannot be reached quickly from the standard view | Compare one shortcut with the existing layout. |

A planned vaccination never counts as a treatment. Keep a model suggestion separate from a confirmed record. A simple check remains available when equipment fails.

## Maintaining this list

When a feature changes, update its current behaviour and link the proof. Keep development tasks in [Work](../../tasks/), trial stories in the [PRD](../product/prd.md) and the order of release checks on the [roadmap](roadmap.md). Retain the reason when moving an idea between sections.
