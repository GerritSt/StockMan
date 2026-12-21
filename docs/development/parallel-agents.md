# Continue StockMan from any chat

Use [development](https://github.com/GerritSt/StockMan/tree/development) for live work. A pinned checkout, the deployed hub and the default branch may be older. Every chat can discover work and deliver one approved change. The shared record is Git. No permanent lead session, vendor memory or private chat log is needed.

## Check the release before choosing work

Read [release stages](../plans/release-stages.md) and run `node tools/team.mjs readiness`. Follow the phase and stop message even when a task has prior approval. DEFERRED sits outside this release. PAUSED requires a changed gate. Only Gerrit can widen scope or advance the phase. Design work proposes a finite checklist. Development delivers the approved Build tasks. Testing verifies a pinned candidate. If testing or review is due, report the version, SHA, checks and next reviewer, then stop. Keep other ideas in [future opportunities](../plans/product-experience.md#nice-to-haves).

## What to say

| Request | Behaviour |
| --- | --- |
| “Continue StockMan.” | Read the remote board. Report recent completions, busy branches, blockers and the best available task. Claim one eligible task and carry it through checks and integration. |
| “Design StockMan with me. Focus on … Design only.” | Explore alternatives, interaction details, architecture and failure cases. Publish the design and pending tasks. No feature coding. |
| “I approve these tasks for implementation. Leave them for other chats.” | Record the exact approval against the named scope, check the plan, publish it on development and stop. |
| “Implement the first approved task here.” | The design chat switches to the execution rules below and claims one task like any other session. |
| “Show me StockMan progress.” | Read the board and report. No claim. |

An agent does not gain better reasoning by being called smart. Choose a model that handles trade-offs well for design. A fresh implementation session is useful for testing whether the design actually stands alone.

**One-time setup for other tools.** Connect GerritSt/StockMan, select development and supply this instruction if the tool does not load [AGENTS.md](../../AGENTS.md) automatically.

> When I say “Continue StockMan”, read GerritSt/StockMan on current development. Follow AGENTS.md and docs/development/parallel-agents.md. Check the remote board before writing. Choose one approved unclaimed task and finish it. If none is available, identify the next design decision. Never assume permission from an old chat.

## Start every time

1. Read [handoff](../../handoff.md), [instructions](../../AGENTS.md), [vision](../product/vision.md), [first experience](../plans/product-experience.md), [vocabulary](../../CONTEXT.md), [trial stories](../product/prd.md), [decision index](../adr/README.md) and [architecture](../architecture/overview.md). Review the actual design, code and tests for your task. Decision 0008 supersedes simultaneous farm recording even though developers can work concurrently.
2. Check the Git root, origin and local changes. From the StockMan root with Node 24 run `node tools/team.mjs board`. This fetches the published development and team refs without changing the working tree. Read the latest remote handoff. Use `node tools/team.mjs brief` from a clean checkout of the intended revision for a shareable summary with pinned sources.
3. Check new work against older open records and active design branches. A task title or an old “in progress” flag cannot establish a live claim. If the same chat is already the known owner, resume its existing checkout. Another chat leaves that work alone.
4. If nothing is available, follow the release stop rule. In design, identify the next decision within the agreed goal. If every eligible item is busy, report the owners' latest checkpoints and any safe independent review. Never silently start an unapproved design, take over a quiet branch or dispatch another agent.

### What the board can see

| State | Meaning |
| --- | --- |
| DESIGN / DESIGN BRANCH | A proposal needs review or a design branch has commits outside development. |
| WAITING | Listed prerequisite task IDs are not all done on development. |
| AVAILABLE | Approved, dependencies done and no known remote branch for this task. The successful claim determines ownership. |
| BUSY / BLOCKED | A published claim, progress checkpoint or blocker exists. Check the label, time, branch and latest update. Silence is ambiguous. |
| CHECK CI | A finished candidate is on its topic. Check the actual run and development before calling it integrated. |
| Recently completed | The task reached development with a completion date. Check the task body for evidence. |

The board sees pushed work only. Agents cannot inspect unsent thoughts, uncommitted work or other platforms' private conversations. Give commits descriptive public-safe subjects. Use synthetic examples. Never include a session URL, a private ID or farm information. Keep the permanent topic branch for review.

## Design once, execute anywhere

Start on a separate `docs/design-<topic>` branch from current development. Check existing design branches first. Push the first design checkpoint early so other sessions see it. A live design discussion with Gerrit can change direction. Keep unaccepted options clearly labelled. Use a single decision writer per subject.

**Leave a design another session can implement without guessing.** Describe the farmer's starting point and end result. Walk through the exact controls, text, inputs and screen states. Compare alternatives and explain the trade-off. Define the public interfaces, identity rules, data ownership, offline behaviour, failure recovery, permissions, performance target and test examples that matter. Mark unresolved issues, excluded work and deliberate compromises. Put accepted choices in the relevant living doc and decision record. Keep drafts separate from approval.

Create one [dated task](../../site/README.md#tasks) per independently testable change. Start from the [weight confirmation](../../tasks/2026-12-21-weight-confirmation.md) and [restart/export proof](../../tasks/2026-12-21-restart-export-proof.md) examples. They share a farmer outcome and touch different files. Each needs these fields in addition to the normal header.

| Header | What to write |
| --- | --- |
| status, approval | Start with `status: todo` and `approval: pending`. After explicit build approval use `approval: approved` and add `decision: Gerrit, DATE, exact authorised scope`. Keep status todo until delivery. A design sign-off alone is insufficient. |
| branch, order | A unique lowercase `feature/team-…`, `fix/team-…` or `docs/team-…` branch. Lower positive order goes first. Do not create the branch in advance. |
| story, design | Current PRD story ID and one existing repository-relative Markdown design path under docs. |
| outcome, contract, acceptance | Observable result, interface and constraints, exact pass conditions. Include exclusions, commands and edge cases in the body. |
| depends, owns | Space-separated prerequisite task IDs or `none`. List exact write paths for implementation and tests, separated by spaces. The task itself is implicit. |

Resolve shared models and interfaces before splitting work. Two eligible tasks may never own the same file. Use dependencies where changes must be ordered. Shared architecture, decisions, instructions, indexes, build configuration and root handoff changes belong in separately reviewed work. Keep decisions and approvals traceable. Publish proposals or approved task definitions via the normal checked integration process. Do not dispatch a worker manually.

If direction changes, first mark affected plans blocked on development, record the change and communicate through the published task. An executing session must recheck before each push and integration. Preserve any existing work. For an abandoned branch, explicitly confirm the previous session has stopped, inspect its last commit, retire the old task and publish a new approved ID and branch with recovery instructions. Do not force-push, delete or automatically expire claims.

## Execute one task

1. Select the first AVAILABLE task that fits the session's capabilities. Run `node tools/team.mjs claim capture` with a short public role label instead of “capture”. Optionally append a task ID. This creates one empty claim commit on the task's remote topic branch and prints its SHA. A normal push gives one contender the branch. On rejection refresh the board. If another agent won, take another available task. If connectivity or permission is uncertain, verify the remote outcome before retrying.
2. Fetch origin and use a fresh worktree or clone at that exact claim commit. For example, substitute the printed branch in `git worktree add --no-track -b feature/team-example "$HOME/StockMan-example" origin/feature/team-example`. Keep worktrees outside the personal KB. Check `git rev-parse HEAD` against the claim. Read `node tools/team.mjs brief TASK_ID` in that checkout. Recheck the task, decision and contract before editing. Never switch another session's checkout.
3. Append `Understanding: …` to the task body before coding. Explain the farmer outcome, failure to prevent, boundaries and proof. Preserve the published task header and original body. Include your public claim label. Work only in owned files. Append `Progress: …` at meaningful checkpoints or `Blocked: …` with the exact unresolved choice. Push updates so the next chat sees them. A design gap goes back to a design conversation.
4. Commit and fetch origin. Run `node tools/team.mjs verify` on the clean worker branch before pushing. Use `git push -u origin HEAD` from that assigned branch. If the design or authorised scope changed, stop and reassess. Never merge away a conflict without understanding it.
5. Run the [relevant checks](../../CONTRIBUTING.md) for the changed behaviour. Reserve the cross-feature rehearsal for release testing or high-risk changes. Append `Evidence: …` with results, actual time if known and gaps, then `Next: …`. For the final candidate only, change status to done and add a separate `done: YYYY-MM-DD` header line. Commit and run `node tools/team.mjs ready`. Push the task branch and verify CI on that SHA. A done marker on the topic is provisional.
6. Integrate your own verified change. Fetch again. If development moved, merge it into your topic, reread affected decisions, rerun tests and ready, push and verify the new SHA. Push the checked revision with `git push origin HEAD:refs/heads/development`. A competing push can reject it. Repeat the checks on the combined result. Leave unresolved conflicts on the topic. Verify development CI and report the SHA, comparison and remaining risks. Never force-push. Do not change main, deploy, spend or open a PR without the applicable authorisation.

A worker finishes in its task. Update the shared handoff and hub only in a separate checked design or milestone change. Use the board and task evidence for everyday progress.

## Tool limits

With only a browser, read the latest development tasks, branch history and checked revisions. Without write access or support for this claim protocol, provide analysis or a scoped patch for an existing owner. Do not claim exclusive work by editing an offline copy. Git and Node 24 are sufficient for coordination. Running the feature tests needs the relevant toolchain.

Checks catch overlapping eligible writes, invalid dependencies, stale designs, unclaimed work on team branches and missing handovers. They cannot verify a human approval, enforce honesty, detect every semantic conflict or replace protected branch settings. The live hub updates separately from Git.
