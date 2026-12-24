---
title: Change the group and add a breed on the animal card
status: done
phase: Build
who: Claude
estimate: 1
actual: 0.3
created: 2026-12-24
done: 2026-12-24
from: The design that Gerrit approved shows both on the card, and no building task had them
---

The card of an animal gets **Change group** and, while nobody knows the breed, **Add**. Both are in the [approved design](../docs/design/mockups/2026-12-24-fourth-review/README.md). Only someone who may change the herd sees them. **New tag** stays out, because the design for Ignus leaves it for later.

Evidence: `flutter analyze` is clean and all tests pass, 476 with one skipped because it needs a local service. 8 of them are in test/screens/herd/change_group_test.dart: as farmer and as worker, with a full phone, and at 320 pixels with letters 1.3 times as large. Seven faults put in one at a time were all noticed. The [build log](../docs/build-log/herd-and-animal.md) has pictures beside the design. Not tried: a phone.

Also repaired: the card of an animal that was taken out of its group did not open.
