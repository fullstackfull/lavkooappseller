# Design references

What the owner showed on 27 December 2026 as the level to reach is kept once for the three projects, beside the website and the panels:
[lavkoo, docs/design-references](https://github.com/fullstackfull/lavkoo/blob/main/docs/design-references/README.md). There are the six pictures, every link, what was learnt from each and what was left there, and the terms of every library.

Read it before drawing a new screen, a chart or a movement, then look into [the kit of this app](../design-system.md): most of what the references taught is already a part of it. The pictures are not copied here. They belong to the designers who made them, and anybody can read this repository.

## What the management app took from them

An idea was taken, never a file, a picture, a layout or a line of code. Everything in the third column is drawn for LAVKOO.

| Idea | Where it was seen | What it became here |
|---|---|---|
| A card with a corner cut out for a round button | picture 1 | `LavkooCut`, in every stage and card |
| One lit card among quiet ones | picture 1 | `LavkooLampCardWidget`, `LavkooWaitingWidget` |
| A skyline of thin bars, read by the finger, with the period before behind it | picture 2 | `LavkooSkylineWidget`, `LavkooReadingWidget` |
| A map of the hours | pictures 2 and 5 | `LavkooHeatWidget` |
| A small line inside a row | picture 2 | `LavkooSparkWidget` |
| Hatching and dots that can be told apart without colour | pictures 1 and 5 | `LavkooTexture`, `LavkooStateMark`: not travelled yet, not in the hand yet |
| A bar that floats at the foot of the screen, with a lit place for where one is | picture 4 | `LavkooNavBarWidget` |
| The figures of the day in one strip, not in four boxes | picture 6 | `LavkooFiguresWidget` |
| Figures that run to their value | Magic UI, Motion Primitives | `LavkooCountWidget` |
| A card that opens into its page | Motion, shared layout | `LavkooOpening`, `LavkooPhotoWidget(travels: …)` |
| A marker that slides to the chosen part | Motion, smooth tabs | `LavkooSegmentsWidget` |
| A row that is pushed aside to act on it | React Bits | `LavkooSwipeRowWidget`; the same act always stands on the page as a button too |
| A liquid that shows how full something is | React Bits | `LavkooVesselWidget`, `LavkooLevelsWidget`: the stock is the bottle itself |
| A clear moment when something worked | LottieFiles, order success | `LavkooStrip.ringsLink`: the two rings of the logo close into each other |
| A delivery told by a small scene | Rive, delivery options | the van, the door and the parcel of `LavkooScene` and `LavkooStrip` |

## What is shipped with the app and under which terms

| What | Terms |
|---|---|
| Tajawal, Montserrat (`assets/font`) | SIL Open Font License 1.1, shipped beside the files |
| The line icons (`assets/font/icons`), drawn from Lucide | ISC, and MIT for those that come from Feather; the text is shipped beside the font |
| `readmore`, `just_the_tooltip`, `dotted_border`, `flutter_slidable`, `chewie` | MIT |
| `shimmer`, `flutter_animate`, `flutter_switch`, `flutter_map` | BSD |
| `barcode_widget` | Apache License 2.0 |
| `syncfusion_flutter_charts`, `syncfusion_flutter_pdfviewer` | Syncfusion's own licence: free of charge only for a company that meets the conditions of its Community License (income of the company, number of developers). The owner has to say whether LAVKOO does. New charts are drawn by the kit and need none of it |

## Rules for the next reference

1. Read the licence first, and write it into the page in the project `lavkoo`. Paid work is not used without the owner's approval.
2. Take the idea and draw it with the kit. What is shipped with the app and belongs to others keeps its licence text beside it and stands in the table above.
3. A package is added only when the kit and Flutter cannot do it, and never for a movement alone.
