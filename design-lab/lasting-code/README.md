# Trial: a farm core that lasts

Not app code. It tries the choices in [code that lasts](../../docs/architecture/lasting-code.md) with invented cattle.

- `farm.dart` keeps records and works out the farm. It knows no job by name.
- `jobs.dart` describes the [17 common jobs](../../docs/design/common-activities.md) in one shape.
- `check.dart` tries them. Run `dart run check.dart` with Dart 3.8. It takes a few seconds.

**What it showed on 24 December 2026**

| Tried | Result |
| --- | --- |
| Save all 17 jobs and read them back | One piece of code does it. The jobs are 46 lines together. |
| Add two jobs that did not exist | One entry each. The core did not change. |
| An older app receives those jobs from a newer phone | It keeps them, and the herd and the slaughter dates are still right. It says that it can't show the details. |
| A weight saved in an older shape | Read in today's shape. The saved line stays as it was. |
| 2,000 stories of 25 random steps on two phones, also senseless ones | No crash. Reading everything again gives the same farm. |
| 100,000 records | Read in about half a second on this computer. A phone is slower. |

**What it does not show.** Screens, a real phone, the online service, or every question when two phones disagree. It asks only when both changed the same thing. An animal sold on one phone and moved to another group on the other needs a rule of its own.
