# Working on StockMan in parallel

**One product, one coordinator per batch, one owner per change.** Anyone can coordinate, including a different AI platform next time. Use the repository as the shared record. Each worker gets an isolated checkout and a dated task. A chat transcript, a vendor memory or access to a private knowledge base is unnecessary.

## Start from any tool

Paste this into a fresh agent session. Substitute the actual task ID, branch and commit. For a browser-only agent, supply links pinned to that commit or attach the named files and the generated brief. Give it only material safe to share from this public repository.

> Work on GerritSt/StockMan as the worker for TASK_ID on BRANCH starting at COMMIT. Read handoff.md, AGENTS.md and docs/development/parallel-agents.md. Read the sources below at that revision. Explain the farmer's goal in your own words, how your change contributes, the failure you must prevent, what you will leave untouched and what will prove success. Record this in your task before editing code. Check your assignment against current development. Work only on your files. Return a tested revision or a scoped patch with evidence, gaps and next step. Leave integration to the coordinator. If the inputs or authority are missing, identify exactly what is missing.

**If there is no assignment**, read and propose a split. Do not infer one from a task marked in progress, a familiar filename or an earlier chat. An agent that cannot read Git may provide analysis or a patch against supplied files. The coordinator revalidates and applies it in the assigned checkout. Never claim to have run checks on a platform that cannot run them.

## Share the goal

| Read in every session | What it answers |
| --- | --- |
| [Handoff](../../handoff.md) and [working rules](../../AGENTS.md) | What is the next action and what is authorised? |
| [Vision](../product/vision.md) and [product experience](../plans/product-experience.md) | Who benefits? What is the next demonstration? What stays out of this milestone? |
| [Vocabulary](../../CONTEXT.md), [trial stories](../product/prd.md) and [decisions](../adr/README.md) | Which terms, acceptance example and latest accepted constraints govern this task? Read the relevant decisions in full. |
| [Architecture](../architecture/overview.md), affected feature, implementation and tests | What works today, which parts are proposals and which interfaces must stay stable? |
| [Task](../../tasks/) on development and current worker branch | Which files, dependencies, tests and remaining questions are yours? |

Gerrit decides product scope and releases. Keep accepted decisions and directions distinct from drafts, estimates and observed behaviour. For example, decision 0008 supersedes concurrent **farm recording** in 0006. Parallel developers still build for one recorder per session. If sources conflict, surface the exact conflict to the coordinator. Continue independent work only. The coordinator records a decision at its source, updates affected references, publishes the revision and asks affected workers to explain what changed before resuming.

From the repository root, with Node 24, run `node tools/team.mjs brief` for a portable Markdown summary, or append a task ID to include its story and assignment. It reads the current checkout, including local changes. Generate the shared copy from a clean, fetched development revision. Send the commit and brief together. Discard the copy when the sources change. The source files above are the fallback on any platform.

## Coordinator · publish the split before work begins

