---
title: "The app's icon with a little depth"
summary: Five ways to give the bull more depth, the quiet mix that Gerrit asked for, and the two icons that came out of it beside each other.
status: agreed
share: false
updated: 2026-12-27
---

# The app's icon with a little depth

## The two beside each other

![The whole bull raised, which is in the app, beside the one with only the horns raised](two-versions.png)

**Left is in the app since 27 December 2026. Right was in Ignus's version for one night,** from 26 to 27 December, and never in an app file. Gerrit chose the left one, "but keep the current one somewhere to easily show these two next to each other in the future". That is this page.

| | Whole bull raised | Horns raised |
| --- | --- | --- |
| Shadow | Of the whole bull, soft and wide, on the green | Of the horns, on the head |
| Drawing | [whole-bull-raised.svg](whole-bull-raised.svg) | [horns-raised.svg](horns-raised.svg) |
| Code | [39c8aa7](https://github.com/GerritSt/StockMan/commit/39c8aa7), test copy `mvp.13` | [0ed59c2](https://github.com/GerritSt/StockMan/commit/0ed59c2). Its `icon_bull.xml` and `stockman.svg` bring it back |

Both have the same shape, colours, soft light and faint long shadow.

## How it came about

![The plain bull beside the icon with the horns raised, big, as big as on a phone, and smaller](icon.png)

**The job.** Gerrit liked the [plain bull](../2026-12-26-app-icon/README.md), "clean simple and professional looking", but found on 26 December 2026 that it "feels to lack a bit of depth or some simple icon tricks that could level it up".

**The first icon was the same bull, with three quiet changes:**

| What | How |
| --- | --- |
| Soft light | The green is a little lighter at the top left and darker at the lower right |
| Horns in front | They drop a soft shadow on the head |
| Long shadow | A faint one falls to the lower right, and gets fainter |

The horns and the face have one colour. In the colours of the wallpaper on Android 13, and on Android 6 and 7, the icon stays the plain bull. Android 6 can't draw the light, and in one colour there is no light to show.

The drawings have only shapes and gradients, no picture, so it is sharp at every size.

## Five ways first

![The plain bull, soft light, fold, horns in front, long shadow and real horn](five.png)

He asked for all but the fold together: "Mix a bit of option 1, 3, 4, 5. Nothing is to prominent but it is seen enough to notice it subconsciously".

## Then the mix, at two strengths

![The plain bull, the quiet mix, and one a little clearer](mix.png)

**Result: "Maybe quiet, but keep the horns the same color as the face".** So the warm horns of the fifth way went out, and the rest stayed at the quiet strength.

## Then the whole bull raised

![The icon of that night, without the shadow on the head, with the whole bull raised, and raised higher](raised.png)

On 27 December he asked: "Show me the current icon without the shadow on the head of the elevated horns,how would it look if the entire head and horn is elevated". He picked the second, the whole bull raised.

## Tried on Android

This picture shows the icon with the horns raised. The whole bull raised was seen in the signed file of [mvp.13](../../../releases/v1.0.0-mvp.13.md).

![The icon among the other apps on Android 13, and while StockMan opens](on-android-13.png)

On Android 13, 8 and 7, each on a phone in the computer, the phone drew the icon itself and the app opened without a crash. Android 13 and 8 showed the light and the shadows, also small. Android 7 showed the plain bull, as meant. Not seen on a real phone yet.

`mvp.12` still has the plain bull.
