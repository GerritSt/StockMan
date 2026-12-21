# Working on StockMan

## Start every session on any platform

Read [handoff.md](handoff.md) and the [parallel work guide](docs/development/parallel-agents.md) first. Fetch current development. Follow the same [vision](docs/product/vision.md), [first experience](docs/plans/product-experience.md), [vocabulary](CONTEXT.md), [trial stories](docs/product/prd.md), [accepted decisions](docs/adr/README.md) and [architecture](docs/architecture/overview.md) across tools. Those sources live here. A private KB or previous chat is unnecessary.

**Explain before editing.** State the farmer's outcome, what this task contributes, one failure to prevent, what remains out of scope and how to prove it. Check those statements against the task, current decisions and actual code. If the sources disagree, isolate the uncertainty and raise it with the coordinator. A draft or past agent's plan cannot expand authorisation.

**Parallel workers** follow their published assignment on development. Run `node tools/team.mjs brief TASK_ID` or read the linked sources manually. Use a separate checkout and assigned branch. Append Understanding, Evidence and Next to your task body. Change only assigned files. Push checkpoints and run `node tools/team.mjs ready` for handover. Leave integration and shared documents to the coordinator. No assignment means no parallel edits.

**Coordinator or solo session** follows the process below. One coordinator publishes assignments, reviews each worker's understanding and verifies the combined result. Never run concurrent agents in the same working directory.

## When Gerrit says "Continue StockMan"

1. Read [handoff.md](handoff.md) first. Check the working tree, branch and latest [development handoff](https://github.com/GerritSt/StockMan/blob/development/handoff.md). A pinned checkout or the older `dev` branch can be behind. Preserve active topic work and reconcile differences before editing.
2. Follow the active task and its next action. Check [vocabulary](CONTEXT.md), [vision](docs/product/vision.md), [architecture](docs/architecture/overview.md), relevant decisions and actual code. Use the [document index](docs/README.md) for detail and [CONTRIBUTING.md](CONTRIBUTING.md) for commands. If Gerrit names a different priority, follow it.
3. Continue from the first unfinished step without asking for a recap. If a decision is pending, give a concrete farm example and your recommendation, then ask only what changes the design. Keep approvals scoped to what was agreed.

Record decisions and progress in the relevant document and task as they happen, including discussion-only sessions. Update the handoff last at each stopping point. Replace stale next steps with one actionable starting point, link the evidence and flag outstanding checks. Only the coordinator or solo agent writes the root handoff. Workers finish with their own task note.

## Scope and decisions

- Gerrit owns stage changes. Shape → Spec → Build → Review. Keep proposals marked draft until he agrees. Spec and Build require agreed vision and architecture plus permission for the next stage. An estimate or idea does not grant approval.
- In Shape, test assumptions against the farmer's real job. Keep the preview stable while Ignus reviews. Describe conflicts and the smallest decision needed. Do not turn an example into a feature commitment.
- Business history and private answers live in Gerrit's private KB at `projects/stockman/stockman.md`. Its process is `agent/factory.md`. Public contributors can work from these repository docs. Never copy private notes, personal emails, pricing, keys, tokens, real farm records or database dumps into Git, PRs, logs or tests.

## One reviewable change for the coordinator or solo session

1. Check `git status -sb` and the target branch. Preserve other people's edits. Start a focused `feature/<topic>`, `fix/<topic>` or `docs/<topic>` branch from current `development`. The older `dev` branch holds separate historical work. Avoid unrelated formatting or generated output.
2. Claim one task in `tasks/YYYY-MM-DD-<slug>.md`. Follow [the task format](site/README.md#tasks) and [additional fields for parallel assignments](docs/development/parallel-agents.md). Record an estimate before starting, scope, owner, acceptance evidence and dependencies. Keep it in progress while work is partial. Record actual hours when known. Only Gerrit confirms them.
3. Trace the screen, model, service and tests. Add regression coverage. For farm data test farm boundaries, offline interruption and replay as relevant. Record untested paths. Never infer deployed policies from the client.
4. Update the relevant living docs and [decision index](docs/adr/README.md) when warranted. Update task state and `site/public/hub.json` together when a milestone moves. Keep `share: true` to partner-facing docs. Run the relevant checks.
5. Rewrite the handoff last with branch, evidence, limitations and the next decision. Commit and push to the topic branch. Verify the branch checks and integrate passing work into `development`. Give Gerrit the branch, commit, comparison and test results. Open a pull request only if he asks. Promote to `main` only on his explicit approval for that revision after verifying the diff and checks. Preserve history and never force-push. Never deploy to production, spend money or contact people on the project.

## Research

Save relevant research in [docs/research](docs/research/README.md) as part of the work. Maintain one living file per topic. Record dates, sources, evidence, assumptions, practical consequences and open tests. Link from the index and the affected feature, design or decision. Keep private material in the private KB.

## Hub ownership

Read [site/README.md](site/README.md) before touching the hub. Only hub.json, theme.css, forms, wrangler.jsonc and the site README are project-owned. Core changes start in the KB project-hub template. Never hand-edit generated task or document files. Run the hub tests before pushing and check the test count. Keep farmer auth and hub Access separate.
