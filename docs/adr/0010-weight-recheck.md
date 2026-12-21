# 0010 - Hide a suspicious weight during re-entry

**Product interaction accepted by Gerrit on 21 December 2026.** This applies when a manual weight requires a recheck under the [farm's verification policy](0009-farm-verification.md).

## Context and decision

A misplaced decimal or swapped digits can pass the numeric check. A recorder can dismiss a yes/no prompt without looking back at the scale. On a suspicious manual entry, hide the first weight and ask the recorder to enter the scale reading again. Keep the animal identifiable throughout.

## Trade-offs and open choices

A second entry slows the line and cannot catch a misread display repeated twice. Asking for every animal would also slow ordinary readings. See the [error evidence](../research/recording-errors.md) and [worked example](../features/verification.md#when-to-read-the-scale-again). The detection rule, defaults, treatment of disagreements and implementation remain proposals. No build approval follows from this decision.
