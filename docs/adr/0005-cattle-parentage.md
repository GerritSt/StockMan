# 0005 - Link cattle into family trees

**Product direction agreed by Gerrit on 20 December 2026.** StockMan must link related cattle so a farmer can trace a family tree. The proposed first version below is open for review.

## Why

A farmer needs to find a cow's calves after weaning and trace an animal's ancestry after tags or groups change. The existing [calving record](https://github.com/GerritSt/StockMan/blob/7c6c3ee1f4fec6a89e6ea28868f3967ed5bb8d01/stockman/lib/src/models/calving.dart) can identify the cow that gave birth and a calf. It cannot describe both genetic parents or an animal bought with known parents and no local birth record.

## Proposed first version

Link the animal to a known dam (genetic mother) and sire (genetic father) independently, using stable animal IDs. Leave gaps visible. Follow the same links backwards to see ancestors and in reverse to list offspring. Derive grandparents and siblings instead of maintaining a separate family tree for every animal.

Keep birth records as evidence. Ask for confirmation before treating a birth cow as the genetic dam, especially for embryo transfers. Never infer a sire from a bull sharing a group. Preserve the previous link and reason when a parent is corrected.

## Consequences

Family links survive weaning, movements and replacement tags. They confer no access rights. A tree can be incomplete when ancestors are unknown or outside the viewer's permitted records. External pedigree references and disputed parentage need further review. See the [family example](../architecture/mvp-review.md#follow-a-family) and [integrity checks](../architecture/data-model.md#family-links).
