---
title: How a farm's data gets into StockMan
summary: One way of loading for every kind of file, where AI helps, and the work split over the product stages.
status: draft
share: true
updated: 2026-12-25
---

# How a farm's data gets into StockMan

On 23 December 2026 Gerrit agreed the [order of what to support first](../research/onboarding-farm-data.md#the-short-answer). He suggested a system that takes in documents, perhaps with an AI agent that works out how each farmer's data looks, and asked for phases so that no stage is overwhelmed. On 24 December 2026 he asked to build what was designed. **Phase 1 is built** and in Ignus's version since 25 December, see [how it works](#how-phase-1-works) and the [build log](../build-log/load-excel-list.md). **The later phases are a proposal** and approve no app code.

## The short answer

**Build one loading path now and add cleverer readers to it later.** Every phase uses the same check screen, the same rules and the same undo. AI joins in Beta, when strangers arrive with files nobody has seen.

| Phase | Stage | What a farmer can do | Size |
| --- | --- | --- | --- |
| 1 | Field MVP, first farm | Load one cattle list from Excel or CSV, checked on the phone. Type tags quickly without a file. | Medium |
| 2 | Field MVP, before other testers | Load old weights with their dates ([built](../build-log/old-weights.md), and in Ignus's version since 25 December 2026), exports from the testers' own programs, and a changed list again. | Medium |
| 3 | Beta | Let AI suggest the layout when the app is unsure. Photograph a page if typing proves too slow. | Medium |
| 4 | Production | Load from scales and tag readers. Link to breed society and national systems. | Large, one link at a time |

Each phase is useful on its own. If time runs short, phase 1 alone still gets the first farm started.

## One path for every file

1. **Read.** Turn the file into plain rows. Nothing is changed or left out.
2. **Suggest a reading plan.** The plan is a short list of instructions. "The headings are in row 3. Column B is the tag. Column D is the birth date, day first. Each sheet is a group."
3. **Check.** The farmer sees the plan with a few of their own cattle and changes what is wrong.
4. **Load.** Ordinary code follows the plan, always in the same way. It lists every row it cannot use.
5. **Keep a receipt.** The plan, the date and the cattle added are kept, so the load can be undone and the plan used again.

**The reading plan is the system that fits each farmer.** It is saved for that farm. Their next file with the same layout needs no questions. A plan for a known program, such as BenguFarm, can be shipped with the app.

**Who suggests the plan can change without touching the rest.** First it is a list of rules, later AI, and for a known program a ready-made plan.

## Where AI helps, and where it must not

| Step | Rules on the phone | AI |
| --- | --- | --- |
| Match "Oormerk nr", "Tag" or "Koei no." to the ear tag | A list of Afrikaans and English words, and what the values look like | Helps with words and layouts nobody expected |
| Find the headings, or notice that each sheet is a group | Simple cases | Helps with messy sheets |
| Copy tags, dates and weights | **Always** | **Never.** It could change a digit without anyone seeing. |
| Find double tags and impossible dates | **Always** | No |
| Read a photo of a page | Not possible with these rules | Reads it. The farmer checks every row, because here AI does read the tags. |
| Decide what is saved | No | No. The farmer decides. |

**One question to AI is enough. A free-running agent is not needed.** The app asks once for a plan in a fixed form, checks it and shows it. That is cheaper, quicker and easier to test than an agent that works on the file by itself. Importer makers describe the same order. [CSVbox](https://csvbox.io/resources/ai-column-mapping) tries exact and similar names first and uses AI only for what is left. [Dromo](https://dromo.io/blog/will-ai-agents-kill-the-csv-importer) argues that fixed checks and a person's confirmation stay necessary. Both sell importers, so they are not neutral.

**If AI is unsure, wrong or not available,** the farmer sets the columns by hand on the same screen. No farm depends on it.

## Without signal

| | Works without signal |
| --- | --- |
| Read an Excel or CSV file, match columns by rules, check and load it on the phone | Yes |
| Type tags | Yes |
| Use a saved reading plan again | Yes |
| Suggest a plan or read a photo with AI | No. The app says so and offers matching by hand. |
| Show the new cattle on the second phone | Only after both phones have had signal |

## What AI would cost

**The price per farm is tiny. Building and looking after it is the real cost.** These are estimates from [published prices](https://platform.claude.com/docs/en/about-claude/pricing) for Claude, in US dollars. We have not measured them or compared other providers.

| One request | Assumed size | Cheapest model | Strong model |
| --- | --- | --- | --- |
| Suggest a plan from the headings and five rows | 2,000 tokens in, 1,000 out | Under $0.01 | About $0.03 |
| Read a photo of one page | 5,000 tokens in, 4,000 out | Under $0.01 | About $0.10 |

At the higher price a thousand farms would cost about $30 for plans, or $100 for one page each. Prices used per million tokens: $0.10 in and $0.50 out for Haiku 5.5, $4 in and $20 out for Opus 5.5. Choose the cheapest model that passes the same test files.

AI also needs a small server part, because a secret key must never be inside the app. Give each farm a daily limit and the whole service a monthly one.

## What it means for the farmer's data

- **The file stays on the phone** in phases 1 and 2. Only the chosen columns are saved in the farm's account.
- **Ask before AI, every time it is a new kind of file.** "Send the headings and 5 example rows to an AI service to suggest the columns?" No is a full answer.
- **Send as little as possible.** Headings and five rows, with phone numbers, emails and ID numbers taken out. A name can still slip through, so the farmer sees what will be sent. A photo is sent whole, so it needs its own question.
- **Farm data counts.** South Africa's privacy law, POPIA, protects [companies and trusts as well as people](https://cms.law/en/zaf/publication/managing-cross-border-data-transfers). Sending information abroad needs a ground such as consent or a binding agreement. Have this checked by someone who knows the law before Beta.
- **Apple asks for it too.** Its [rule 5.1.2](https://developer.apple.com/app-store/review/guidelines/) says an app must say clearly when personal data goes to third-party AI and get permission first.
- **What the AI company keeps.** Anthropic, for example, deletes [API requests within 30 days](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data), with exceptions such as misuse. Check this, and that the data is not used for training, for whichever provider is chosen.

## The phases

### Phase 1 · First farm

- Excel and CSV, chosen in the app. One row per animal, on one or more sheets.
- Rules suggest the columns in Afrikaans and English. The farmer corrects them.
- Tag, tag colour, sex, breed, birth date, mother's tag, group and note. Other columns are listed as not loaded.
- The result is shown before saving. Rows to check can wait. Undo takes the load back until work is recorded.
- Loading the file again adds only cattle that are not in yet. Sold and dead cattle stay out.
- Quick typing, and adding an unknown tag at the crush.

**Not in it:** AI, old weights, changing cattle that are already in, old treatments.

**Done when** someone who did not build it loads the first farm's real list on a phone without help, and the count and ten random cattle match the file.

#### How phase 1 works

```mermaid
flowchart LR
  file["The file"] --> input["input/ plain rows"]
  input --> table["list_table.dart sheets joined"]
  table --> plan["suggest_columns.dart the reading plan"]
  plan --> rows["list_animal.dart one animal a row"]
  rows --> check["list_check.dart ready, question or out"]
  check --> load["load_list.dart into the diary"]
```

- **A loaded animal is an ordinary animal.** The record is `cattle-added`, the same as for typed tags, so an app without this part still shows the herd. The part `list` of the record holds the receipt: the file name, the reading plan, the row of each animal, the rows that wait and the answers.
- **Two new things can stand on an animal.** `mother` is the ID of the mother. `details` holds what the app has no place for, by name.
- **A record holds at most 250 animals,** so that it can be sent to the other phone. All parts of a load are saved together or not at all.
- **An answer that adds nothing** is a record of the kind `list-answered`.
- **Taking back** corrects every record of the load. Its cattle leave the herd and the diary keeps what happened.
- **A row is known again** by its tag. Without a tag it is known by its place and by what stands in it.

### Phase 2 · Before other testers

- Old weights, in dated columns or one row per weighing. Gerrit asked for this part on 25 December 2026, and its [plan](../plans/stages/2-field-mvp/old-weights.md) waits for him.
- One real export from each program the testers use, with a ready-made plan for it.
- A changed file. The app shows what differs and asks before changing an animal.
- Open a file in StockMan straight from WhatsApp or email.

**Done when** each tester loads their own data without a founder. Write down every column the rules missed. That list decides how much AI is needed.

### Phase 3 · Beta

**Since 25 December 2026** Gerrit wants [one general place for photos](../plans/stages/3-beta/beta.md#photos-that-do-the-typing). A herd list on paper would come in there and use this path. The conditions below stand until he decides on the trial.

- AI suggests the plan, only when the rules are unsure and the farmer agrees.
- A photo of a page, only if typing tags proved too slow.
- Limits on use, a switch to turn AI off, and a set of test files with known answers.

**Done when** AI gets more of the test files right than the rules alone, no wrong tag is saved without the farmer seeing it, and loading still works with AI switched off. **If the rules already read nearly every tester's file, leave AI out.**

### Phase 4 · Production

- Files from scales and tag readers, as weighings.
- Old treatments and family links, if farmers ask for them.
- Links to RMIS, LITS or a breed society, one at a time, each with its own approval.

## What has to be right from the start

These are cheap now and expensive to change later.

1. **Keep the plan apart from the loading.** Then AI can be added without rebuilding.
2. **Keep the tag exactly as the farmer wrote it.** 0017 and 17 stay different.
3. **Mark where each fact came from,** loaded or recorded, and from which file. Undo and loading again both need it.
4. **Use the same path as every other change** to the herd, so loaded cattle reach the second phone and follow the same [safety rules](data-model.md#write-contract).

## Still open

- What the first farm's file looks like. Gerrit asks around 4 January 2027.
- Whether 100 cattle load in 10 minutes. Nobody has tried it.
- Which AI provider, and where its servers are. Decide in Beta, with prices of that day.
