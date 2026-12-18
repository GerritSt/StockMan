---
title: Prove offline weighing with Supabase and PowerSync
status: in_progress
phase: Design
who: Codex, reviewed by Gerrit
estimate: 12
created: 2026-12-18
from: StockMan proof of concept discussion
---

Exercise an isolated Flutter client against disposable Supabase and PowerSync services with invented data. Keep the product app, production services, preview and release process unchanged. Depends on the proposed farm access and offline model on the foundations branch.

Acceptance requires evidence of a restart, 50 observations delivered twice, a second authorised reader, denied farm access, removal of access and measured storage and traffic. Compare synthetic scale points with free plan quotas. Record which checks still need devices and hosted accounts. This experiment leaves provider selection open.

The [disposable lab](https://github.com/GerritSt/StockMan/actions/runs/50253482521) and [temporary app build](https://github.com/GerritSt/StockMan/actions/runs/50253187884) passed. See [measurements and limitations](../docs/architecture/sync.md). Keep the trial open for two physical devices, power loss, offline expiry and hosted service usage. The [Linux abrupt-stop check](https://github.com/GerritSt/StockMan/actions/runs/50295695888) recovered exactly 20 committed weights and queue entries and then accepted the interrupted 21st weight once. Keep private plan comparisons in the project knowledge base.
