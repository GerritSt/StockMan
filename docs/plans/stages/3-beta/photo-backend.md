---
title: The photo helper's stages and backend
summary: How the AI model carries out work, the steps a photo goes through, four ways to build the backend, and the stages from a first prototype to a helper that looks things up.
status: draft
share: false
updated: 2026-12-25
---

# The photo helper's stages and backend

**Decided on 26 December 2026: it only proposes.** The AI picks and combines actions, and the farmer saves everything. Gerrit chose this over a helper that keeps photos and notes by itself. **The rest is Claude's proposal, and nothing is built.** This belongs to [the photo helper](photo-helper.md). It changes the recipes in the [plan for the kinds of photos](photo-kinds.md), which Gerrit found too much in a box.

## In his words

Gerrit, 25 December 2026, after [round 31](../../../design/mockups/2026-12-25-what-a-photo-says/README.md#result):

> Also I think we need to discuss a bit more on how this VLM will actually execute tasks etc. as currently I think we placing the results of what a photo could be to much in a box. Maybe lets determine different stages of the photo helper and talk more on the architecture and design of the actual backend on this. This can be a whole section on its own. I think for first prototype it should be able to identify medicine and also list with cattle tags and potential weights etc.

## The short version

- **Take the box off the photo and put it around the actions.** The model may understand any photo and combine actions as it sees fit. It can only choose from things StockMan can do, and it only proposes them.
- **Start with one look at the photo.** Build it so that the model can take more steps later, and switch that on where one look visibly fails.
- **First prototype:** medicine, and a list of tags with or without weights.

## How a model carries out work

**The model never touches the farm.** It gets the photo and a list of tools. A tool is one thing StockMan can do, with a name, what it is for and which values it needs. The model answers with the tool it wants and the values. StockMan's own code decides what happens with that. [Google says it plainly](https://ai.google.dev/gemini-api/docs/function-calling.md.txt): the model "doesn't execute the function itself".

It can do this in two ways:

| Way | What happens | What is known |
| --- | --- | --- |
| **One look** | Photo in, all proposals out | Cheapest and easiest to test. [One example](https://platform.claude.com/cookbook/tool-use-vision-with-tools) reads a food label like this |
| **Several steps** | The model asks for something, such as a closer look or an earlier record, gets the answer and goes on | Costs more, and helps only sometimes |

**What the newest tests say about several steps:**

- **Old printed pages:** steps were clearly better than one look in [2 of 12 comparisons](https://arxiv.org/pdf/2612.11774), both where one look failed badly. For taking out data it cost 2 to 5 times as much. The choice of model mattered more than the steps.
- **Hard tasks that need tools on a picture:** the best of 26 models got [29% right](https://aclanthology.org/2026.emnlp-main.1711/). Misreading the picture caused about a third of the failures.
- **Zooming in:** Google reports [5 to 10% better results](https://blog.google/innovation-and-ai/technology/developers-tools/agentic-vision-gemini-3-flash/) when its model may cut and enlarge a picture by itself. That is the maker's own number.

None of these used farm photos. They say where to start, not how well it will work here.

## The steps a photo goes through

| Step | What happens | Where |
| --- | --- | --- |
| **1. Take** | Checks light and sharpness, takes the place out, makes it smaller | Phone |
| **2. Read** | Writes down what stands there in the photo's own words, with where it stands. No fixed kinds | Model |
| **3. Propose** | Chooses actions for what it read. One photo can give none, one or ten | Model, in the same look |
| **4. Try** | Runs the proposals in a draft of the farm's records. Unknown tags, tags that stand twice and odd weights turn into questions | Phone |
| **5. Check** | The farmer sees the photo with the proposals below it, changes or leaves out what he wants, and saves | Farmer |
| **6. Learn** | Counts which values were changed, without the photo or the words | Phone and server |

**Step 4 is mostly there.** In the app for Ignus, `FarmBook.saveTogether` already tries several things in a draft and saves all or nothing, with the same rules as typing. The list from Excel uses it.

**What fits no action is kept in its own words** with the photo. So an unknown photo never ends in a dead end, and needs no new recipe.

### An example

A page says "Kamp 3, 20 Des. 0017 431, 0021 –, 0044 389, 0106 mank". The model proposes:

| Proposal | What StockMan does with it |
| --- | --- |
| Weights on 20 December: 0017 431 kg, 0044 389 kg | Tries them. 0044 isn't in the herd, so it asks: new, or read wrong? |
| Note on 0106: "mank" | Ready |
| Keep: "0021 –" and "Kamp 3" | Stands with the photo. Nothing is guessed |

Nobody wrote a recipe for "a page with weights, a gap and a lame cow".

## Four ways to build it

| | How free | A busy month for one farm | Main risk |
| --- | --- | --- | --- |
| **A. Fixed recipes,** the earlier plan | Only what we thought of | About R12 | Too much in a box. Every new kind is work |
| **B. One look, free choice of actions** | Any photo, and any mix of StockMan's actions | About R13 | It can choose a wrong action, so the farmer has to see where each part goes |
| **C. Several steps, with looking up** | The same, and it can check a tag, zoom in or ask one question | About R25 to R65 | Slower, harder to test, and more farm data leaves the phone |
| **D. It saves by itself** | The most | As C | A wrong number that nobody saw. A wrong tag or dose in the records can put meat with medicine in it on sale |

*Rough numbers, not measured: 20 labels and 20 pages at the [middle price](../../../research/photo-help.md#what-it-costs), $1 for R17.72. B adds 1,500 tokens for the list of actions. C is B times 2 to 5, from the test with old pages.*

**A separate reader first,** such as a service that only turns a page into text, can be put before any of them. It adds a second company that sees the photo. Leave it out unless the trial shows that the models read pages badly.

**Claude's pick: B, built in the shape of C.** The model gets StockMan's actions as tools from the first day. The server allows one step. Allowing more later is a setting and a few look-up tools, not a new backend. D is off, because Gerrit chose that it only proposes.

## The backend

```mermaid
flowchart LR
  P[Phone: photo, place taken out] --> S[One function on the server]
  S --> M[AI model]
  M --> S
  S -->|what it read and proposes| D[Phone: draft with StockMan's rules]
  D --> F[Farmer checks and saves]
  F --> R[Farm's records]
```

| Part | What it does | Why like this |
| --- | --- | --- |
| **The function on the server** | Holds the key, checks who asks, counts photos, sends the photo on, checks the form of the answer. Keeps no photo | The key never goes in the app or this repository |
| **The list of actions** | Lives on the server, with words for the model. The app says which version it knows, so an older app never gets an action it doesn't have | Better words need no new app. The app can't be used to send the model other orders |
| **The actions themselves** | One file for each in the app: which values, which checks, how it looks, what it saves. The same as [a job is one file](../../../architecture/lasting-code.md#2-a-job-is-one-file) | A new action works by typing and by photo |
| **The herd** | Stays on the phone. The model reads the page without knowing the tags or earlier weights | It can't bend a number towards what it expects. The phone then compares, as an independent check. Less leaves the farm |
| **The model** | A setting on the server | Models change every few months. The trial's photos run again before a change |
| **Limits** | Photos for each farm, steps, time and money for each photo | A loop or a stranger can't run up a bill. Supabase stops a function after [150 seconds, or 400 on the paid plan](https://supabase.com/docs/guides/functions/limits) |

**The herd stays on the phone is a change.** The plan for the kinds of photos still sent the tags along. If the trial shows many tags read almost right, sending the tags is the first thing to try.

**A strict form is not a right answer.** Companies can [force the values into the right form](https://platform.claude.com/docs/en/agents-and-tools/tool-use/strict-tool-use). A wrong weight in the right form still passes, so the draft and the farmer's check stay.

**Orders written on a page.** Words in a picture can steer a model. In [a test by Cisco](https://blogs.cisco.com/ai/reading-between-the-pixels-assessing-prompt-injection-attack-success-in-images), harmful orders in clear letters worked in about 8 to 73% of the tries, depending on the model. Here the worst result is a strange proposal that the farmer sees.

## The first prototype

**Actions the model may propose:**

| Action | From |
| --- | --- |
| **Add a medicine** with name, registration, dose and youngest age | Label |
| **Add a bottle** with batch and expiry | Label |
| **Record weights** for tags on one day | List |
| **Use these cattle** for a list without weights: open them as a session or add those that are new | List |
| **Keep with a few words** | Anything else |

**A list is a list of tags first.** Weights are one thing that can stand beside a tag, and so can a word or nothing. That covers Gerrit's "potential weights".

## The stages

| Stage | What the farmer can do | Before the next stage | Work, estimated |
| --- | --- | --- | --- |
| **0. Trial** | Nothing yet. Invented photos show which model reads well | The [marks of the trial](../../../research/photo-help.md#try-it-before-building), then [the ten mixed photos](../../../research/photo-help.md#ten-mixed-photos) that test the choice of actions | Both parts are ready to run |
| **1. First prototype** | Medicine and lists of tags with or without weights, on Gerrit's own phone. Other photos are kept | Real bottles and pages from Ignus. No wrong value left after the check, and faster than typing | 10 hours |
| **2. Mixed pages** | Notes, reminders, births, the vet's paper. He can say "that is 0071" and the proposal changes | Farmers use it, and the counts show what they still type over | 4 hours |
| **3. Looks things up** | It zooms in, checks a tag or asks one question before it proposes | Only where one look fails, and only if steps do better on the same photos | 6 hours |
| **4. Talks** | The chat helper and a photo to his vet in the same place | Not planned yet | Not estimated |

Stage 1 is 2 hours for the camera and the help page, 3 for the server and 5 for the actions, the draft and the check. It was 11 hours until 26 December, when [keeping photos and taking the place out](../../../build-log/photos.md) came into the app. Those photos are made small, 900 dots for an animal, so a page that has to be read needs a larger one for the AI. Stages 1 and later wait for the trial and Gerrit's "Build it", and stay out of Ignus's version.

## Where this meets the earlier limits

| Limit | In this design |
| --- | --- |
| **Nothing is saved before the farmer checks it** | Holds, and Gerrit chose it again on 26 December. The model can only propose |
| **The farmer types the days no slaughter** | Holds. No action has a place for it. If the model reads another number than he types, StockMan asks him to look again |
| **No disease and no treatment is named** | Holds. There is no such action. What a vet or farmer wrote is copied as their words |
| **AI is not a selling point** | Holds. It is called Show StockMan |
| **The farmer is told where photos go** | Holds up to stage 2. From stage 3 tags and earlier records can leave the phone too, so the message before the first photo has to say that |

## For Gerrit to decide

1. **Decided: the helper never saves by itself.** "It only proposes", 26 December 2026.
2. **Open, and only needed for stage 3: may tags and earlier records go to the AI company?** Not needed for the first prototype.

Back to [the photo helper](photo-helper.md).
