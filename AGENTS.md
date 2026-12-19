# Working on StockMan

Read [handoff.md](handoff.md) first. Then read [CONTEXT.md](CONTEXT.md), the [vision](docs/product/vision.md), [architecture](docs/architecture/overview.md), the relevant task and its linked files. Verify the checked-out branch and code before trusting a summary. [CONTRIBUTING.md](CONTRIBUTING.md) holds the exact commands.

## Scope and decisions

- Gerrit owns stage changes. Shape → Spec → Build → Review. Keep proposals marked draft until he agrees. Spec and Build require agreed vision and architecture plus permission for the next stage. An estimate or idea does not grant approval.
- In Shape, test assumptions against the farmer's real job. Keep the preview stable while Ignus reviews. Describe conflicts and the smallest decision needed. Do not turn an example into a feature commitment.
- Business history and private answers live in Gerrit's private KB at `projects/stockman/stockman.md`. Its process is `agent/factory.md`. Public contributors can work from these repository docs. Never copy private notes, personal emails, pricing, keys, tokens, real farm records or database dumps into Git, PRs, logs or tests.

## One reviewable change

1. Check `git status -sb` and the target branch. Preserve other people's edits. Start a focused `feature/<topic>`, `fix/<topic>` or `docs/<topic>` branch from current `development`. The older `dev` branch holds separate historical work. Avoid unrelated formatting or generated output.
2. Claim one task in `tasks/YYYY-MM-DD-<slug>.md`. Follow [the task format](site/README.md#tasks). Record an estimate before starting, scope, owner, acceptance evidence and dependencies. Keep it in progress while work is partial. Record actual hours when known. Only Gerrit confirms them.
3. Trace the screen, model, service and tests. Add regression coverage. For farm data test farm boundaries, offline interruption and replay as relevant. Record untested paths. Never infer deployed policies from the client.
4. Update the relevant living docs and [decision index](docs/adr/README.md) when warranted. Update task state and `site/public/hub.json` together when a milestone moves. Keep `share: true` to partner-facing docs. Run the relevant checks.
5. Rewrite the handoff last with branch, evidence, limitations and the next decision. Commit and push to the topic branch. Verify the branch checks and integrate passing work into `development`. Give Gerrit the branch, commit, comparison and test results. Open a pull request only if he asks. Promote to `main` only on his explicit approval for that revision after verifying the diff and checks. Preserve history and never force-push. Never deploy to production, spend money or contact people on the project.

## Research

Save relevant research in [docs/research](docs/research/README.md) as part of the work. Maintain one living file per topic. Record dates, sources, evidence, assumptions, practical consequences and open tests. Link from the index and the affected feature, design or decision. Keep private material in the private KB.

## Hub ownership

Read [site/README.md](site/README.md) before touching the hub. Only hub.json, theme.css, forms, wrangler.jsonc and the site README are project-owned. Core changes start in the KB project-hub template. Never hand-edit generated task or document files. Run the hub tests before pushing and check the test count. Keep farmer auth and hub Access separate.
