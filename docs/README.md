# StockMan living documents

[Resume work](../handoff.md) for the current task and next step. Use this index when a question needs more context or an answer needs a permanent home.

| Question | Where to read and update |
| --- | --- |
| How do different agents work together? | [Parallel work](development/parallel-agents.md) covers the shared goal, portable briefing, ownership, changes of direction and integration. [Working instructions](../AGENTS.md) apply across platforms. |
| Whose problem are we solving? | [Vision](product/vision.md), [field walkthrough](product/field-decisions.md) and [vocabulary](../CONTEXT.md). Keep the farmer's job and examples here. |
| What has Gerrit agreed? | [Decision records](adr/README.md). Distinguish an accepted direction from proposed implementation. Supersede an accepted record with a linked decision if it changes. |
| What needs a decision? | [MVP review](architecture/mvp-review.md). Work through one scenario at a time. When settled, link the outcome and update the affected designs. |
| How should it work? | Start with [how StockMan is built and what it keeps](architecture/farm-record.md), a proposal. [Application](architecture/overview.md) and [activities](architecture/activities.md) describe the workflow. [Data model](architecture/data-model.md), [access](architecture/access.md) and [transition](architecture/transition.md) describe storage, permissions and migration. Check each document's status. |
| How does a farm's own data get in? | [Loading, AI and the phases](architecture/farm-data-loading.md), a proposal, and [where farmers keep it](research/onboarding-farm-data.md) |
| How do we prevent recording errors? | [Verification at the crush](features/verification.md) ranks methods by farmer value and development effort. [Decision 0009](adr/0009-farm-verification.md) sets the scope. |
| How many hours did the work take? | [How the hours were estimated](development/project-hours.md) has the method and the first estimate of every task. |
| What can I try? | [Flutter Activities](features/activity-mvp.md) and [phone setup](development/phone.md). Keep the [browser exercise](features/activities.md) and [sync lab results](architecture/sync.md) separate from product behaviour. |
| How do testers get the app? | [App files for testers](development/tester-files.md) for Gerrit, and the page for the tester in [English](testers/try-stockman.md) and [Afrikaans](testers/toets-stockman.md) |
| What evidence supports it? | [Research by topic](research/README.md). Add sources, dates, uncertainties and what changed. Keep private records in the private KB. |
| How should Alpha feel? | [Contextual Home, recording flow and expected results](design/brief.md) · [Open the local HTML study](design/mockups/alpha-session.html) |
| How could the other farm jobs work? | [Common farm jobs](design/common-activities.md), a draft with a [study to try](design/mockups/common-activities.html) |
| What should StockMan look like next? | [The StockMan design](design/mockups/stockman-design/README.md), its stage and how the whole app takes it over |
| What does Gerrit like, and what has he tried? | [Design rules](design/rules.md) for every screen · [Design rounds](design/mockups/README.md) with each version, his picks and the reasons |
| How does it get to the app stores? | [The path](plans/stages/2-field-mvp/mvp-to-stores.md) with the founders' steps, the [evidence](research/store-readiness.md), and drafts of the [privacy policy](store/privacy-policy.md), the [answers about data](store/privacy-answers.md) and the [store texts](store/store-listing.md) |
| What is each stage for? | [Stages side by side](plans/stages/README.md), with a folder for Alpha, field MVP, Beta and production. Each defines the audience, scope, activities and testing. |
| What is in scope? | [Product experience](plans/product-experience.md) for current capabilities, MVP, production and nice-to-haves. [Roadmap](plans/roadmap.md) for stage outcomes and exit decisions, [release procedure](plans/release-stages.md) for phases and testing and [tasks](../tasks/) for evidence. |

Keep each answer in one place and link to it. Check current behaviour against code and tests. If evidence conflicts with the design, record the gap. A working prototype does not establish approval or deployment. See [how to resume and finish work](../AGENTS.md).
