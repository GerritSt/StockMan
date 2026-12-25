# Working on StockMan

## Continue StockMan

Read [handoff.md](handoff.md) first. Check the Git root, branch and local edits. Use current [development](https://github.com/GerritSt/StockMan/tree/development), even when the default branch, hub or local pin is older. Preserve other sessions' work. Read the [cross-platform guide](docs/development/parallel-agents.md) before any claim.

**Release stop rule first.** Read [release stages](docs/plans/release-stages.md) and run `node tools/team.mjs readiness` against current development. The [release record](docs/plans/release.json) controls scope. DESIGN means no coding: settle the screens, the [code design](docs/development/code-design-template.md) and the task plan. READY FOR GATE 1 means show Gerrit all three for one “Build it”. BUILD permits listed tasks, built to the code design. READY FOR TEST means stop building. A chat that built none of the release may start testing. TEST means verify the pinned build only, then compare the code with the code design. BLOCKED means report the failure and limit any repair to that check. READY FOR REVIEW means stop for Gerrit and Ignus. Never expand the milestone or start the next one automatically. Keep useful ideas in the future list.

**Start independently.** Run `node tools/team.mjs board` and report what was completed, claimed, blocked and available. Check [vision](docs/product/vision.md), [first experience](docs/plans/product-experience.md), [vocabulary](CONTEXT.md), [stories](docs/product/prd.md), [decisions](docs/adr/README.md), [architecture](docs/architecture/overview.md) and relevant code. No private KB or prior chat is required.

- **“Continue StockMan”** means take the highest-priority eligible task you can complete. Claim one using `node tools/team.mjs claim worker`. Use the returned remote branch in an isolated checkout. If another session wins, refresh and choose the next eligible task. If nothing is available, follow the release stop rule and report the next decision or handoff. Do not infer approval from a task title or a previous chat.
- **Design with Gerrit** means read his [design rules](docs/design/rules.md) first, save every set of versions he tries in [design rounds](docs/design/mockups/README.md), compare alternatives, decide the farmer experience, the code design and interface contracts with him, then cut the tasks. “Design only” stops there. One explicit “Build it” covers all of it. Record his words and the approved commit in the release record. The designer may execute when asked, through the same claim process, and then leaves the release test to another chat.
- **Status only** means show the board without claiming. Without Git write access, review or prepare a patch for an existing owner. Never imply visibility into another chat's private or unpushed state.

**Before coding**, append Understanding to your task body in your own words. State the farm outcome, failure to prevent, excluded work and acceptance test. Change only owned files. Push meaningful checkpoints with Progress or Blocked. Finish with Evidence and Next. Fetch and run `node tools/team.mjs verify` before checkpoint pushes and `node tools/team.mjs ready` for a completed candidate. Follow the guide to test and integrate your own revision. Keep shared files out of worker diffs. Stop on a changed scope or contract, or when the work does not fit the code design.

## Scope and decisions

- Gerrit owns approvals. The product was shaped once. Each release then runs Design → Build → Test → Review with his yes at Gate 1 and Gate 2. Keep proposals marked draft until he agrees. Promotion and deployment need a separate yes. An estimate or idea does not grant approval.
- In Shape, test assumptions against the farmer's real job. Keep the preview stable while Ignus reviews. Describe conflicts and the smallest decision needed. Do not turn an example into a feature commitment.
- Business history and private answers live in Gerrit's private KB at `projects/stockman/stockman.md`. Its process is `agent/factory.md`. Public contributors can work from these repository docs. Never copy private notes, personal emails, pricing, keys, tokens, real farm records or database dumps into Git, PRs, logs or tests.

## Design, milestone and standalone maintenance changes

1. Check `git status -sb` and the target branch. Preserve other people's edits. Follow the [branch rules](docs/plans/release-stages.md#branches). Start a focused `design/<topic>`, `docs/<topic>`, `feature/<topic>` or `fix/<topic>` branch from current `development`, with a plain name, never the name of a chat session. The older `dev` branch holds separate historical work. Avoid unrelated formatting or generated output.
2. Record one task in `tasks/YYYY-MM-DD-<slug>.md`. Follow [the task format](site/README.md#tasks) and use the [team fields](docs/development/parallel-agents.md) when designing independently claimable tasks. Record an estimate before starting, scope, owner, acceptance evidence and dependencies. Keep it in progress while work is partial. No task is done without its real time: `actual` in hours, start to finish, measured by the session that did the work, with `time: measured` or `time: estimated`. The estimate never stands in for it and never changes. Gerrit's own time goes in `review`. Only he confirms.
3. Trace the screen, model, service and tests. Add focused regression coverage. Save the full suite and device rehearsal for a release or a high-risk change. For farm data test farm boundaries, offline interruption and replay as relevant. Record untested paths. Never infer deployed policies from the client.
4. Update the relevant living docs and [decision index](docs/adr/README.md) when warranted. Update task state and `site/public/hub.json` together when a milestone moves. Keep `share: true` to partner-facing docs. Run the relevant checks.
5. For shared design and milestone changes, rewrite the handoff last with branch, evidence, limitations and the next decision. Parallel implementation sessions use their own task instead. Commit and push to the topic branch. Verify the branch checks. Merge designs, plans and documents into `development` straight away. Merge app code there only on Gerrit's yes. Then delete the branch. Give Gerrit the branch, commit, comparison and test results. Open a pull request only if he asks. Promote to `main` only on his explicit approval for that revision after verifying the diff and checks. Preserve history and never force-push. Never deploy to production, spend money or contact people on the project.

## Research

Save relevant research in [docs/research](docs/research/README.md) as part of the work. Maintain one living file per topic. Record dates, sources, evidence, assumptions, practical consequences and open tests. Link from the index and the affected feature, design or decision. Keep private material in the private KB.

## Hub ownership

Read [site/README.md](site/README.md) before touching the hub. Only hub.json, theme.css, forms, wrangler.jsonc and the site README are project-owned. Core changes start in the KB project-hub template. Never hand-edit generated task or document files. Run the hub tests before pushing and check the test count. Keep farmer auth and hub Access separate.
