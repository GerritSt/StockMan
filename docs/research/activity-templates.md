---
title: How flexible should an activity be?
summary: Evidence for grouping jobs at the crush and the boundary between custom records and protected farm actions.
status: draft
share: false
updated: 2026-12-19
---

# How flexible should an activity be?

**Question.** Can a farmer reuse a familiar list, change the questions and capture several independent results for one animal without software changes?

## Evidence checked on 19 December 2026

| Source | What it establishes | What remains uncertain |
| --- | --- | --- |
| [Reported farm process](kraal-workflows.md) | Printed Excel lists support weighing and vaccination, followed by manual office entry. | Whether they occur on the same pass, how staff split the work and how results are laid out in Excel. |
| [AgriWebb live sessions](https://help.agriwebb.com/en/articles/3547935-live-session-walkthrough-iam) | Operators can select a single recording task or run several steps together. | Whether this will save time for our operators. |
| [Single templates](https://help.agriwebb.com/en/articles/9982073-live-sessions-single-templates-iam) and [multi-templates](https://help.agriwebb.com/en/articles/9978624-live-sessions-multi-templates-iam) | Editable sequences, defaults and different step sets are established product patterns. | Which controls should be visible at the crush and which belong in setup. |
| [Flutter activities](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/Pages/Activities/activities_page.dart) and [weighing coverage](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/herd/kraal_check.dart) | Six static actions have empty handlers. The calculation already models a weighing job with exceptions. | Reusing it across jobs requires separate job keys and a neutral outcome model. |

Vendor documentation describes product capabilities. We have no new interviews or speed measurements. The founder asked for easy editing and creation. Which roles should manage templates is an open design choice.

## Options and recommendation

| Approach | Gain | Cost |
| --- | --- | --- |
| Build a new screen for every task | Full control over specialised cases | Repeated navigation, validation and review work |
| Let every field and effect be user-defined | Wide flexibility | A label or missing validation could corrupt stock, history or reports |
| Reuse one session with bounded templates and typed actions | Farm-specific checks without a release, with controlled domain changes | Requires a versioned catalogue and explicit extension boundaries |

Try the third option. Put template editing outside the fast capture path. Make combined jobs optional. Ask the recorder to build a tag check, record a weight while skipping vaccination, correct a reading and reuse the order next time. Compare wrong confirmations, retyped values, total time and places where help was needed. If steps routinely involve different people or animal groups, test separate linked jobs before adding a more complex combined flow.

[Try the activity walkthrough](../features/activities.md) · [Review the extension design](../architecture/activities.md)