1. Check current development, topic branches, open tasks and uncommitted work. Establish one authorised milestone and the end-to-end test. Confirm owners of existing work before reassigning it. Existing single-agent tasks have no automatic file reservation.
2. Separate work by stable interfaces. If two tasks change one model, schema, dependency, route, fixture or screen, settle the contract first or put both changes with one owner. Specify inputs, outputs, error semantics and tests. Keep a dependent task at **todo** until its prerequisite is integrated and marked **done**.
3. Create a normal [task file](../../site/README.md#tasks) for each approved worker in a coordination topic branch. Include the fields below. Use distinct public-safe worker labels, never access tokens or private conversation IDs. Check with `node tools/check-project.mjs`. Integrate the checked assignments into development once. Distribute the exact commit, assigned branch and task ID. Re-fetch after a rejected push and recheck ownership before dispatch.
4. Only a published **in_progress** team task is writable. **blocked** retains its files. Pause, transfer or close an assignment on development after checking the last pushed checkpoint and outstanding patches. Notify the previous owner. Reassignment needs a fresh brief. Never take over solely because time passed.

### Task example · illustrative only

Save as `tasks/2026-12-21-weight-confirmation.md` only if actually assigned, adjusting date, approval source and estimate. The task file itself belongs to its worker automatically. List other files exactly, space-separated from the repository root. No globs or directory claims. Use a unique branch starting with `feature/team-`, `fix/team-` or `docs/team-`. Use a current PRD story ID and space-separated task IDs without extensions for dependencies.

```markdown
---
title: Show the animal and exact weight before confirming
status: in_progress
phase: Build
who: Capture worker
estimate: 3
created: 2026-12-21
from: Local Activities milestone
branch: feature/team-weight-confirmation
story: P2
outcome: A recorder can confirm 348.5 kg for 0017 without vaccinating it.
contract: Use the existing ActivityBook.record call and field meanings. No journal or schema change.
depends: none
owns: stockman/lib/src/features/activities/session_view.dart stockman/test/weight_confirmation_test.dart
---

Exercise 17 and 0017, decimal input, a rapid tap and a failed save. Keep vaccination outstanding.
```

The coordinator owns headers, shared product and architecture documents, ADRs, indexes, dependency and workflow changes, hub and root handoff. Keep milestone and hub changes together. Use regular coordinator tasks for changes to shared contracts. The team fields above are for parallel work against a trial story. Solo work retains the existing process.

## Worker · isolate and explain

Use a separate clone on another platform or one Git worktree per local worker. Keep worktrees outside the KB and the original checkout. Run these examples from the StockMan repository in PowerShell or a POSIX shell. Check that the path and branch are free first.

```sh
git fetch origin
git worktree list
git worktree add --no-track -b feature/team-weight-confirmation "$HOME/StockMan-weight" origin/development
cd "$HOME/StockMan-weight"
git rev-parse HEAD
node tools/team.mjs brief 2026-12-21-weight-confirmation
```

Check the printed SHA against dispatch. If an assigned branch exists, resume that branch in its own checkout. Never reset or clean another worker's files. Use the [setup and test commands](../../CONTRIBUTING.md) per checkout. Use synthetic data, independent temporary databases and distinct ports. Reserve a shared physical device for one tester at a time. Never copy a live environment into a worker checkout.

Append these lines to the **body** of the issued task, preserving its original text and header. Write the first line before coding, then checkpoint progress in the branch. Give an actual response, with a result someone else can reproduce.

```text
Understanding: The farmer needs ... My story covers ... I must prevent ... I will leave ... unchanged. I will prove this by ...
Evidence: Commands and outcomes, example observed, checks not run, remaining risks and any contract questions.
Next: First remaining step or ready for integration. Include any time spent and unconfirmed assumptions.
```

Commit only assigned files. Fetch origin and run `node tools/team.mjs verify` on the committed checkout. Push explicitly with `git push -u origin HEAD`. When complete run `node tools/team.mjs ready`. Send the exact SHA, task ID, evidence and next step. A worker leaves status in progress for review. On a blocker, record it and send the coordinator the contract change needed. Do not widen the header yourself.

## Coordinator · integrate one result at a time

- Fetch, confirm the published assignment and review the worker's explanation against the story. Check the exact SHA, its diff, focused tests and CI. Run `ready` on the worker branch against current development. A stale goal, changed contract or overlapping edit requires a fresh brief and reconciliation. Merge development into the topic without rewriting published history, then recheck the new SHA. Review reads and cross-file effects manually.
- Combine passing changes on a separate integration topic from current development. Rehearse the full [next demo](../plans/product-experience.md) across seams, including wrong-tag prevention, separate jobs, interrupted save and checked export. Run the [applicable checks](../../CONTRIBUTING.md). If the combined result fails, leave it on the topic and isolate the failing change.
- Record the reviewed worker SHA, test evidence, estimates and actuals, unresolved gaps and next decision. Close only accepted tasks with status **done** and a completion date. Update shared sources and the hub for milestone changes. Write the root handoff last. Push the checked integration topic, verify CI and fast-forward development only from the expected base. Recheck if development moved. Report the combined SHA and comparison with main. No PR, promotion, deployment or store submission without the required instruction.

## First split to consider

| Owner | Independent change | Boundary and proof |
| --- | --- | --- |
| Capture worker · P2 | Session screen and a dedicated widget test | Show tag and kg. Preserve the record API. A weight does not confirm treatment. |
| Export worker · P7 | Workbook writer and export test | Preserve text IDs, numeric kg and unresolved vaccination. No change to capture or the journal. |
| Coordinator · P5 | Reconciliation review, shared fixtures and handoff | Check that the operator sees the same incomplete job after restart and in the workbook. Resolve any shared model change before dispatch. |

This example grants no new build approval. Start small. Compare time saved with coordination, rework and failed integrations before adding workers.

## What the checks establish

Project checks validate team headers, unique branches, active file claims, reserved files and completed dependencies. Worker pushes on the team branch convention also run `verify`. It compares the committed diff and issued header with the fetched development branch and requires an understanding line. `ready` additionally requires evidence and next steps. Use a full Git history and an up-to-date origin/development ref.

These are coordination checks. They cannot prove understanding, lock an unpublished checkout, verify a person's identity, detect every semantic conflict or enforce branch protection. A worker on an ordinary branch bypasses worker-specific CI. The coordinator must check the branch, reviewed diff and actual behaviour. The hub reflects its deployed revision. Use Git for current assignments.
