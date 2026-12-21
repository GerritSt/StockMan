# Code design: [release]

<!-- Copy to docs/plans/[release]-code-design.md. One or two pages. Write what a builder must follow, not everything you know. Link the architecture overview and decision records instead of repeating them. A section that does not change says "No change" and why. Delete these comments. -->

## Goal

<!-- What the code must do well for this release, with numbers: records handled, response time, offline time, who may see what. Tie each number to a release check. -->

## Structure

<!-- The modules or folders this release touches, one responsibility each, and which may depend on which. Start from what exists: what is reused, changed, merged or removed. Draw it if more than three parts connect. Name the simplest alternative and why it was not enough. -->

## Interfaces

<!-- The functions, endpoints, events or files that one task offers another: names, inputs, outputs, errors. Exact enough for two builders to work in parallel. -->

## Data

<!-- What is stored, where, and which copy is the truth. Schema changes, migration and rollback, existing data. Name exact manifest, schema and migration paths a task may change, and each new dependency with its reason. -->

## Efficiency

<!-- The paths that run often or on the most data. The limit for each, how it is kept (index, batch, cache, page) and how it is measured. -->

## Reliability

<!-- What happens on a lost connection, a repeat, a crash halfway, bad input or a denied user. What is retried and what makes a retry safe. Which behaviour each level of test proves. -->

## Gaps

<!-- What the agreed design needs that the code does not do yet. -->

| Gap | Task | Check |
| --- | --- | --- |
