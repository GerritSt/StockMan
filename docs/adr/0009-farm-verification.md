# 0009 - One verification setting per activity on each farm

**Product scope accepted by Gerrit on 21 December 2026.** The names of the levels, checks, timing and implementation are proposed in [Verification at the crush](../features/verification.md).

## Context

An incorrect batch can affect a whole list. A mistyped weight can affect one animal. A single rule for every job makes it hard to protect the first without slowing the second. The [current phone workflow](../research/recording-errors.md) checks inputs but lacks configurable verification.

## Decision

StockMan provides a default for each activity. The farm owner can change that activity's verification level for the farm. Everyone recording it follows the same rule, including the owner. Different activities in one session can use different levels. A change to one farm leaves other farms alone.

## Alternatives and consequences

A single global level would remove the owner's choice by activity. Settings by user would require exceptions, precedence and review when staff change. Defer them as a [nice-to-have](../plans/nice-to-haves.md). This is separate from [one active recorder per session](0008-single-recorder.md).

The design must distinguish authority to change settings from permission to record or ownership of cattle. Review how a change reaches a disconnected phone before implementation. No approval for a specific verification method, database change or release follows from this decision.
