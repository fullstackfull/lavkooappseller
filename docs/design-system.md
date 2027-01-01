# The look of the management app

One app with two modes, a shop and the platform, drawn from one kit. This page says what the parts are,
when to take which, and the rules that hold them together. The code is the source: where this page and a
doc comment differ, the comment is right and this page is a fault.

* The parts: `lib/common/basewidgets/lavkoo/`, one small file for each.
* Colours, letters, light, movement, page transitions: `lib/theme/`.
* All parts on paper, without a server: `flutter test tool/draw_the_kit_test.dart` (see "Draw it").
* Which screens are already composed from it, and which still wait: the [register](design-register/README.md). Whoever composes a
  screen says so there with `dart run tool/design_register.dart composed`.

## The idea

A perfume counter in the evening. Nobody lights the room; the figures do. What matters now glows, the
rest stands in the shade, and when a figure changes the light changes, not the place of things. By day it
is the same place in the sun, and the pane that leads the page keeps the colours of the night: it is what
gives the day its strength.

## How a page is composed

Ask first what a person comes to this page for. That one thing leads: it stands in the stage, large.
Everything else is quieter and further down.

```dart
Scaffold(
  appBar: CustomAppBarWidget(title: getTranslated('stock', context)),
  body: ListView(
    padding: const EdgeInsets.only(bottom: Dimensions.floatingNavClearance),
    children: <Widget>[
      LavkooStageWidget(child: ...),              // the one thing
      LavkooWaitingWidget(figure: '13', words: ..., onTap: ...), // the one lamp card
      LavkooSectionTitleWidget(title: ..., onViewAll: ...),
      LavkooCardWidget(child: ...),
    ],
  ),
)
```

* At most one stage and one lamp card to a page. With the lit place of the bar that makes two lamps.
* A stage at the head of every page would be a new row of equal cards. It belongs where the subject can be drawn; a list of contacts or a small form is a good list or a good sheet, with a clear name and a lot of air.
* One left and one right edge that everything keeps, twice as much room between groups as inside them, and no more than three sizes of letters in one part.
* When words and a figure share a line the words get the room they need, and the figure steps down a size.
* One to three cut corners (`LavkooCut`), each with a round button in it.
* No row of identical cards. Things of one kind are rows of one card, niches on one shelf, or stops of one road.
* A small question is a sheet, not a page. What is done most stands within reach of the thumb.
* The ground with its two fields of light comes from the theme; a page paints no background of its own.
* `Dimensions.floatingNavClearance` below the last thing of a page that has the bar over it.

Every part of a page has four states, and none of them is a blank or a zero that is not true:

| State | Part |
|---|---|
| Waiting, a part of the page | `LavkooBonesWidget(of: LavkooBones.row, count: 4)`: `pane`, `row`, `niches` or `stage`, whatever comes |
| Waiting, the whole page | `LavkooRingsWidget()` in the middle |
| Refused or not reached | `LavkooUnreadWidget(why: controller.whyNotRead(), again: load, waiting: bones)`; `.line(...)` for one part of a page whose other parts were read. Who may never read it sees the lock and who can change that, and no second try: `lib/helper/refused_for_good.dart` knows those answers |
| Nothing there | `LavkooEmptyWidget(scene: LavkooScene.shelf, title: ..., note: ..., action: ...)` |

A controller tells why something could not be read with `with TellsWhatWasNotRead`:
`readsAgain('orders')` before the question, `wasNotRead(answer, 'orders')` after a refusal,
`whyNotRead('orders')` on the page. A field the server did not answer is not drawn at all.

## Colours

`final LavkooPalette palette = LavkooPalette.of(context);` and never a colour written in a page. The five
colours of the house never change: forest `#053522`, ivory `#F7F4EA`, sand `#C9A77E`, sage `#C7D3C2`,
rose `#D9A3AD`. Inside a `LavkooStageWidget` the same call gives the colours of the night in both lights.

| Name | Night | Day | For |
|---|---|---|---|
| `background` | `#04140D` | `#E6EEE4` | the ground |
| `surface`, `surfaceAlt`, `surfaceOver` | `#0B271C`, `#183F2F`, `#0C2B1F` | `#FBFDF9`, `#E2EBDF`, `#FDFEFC` | a pane, a quieter pane, a sheet |
| `text`, `secondText`, `mutedText` | `#F7F4EA`, `#CBD8CD`, `#9DB4A5` | `#06291B`, `#2C4A3E`, `#415C50` | three steps of words |
| `border`, `strongBorder`, `fill`, `strongFill` | sage at 12, 24, 7, 14 % | forest at 11, 22, 5.5, 10 % | lines and quiet fills |
| `accent`, `accentBright` | `#DFBD8D`, `#F7E6C9` | `#A8702F`, `#8F5D20` | the light itself: chosen, now |
| `success`, `successMark`, `successLow`, `successSoft` | `#63DCAF`, `#3CC796`, `#17684C`, `#11422F` | `#0B6348`, `#0F7A5A`, `#9ED0BB`, `#D9ECDF` | sold, arrived, enough of it |
| `warning`, `warningSoft` | `#ECD0A6`, `#3B3A21` | `#764506`, `#F7E6CB` | waits for a hand, runs out, sold out, taken off a price |
| `error`, `errorMark`, `errorSoft` | `#F4AEBB`, `#EE9AAB`, `#43262D` | `#8B2844`, `#B03F5C`, `#F5E0E4` | **only** what went back, failed or was cancelled, and what deletes |
| `before`, `rest` | `#9A8058`, `#5F8572` | `#A28453`, `#6F8B7A` | the period before, and everything else |
| `badge`, `onBadge` | `#DFBD8D`, `#0A2A1E` | `#87520F`, `#FFFFFF` | counts; the theme gives them to every `Badge` |
| `heat`, `series` | six and six | six and six | hours, and several lines in one chart, always in this order |

* **Rose is not a colour for attention.** Attention is sand. A figure that fell is quiet, not rose.
* One measure has three steps of light: chosen, the period before, the rest.
* Hatch (`LavkooTexture.hatch`): not in the hand yet, or gone. Dots (`LavkooTexture.dots`): not travelled yet.
* The state of an order is told by its fill and by a word, never by colour alone: `LavkooStateMark(LavkooState.ofOrder(status))`.
* Words 4.5 : 1, marks 3 : 1. `test/signature_glass_look_test.dart` measures the palette in both lights.

## Letters and figures

| Style | Size, weight | For |
|---|---|---|
| `LavkooType.pageTitle` | 27, 800 | the name of a page |
| `LavkooType.title` | 17, 800 | a part of a page, a sheet |
| `LavkooType.label` | 14, 700 | the name of a figure, a row, a button |
| `LavkooType.note` | 14, 500 | everything that is read |
| `LavkooType.small` | 13, 700 | a word beside a figure |
| `LavkooType.axis` | 12, 500 | a number on the axis of a chart, the smallest there is |
| `LavkooType.figure(size)` | thin | a number that stands alone |

* Arabic is written in Tajawal, English in Montserrat, figures in `LavkooFigures` (Montserrat drawn between 200 and 700, all digits equally wide). Digits are 0 to 9 in both languages.
* Figures are thin and large, words heavy and small. Currency and fraction are set smaller by the part that writes the figure, not by the page.
* No word below 12.5 (12 only for the numbers on the axis of a chart), none written in capitals. Facts are not joined into "A · B · C": each has its line, or room between it and the next.
* Pages from before this look read their sizes from `Dimensions`; its two smallest are 13 and 12.5 now.

Corners: `LavkooShape.stage` 28 (stage, sheet), `card` 24, `inner`, `photo` and `input` 16, `button` round.
Whatever is touched is at least `LavkooShape.touch` (48) high.

## Light and movement

All in `lib/theme/lavkoo_motion.dart`. A movement shows what changed or where it went; nothing moves
because a page opened, and nothing moves for ever on a page at rest.

| What | How |
|---|---|
| Light on what is pressed | 160 ms in, 420 ms out |
| Anything small | `LavkooMotion.elegant.duration` 280 ms, `stagger` 22 ms, `curve` |
| Bars and liquids grow from their line | `grow` 620 ms, once; draw them in `LavkooGrown` |
| A figure rolls to the one that replaces it | `roll` 560 ms; under a finger `quickRoll` 170 ms |
| A pane whose figure changed brightens; a band of light crosses what was asked for anew | `litBy:`, `sweptBy:` of a pane or stage: give them the value, a change of it starts the light |
| Tabs, handles, rows | spring `LavkooMotion.tight` |
| Sheets | spring `LavkooMotion.soft` |
| A value that follows a hand or a goal | `controller.follow(goal, LavkooMotion.following(16))`: caught on the way it goes on from where it is and as fast as it is |
| A page opens out of what was touched | by itself for a `MaterialPageRoute` opened from a part of the kit, 440 ms and 300 ms back; `LavkooOpening.touched(context)` for a card of your own |

**Reduced motion:** `LavkooMotion.of(context)` is then zero, everything is there at once and nothing is
missing. A part with a controller of its own asks `LavkooMotion.isReducedByDevice(context)` and draws its
last frame.

## In the hand

`LavkooHaptics` has one word for each thing that happens. The parts of the kit call it themselves.

| Call | When |
|---|---|
| `selection()` | another segment, day, step, place of the bar, value of a wheel |
| `light()` | a small act: a sheet pulled up, dots opened |
| `threshold()` | a swipe has gone far enough: letting go does it |
| `success()`, `error()` | what the server answered. A message of the app does this by itself |
| `warning()` | something is still missing before it can be asked for |

Never while a page scrolls.

## Icons and scenes

* Icons are written `Icons.name` as always. The font behind that name is ours: Lucide lines, 1.8 thick (`tool/icon_font/README.md` tells how to add one). A name that is not in the set fails `test/every_icon_is_a_line_of_the_set_test.dart`.
* Scenes are pictures of our own, still (`LavkooSceneWidget(LavkooScene.van)`) or moving (`LavkooStripWidget(LavkooStrip.vanDrive)`), and each has one meaning:

| Meaning | Still | Moving |
|---|---|---|
| Waiting to be accepted | `hourglass` | `sandTurn` |
| Confirmed | `receipt` | |
| Being packed | `parcelOpen` | `parcelPack` |
| On the way | `van` | `vanDrive` |
| Arrived | `door` | `doorOpen` |
| Cancelled, not connected | `ringsApart` | |
| Sent back | `parcel` | |
| It worked | | `ringsLink` |
| Not reached, an error | `candleOut` | |
| Nothing found, no products, no figures yet | `searchNone`, `shelf`, `lipstickChart` | |
| No permission | `lock` | |
| A stock: enough, little, none | `bottleFull`, `bottleLow`, `bottleEmpty` | `bottleLevel` (`level:` picks its frame) |
| Coupons, notices, messages, reviews, addresses, wallet, marketing, gifts, an empty till | `ticket`, `bell`, `chat`, `star`, `pin`, `card`, `megaphone`, `gift`, `bagEmpty` | |

## The parts

### Surfaces

| Part | Take it for | Example |
|---|---|---|
| `LavkooStageWidget` | the one thing that leads a page | `LavkooStageWidget(buttons: <Widget>[LavkooRoundButtonWidget(icon: Icons.north_east_rounded, label: more, onTap: open)], child: ...)` |
| `LavkooStageNameWidget` | what the stage is about, clear of its cut corner | `LavkooStageNameWidget('Sales today', note: '12 orders')` |
| `LavkooLampCardWidget` | the one lit card | `LavkooLampCardWidget(figure: '13', words: 'Waiting for you to accept', onTap: open)` |
| `LavkooWaitingWidget` | the lit card with what waits after it beside it | `LavkooWaitingWidget(figure: '13', words: ..., onTap: open, after: <LavkooCountPillWidget>[...])`; `LavkooNothingWaitsWidget(words: ...)` when all is done |
| `LavkooCardWidget` | any other pane | `LavkooCardWidget(onTap: open, child: ...)` |
| `LavkooPaperWidget` | one of many in a list: nothing shines through it, so it can be pushed aside, and the page it opens grows out of it | `LavkooPaperWidget(margin: const EdgeInsets.fromLTRB(16, 0, 16, 12), padding: const EdgeInsets.all(16), onTap: open, child: ...)` |
| `LavkooPaneWidget` | the pane under all of these, for an outline of its own | `LavkooPaneWidget(cut: const LavkooCut(buttons: 2), child: ...)`, `outline: const LavkooReceiptBorder()` |
| `LavkooNightPanelWidget` | a stage inside a sheet or a card | `LavkooNightPanelWidget(child: ...)` |
| `LavkooGroupWidget`, `LavkooFactWidget` | facts under one heading | `LavkooGroupWidget(title: 'Payment', child: Column(children: <Widget>[LavkooFactWidget(name: 'Paid by', value: 'Card')]))` |
| `LavkooTwoInARowWidget` | small facts side by side, two in a row, one under the other where the writing is enlarged | `LavkooTwoInARowWidget(children: <Widget>[available, pending, reserved, paid])` |
| `LavkooLeavesWidget` | the two days a time lies between, as two leaves of a calendar | `LavkooLeavesWidget(from: from, to: to, onFrom: pickFrom, onTo: pickTo, toFault: fault)` |
| `LavkooLifeWidget` | how much of the time between two days is gone, as a thread with a bead on today | `LavkooLifeWidget(from: from, to: to, isQuiet: !works)` |
| `LavkooOffFieldWidget` | how much comes off a price, in per cent or in money, typed as large as it will stand on the ticket | `LavkooOffFieldWidget(controller: amount, currencyMark: mark, isPercent: isPercent, onPercent: turn, fault: fault)` |
| `LavkooRowsWidget`, `LavkooRowWidget` | rows that lead somewhere, in one card | `LavkooRowsWidget(title: 'Shop', children: <Widget>[LavkooRowWidget(icon: Icons.storefront_outlined, title: 'Details', onTap: open)])` |
| `LavkooNoticeWidget` | something to know before going on | `LavkooNoticeWidget(icon: Icons.info_outline_rounded, title: 'Shop is closed', child: Text(...))`; `onClose:` puts it away |
| `LavkooReceiptWidget`, `LavkooDottedLineWidget`, `LavkooPaperSlotWidget` | sums that belong together, on torn paper | `LavkooReceiptWidget(lines: <Widget>[LavkooFactWidget(...)], total: LavkooFactWidget(..., isStrong: true))`; a paper of your own wears `LavkooReceiptBorder(isTornAbove: ...)` and comes out of a `LavkooPaperSlotWidget()` |
| `LavkooTicketWidget` | a coupon: what it is worth on the stub | `LavkooTicketWidget(worth: LavkooFigureText('15%'), isSpent: false, child: ...)` |
| `LavkooStampWidget` | a decision that was made | `LavkooStampWidget(words: 'Approved', lands: true)` |
| `LavkooFileLeafWidget` | a file as a sheet of paper that bears its kind | `LavkooFileLeafWidget(name: 'orders.csv')` |
| `LavkooSealWidget` | the wax on a letter with a sign or a number pressed into it; the place for it while there is no wax. `LavkooFlap` is the flap of the envelope under it | `LavkooSealWidget(wax: palette.accent, child: Text('3'))` |
| `LavkooGateWidget`, `LavkooLogoWidget` | the pages before one is signed in: the shop by night, one thing standing in its light that says what the page is about, and the mark above it. What stands there goes while somebody types. A house that is not a shop wears a plate | `LavkooGateWidget(title: 'Sign in', standing: LavkooSceneWidget(LavkooScene.door, size: LavkooGateWidget.height), plate: 'Administration', child: form)` |

### Figures

A figure is a finished text: an amount comes from `PriceConverter` or from the server, never from a page.

| Part | Take it for | Example |
|---|---|---|
| `LavkooCountWidget` | the figure that leads; it rolls and ends on exactly this text | `LavkooCountWidget(amount, size: 58)`, `isUnderFinger: true` while a chart is read |
| `LavkooFigureText` | any other figure that stands still; a sign before the amount (`− SAR 20.00`) belongs to the figure | `LavkooFigureText('1,204', size: 20)`; `lavkooFigureSpan('1,204', size: 17)` inside a sentence |
| `LavkooDeltaWidget` | the change against the period before | `LavkooDeltaWidget.percent(change: 12.4, against: 'vs. yesterday')`, `isLessBetter: true` for returns |
| `LavkooMainFigureWidget` | a figure with its name over it | `LavkooMainFigureWidget(name: 'Balance', value: amount)`; amounts of several currencies are joined with a line break and stand under each other |
| `LavkooFiguresWidget` | two to six figures of equal weight | `LavkooFiguresWidget(figures: <LavkooFigure>[LavkooFigure(name: 'Orders', value: '184')])` |
| `LavkooCountPillWidget` | a count that is a way somewhere | `LavkooCountPillWidget(figure: '9', words: 'Waiting to be packed', onTap: open)` |
| `LavkooPriceWidget`, `LavkooPriceBeforeText` | what something costs, with the price from before struck through and what was taken off | `LavkooPriceWidget(now: amount, before: amountBefore, off: '-5 %')`; `isInLine: true` where there is width |
| `Counted.orders.inWords` | a count with its word, in the right plural | `Counted.orders.inWords(context, 12)` |

### Charts

Each reads out its values, can be walked through with a finger or a screen reader, and shows no value a
finger is needed for alone: under a large one stands `LavkooChartListWidget`, or the leading figure is
written beside it.

| Part | Take it for | Example |
|---|---|---|
| `LavkooDayBarsWidget` | up to three weeks of days | `LavkooDayBarsWidget(bars: <LavkooBar>[LavkooBar(value: 12, spoken: 'Monday, 12 orders')], chosen: day, onChosen: choose, label: 'Orders by day')` |
| `LavkooSkylineWidget` | a month or more, with the period before and what went back | `LavkooSkylineWidget(bars: bars, chosen: day, onChosen: choose, label: ..., written: (double value) => ...)`; `LavkooBar(value:, before:, wentBack:, spoken:)` |
| `LavkooReadingWidget` | day read by the finger, and back to today when it leaves | `LavkooReadingWidget(builder: (BuildContext context, LavkooReading reading) => ...)` |
| `LavkooSparkWidget` | the course of one row | `LavkooSparkWidget(values: series, isBars: true)` |
| `LavkooHeatWidget` | orders by day and hour | `LavkooHeatWidget(hours: hours, days: days, tell: (int day, int hour, int orders) => ...)` |
| `LavkooRingWidget` | one part of a whole, with the period before | `LavkooRingWidget(part: .2, spoken: '1 of 5', child: ...)` |
| `LavkooGoalWidget` | the way to a goal; only if the server has one | `LavkooGoalWidget(part: .62, spoken: ...)` |
| `LavkooSharesWidget` | who has how much of it, as bars side by side | `LavkooSharesWidget(shares: <LavkooShare>[LavkooShare(name: 'KW', part: .4, figure: '40%')])` |
| `LavkooSplitBarWidget`, `LavkooKeyWidget` | one bar of several kinds, and what its colours mean | `LavkooSplitBarWidget(parts: <(int, Color)>[(8, palette.successMark), (2, palette.before)])` |
| `LavkooChartListWidget` | the same values as a list, with the order said over it | `LavkooChartListWidget(order: 'Latest first', lines: <LavkooChartLine>[...])` |
| `LavkooStarsWidget` | what customers gave, to the exact part | `LavkooStarsWidget(rating: 4.3)` |

### Orders

| Part | Take it for | Example |
|---|---|---|
| `LavkooRoadWidget` | where all orders stand, with the exits | `LavkooRoadWidget(stops: <LavkooStop>[...], exits: <LavkooStop>[...])` |
| `LavkooJourneyWidget` | the way of one order | `LavkooJourneyWidget.ofOrder(context, order.orderStatus)`, or `steps:` and `at:` for any other way |
| `LavkooHistoryWidget` | what happened, with its hours | `LavkooHistoryWidget(happenings: <LavkooHappening>[LavkooHappening(name: 'Packed', when: '14:20', happened: LavkooHappened.last)])` |
| `LavkooWaysideWidget` | anything else that stands along a road | `LavkooWaysideWidget(mark: ..., on: LavkooRoadOn.ahead, child: ...)` |
| `LavkooPillWidget` | a state in a word | `LavkooPillWidget.ofOrder(context, status: 'pending', text: ...)` |
| `LavkooUrgencyMark` | how soon it wants a hand | `LavkooUrgencyMark(LavkooUrgency.now)`; `soon`, `later`, `known` |
| `LavkooPhotoStackWidget` | the goods of an order at a glance | `LavkooPhotoStackWidget(urls: urls, count: 5)` |

### Stock and products

| Part | Take it for | Example |
|---|---|---|
| `LavkooLevelsWidget` | the whole stock in one bar: enough, nearly gone, gone | `LavkooLevelsWidget(parts: <LavkooLevelPart>[LavkooLevelPart(level: LavkooLevel.low, count: 7, figure: '7', name: 'Nearly gone')])` |
| `LavkooStockNicheWidget` | one product as its stock | `LavkooStockNicheWidget(product: id, left: 4, limit: 10, name: name, brand: brand, onTap: open, onMore: actions)`; `isRunningLow` where the page knows better than the shop's number |
| `LavkooVesselWidget` | the bottle of a product as full as its stock, wherever it stands alone | `LavkooVesselWidget(product: id, left: 4, limit: 10)`; a quarter full at the shop's own number, full at forty pieces where the shop named none |
| `LavkooNicheWidget`, `LavkooBottleWidget` | the same for something else, or larger | `LavkooNicheWidget(child: LavkooBottleWidget(bottle: LavkooBottle.ofProduct(id), level: .6, state: LavkooLevel.plenty))` |
| `LavkooQuantityWidget` | changing a stock by drawing the liquid, by a step or by typing | `LavkooQuantityWidget(quantity: 12, words: 'Pieces in stock', onChanged: keep)`; saving stays with the button of the sheet |
| `LavkooStepperWidget` | how many pieces of a line: a bill, a basket, an order that is corrected | `LavkooStepperWidget(quantity: 2, most: left, onChanged: keep)`; `least: 0` where the last one may go |
| `LavkooProductRowWidget` | a product as a line | `LavkooProductRowWidget(url: url, name: name, brand: brand, note: '8 sold', figure: amount, onTap: open)`; with a button in `trailing` say `isFigureUnderTheWords: true`, so the name keeps its width |
| `LavkooPhotoWidget` | a photograph; it travels to the page it opens. With a size and no journey it is read into memory at twice its room (`CustomImageWidget.readAt`), never at the size of its file | `LavkooPhotoWidget.arched(url: url, travels: 'product-$id')` |
| `LavkooNoPhotoWidget` | where there is no photograph, or none yet; `LavkooPhotoWidget` and `CustomImageWidget` show it by themselves | `LavkooNoPhotoWidget(width: 58, height: 58)` |
| `showLavkooPhotos` | photographs, large | `showLavkooPhotos(context, urls, at: 2)` |
| `LavkooFaceWidget` | a person or a shop | `LavkooFaceWidget(name: name, address: url)` |
| `LavkooBubbleWidget` | a message of a talk | `LavkooBubbleWidget(isMine: true, when: '14:20', child: Text(...))` |

### Choosing and filling in

| Part | Take it for | Example |
|---|---|---|
| `LavkooSegmentsWidget` | two to four that share the width | `LavkooSegmentsWidget<int>(segments: <int, String>{0: 'Today', 1: 'This week'}, chosen: 0, onChosen: choose)` |
| `LavkooChoicesWidget` | more than that, in a row that is drawn past, with counts | `LavkooChoicesWidget<int>(choices: names, counts: counts, chosen: 1, onChosen: choose)`; the chosen one comes into sight; `drawnAs:` for another look than the chip, such as the doors of the markets |
| `LavkooListFieldWidget` | many, in a menu | `LavkooListFieldWidget<int>(choices: names, chosen: 3, onChosen: choose)` |
| `LavkooSelectWidget` | many with a name over them, chosen on a sheet | `LavkooSelectWidget<int>(label: 'Brand', options: names, chosen: 3, onChosen: choose)` |
| `LavkooFieldWidget`, `LavkooFaultWidget` | the name over any field, and what is wrong with it under it | `LavkooFieldWidget(name: 'Name', isRequired: true, fault: 'Write the name', child: TextFormField(...))`; the look of the field itself comes from the theme. `fault` is also a word of `LavkooTapFieldWidget` and `LavkooSelectWidget`, whose edge turns rose with it; `LavkooFaultWidget('Write the name')` alone stands under a part that is no field |
| `LavkooTapFieldWidget` | a field that opens something of yours | `LavkooTapFieldWidget(label: 'Region', value: region, onTap: open)`; `isNamedAbove: true` in a form of `LavkooFieldWidget`s, here and for `LavkooSelectWidget` |
| `PlacesOfAnAddressWidget`, `PlaceSheetWidget` | where an address lies, asked as its country has it, and the paged list a place is looked for in | `PlacesOfAnAddressWidget(places: places, country: country, city: city, postcode: zip, district: district, nationalAddress: national)`, only where `AddressPlacesController.where(context)` is not null |
| `LavkooTickTilesWidget` | a few things of which any number may be on, with their pictures | `LavkooTickTilesWidget(ticks: <LavkooTick>[LavkooTick(name: 'Paid', icon: Icons.payments_outlined, isOn: true, onChanged: keep)])` |
| `LavkooPickWidget`, `LavkooDaysWidget` | the way to a day, and to days that can be cleared | `LavkooPickWidget(hint: 'Any day', value: day, onTap: ask)` |
| `pickLavkooDay`, `pickLavkooDays`, `pickLavkooHour` | asking for them | `final DateTime? day = await pickLavkooDay(context, first: first, last: last);` never `showDatePicker` |
| `LavkooWheelWidget`, `LavkooCalendarWidget` | the wheel and the calendar on their own | `LavkooWheelWidget(label: 'Hour', values: hours, chosen: 9, onChosen: keep)` |
| `LavkooSwitchFieldWidget`, `LavkooSwitchRowWidget` | on or off, in a form and in a list of settings | `LavkooSwitchRowWidget(icon: Icons.bed_outlined, title: 'Closed', value: isClosed, onChanged: close)` |
| `LavkooSwitchWidget` | the switch alone, beside words that already stand there | `LavkooSwitchWidget(isOn: isOffered, onTurn: offer)`; without `onTurn` it cannot be turned |
| `LavkooCheckWidget` | a box to tick in front of what one agrees to | `LavkooCheckWidget(isTicked: hasAgreed, onTick: agree)` |
| `LavkooPhotoFieldWidget` | a photograph to add | `LavkooPhotoFieldWidget(address: url, onPick: pick, onRemove: remove)` |
| `LavkooChipWidget` | several words that may be chosen together, or a filter that is in force and goes at a touch | `LavkooChipWidget(label: 'Rose', isChosen: true, onTap: choose)`; `LavkooChipWidget(label: 'This week', icon: Icons.close_rounded, does: 'All days', isChosen: null, onTap: clear)` |
| `LavkooFilterPartWidget` | one part of a filter that can be closed | `LavkooFilterPartWidget(title: 'Brands', isOpen: false, children: ...)` |
| `CustomSearchFieldWidget` | searching a list | the pill of glass with its filter button |

### Acting

| Part | Take it for | Example |
|---|---|---|
| `LavkooBottomBarWidget` | the buttons of a page, at its foot; of two the last one leads and is wider, unless `isShareEven: true` | `LavkooBottomBarWidget(children: <Widget>[LavkooBusyButtonWidget(text: 'Save', isBusy: isSaving, onPressed: save)])` |
| `LavkooRoundButtonWidget` | the button of a cut corner, or beside a title | `LavkooRoundButtonWidget(icon: Icons.tune_rounded, label: 'Filter', look: LavkooRoundLook.lamp, onTap: open)`; `isBusy` while its answer is on the way |
| `LavkooBusyMarkWidget` | the small ring on what was touched, while its answer is on the way | `LavkooBusyMarkWidget(size: 18)`; a page or a list waits with `LavkooBonesWidget` |
| `LavkooIconButtonWidget` | a small act on a row | `LavkooIconButtonWidget(icon: Icons.call_outlined, label: 'Call', onTap: call)` |
| `LavkooPressWidget` | anything else that is pressed: light, sinking, a page that opens out of it | `LavkooPressWidget(onTap: open, child: ...)` |
| `LavkooSwipeRowWidget` | a row pushed towards its end (the next step) or its start (call, write) | `LavkooSwipeRowWidget(list: 'orders', towardsEnd: LavkooSwipeAct(icon: Icons.check_rounded, label: 'Accept', onDone: ask), child: card)` |
| `LavkooGrowWidget` | something that opens or closes in the middle of a page: its room follows it | `LavkooGrowWidget(child: isOpen ? details : null)`; `alignment:` says which edge stands still; never `AnimatedSize`, which fails where nothing may move |
| `LavkooSwipeHintWidget` | saying so over the list, until it was done once | `LavkooSwipeHintWidget(list: 'orders', words: ...)` |
| `LavkooActionsWidget` | what can be done with one thing, on a sheet | `LavkooActionsWidget(actions: <LavkooAction>[LavkooAction(icon: Icons.edit_outlined, name: 'Edit', onTap: edit)])` |
| `LavkooMoreWidget` | the same behind three dots of a small row | `LavkooMoreWidget(actions: actions)`; `isRefused: true` where each of them only says why it cannot be done here |
| `showLavkooSheet` | a sheet; it is as high as what is in it, a high one opens at two thirds and rises when it is pulled or read | `showLavkooSheet<void>(context, (_) => LavkooSheetWidget(title: ..., actions: <Widget>[save], child: ...))`, `above:` for a sum or a reason that stays over the buttons; `LavkooSheetHeadWidget(title: ...)` for a sheet laid out in a way of its own |
| `LavkooAskWidget` | a question before what cannot be taken back | `showLavkooSheet<void>(context, (_) => LavkooAskWidget(title: 'Cancel this order?', note: ..., action: 'Cancel the order', onYes: cancel))` |
| `LavkooDeedSheetWidget` | what moves an order, money or stock: it says what follows, only its button waits, and the answer takes the place of the question | `showLavkooSheet<bool>(context, (_) => LavkooDeedSheetWidget(title: ..., child: Text('The customer is told.'), action: 'Accept', onDeed: send, done: 'Accepted', refused: 'It was not accepted'))`; `onDeed` answers nothing, or why it was refused; `mayGo:` asks the fields first; `filled:` names what stands in the fields, which then stay in sight under a refusal until something in them changes; `isReady: false` keeps its button dead while something is missing; `onward:` are the ways that lead on once it is done, in the place of "close"; an empty answer of `onDeed` means that `refused` says it all |
| `LavkooGraveButtonWidget` | the button of what cannot be taken back, and `isGrave: true` on the sheet above | `LavkooGraveButtonWidget(text: 'Cancel the order', onPressed: ask)` |
| `LavkooQuestionWidget` | a question with a field in it | `LavkooQuestionWidget(title: ..., onYes: send, child: TextField(...))` |
| `LavkooDialogWidget` | the frame of a small page in the middle of the screen, for what has to be answered before anything else; it scrolls when the keyboard is up | `LavkooDialogWidget(child: ...)`; a question with two answers is `LavkooQuestionWidget` |
| `LavkooAnswerWidget` | what became of it, drawn | `LavkooAnswerWidget.done(title: 'Order accepted', strip: LavkooStrip.ringsLink)`, `.refused(title:, note:)` |
| `showCustomSnackBarWidget`, `showCustomToast` | a message; it hangs under the clock and never over a button | as always; both hang a `LavkooToastWidget` over everything (`lavkooMessage`), and it is felt in the hand |
| `showLavkooUndo` | a message with a way back, only where the server can take it back | `showLavkooUndo(context, message: ..., onUndo: restore)` |

A swipe is never the only way: the same act stands on the page as a button. What moves money or stock asks
first. What cannot be taken back stands apart from the next step, in an outline of rose.

### The frame

| Part | Take it for |
|---|---|
| `LavkooNavBarWidget` | the bar of both modes: a word under every icon, one lamp that travels, counts in sand |
| `LavkooPagesWidget` | the pages behind the bar: `LavkooPagesWidget(shown: 2, pages: pages)`; each stays as it was left, one passes into the next |
| `LavkooHeadShadeWidget` | over a page without a title bar, so that nothing is read behind the clock |
| `LavkooSectionTitleWidget` | the name of a part of a page, with the way to all of it |
| `LavkooPageBarWidget` | the head of a page: its name, the way back and what the page offers; a name that is too long for one line stands on two. `LavkooPageBarWidget.withHead(head: ...)` where a person stands in place of a name |
| `CustomAppBarWidget` | the same head for the pages of a shop, with the market and the bill on it |
| `LavkooMonogramWidget` | the two rings as faint as a watermark, on a dark ground before the app is open |
| `LavkooFlagWidget` | a flag on a small card with an edge: `LavkooFlagWidget(code: 'SA', width: 24)` |

### Names and words

* `LavkooProductNameWidget(name: name, brand: brand)`: the name in full on up to two lines, its maker on a line of its own. `lavkooProductName(name)` is the name alone, for a sentence.
* `LavkooNameText(name)`: any name that may be written in the other direction.
* `lavkooApart('Saudi Arabia (SA)')` keeps a Latin piece whole inside an Arabic line, `lavkooQuotesApart(...)` does it for everything between quotation marks.
* `lavkooTogether('9,000.00 SAR')` keeps an amount and its currency on one line inside a sentence.
* `count.grouped` (`lib/helper/counted.dart`) writes a count with its thousands apart: 66,086. Order numbers, codes and years stay as they are.
* `DayNames.named(context, day)`, `.range(...)`, `.hour(...)`: "Today", "Yesterday", "14 December". Never a date with slashes.
* `lavkooSpoken(<String?>[name, figure])` joins what a screen reader is told.

### For a part of your own

`LavkooGrown` (grows once, again when its data changes), `LavkooReadableBars` (touch, drag and reading out
for anything with bars), `lavkooOutline` (a path from an SVG string), `lavkooWay` (a road through points),
`LavkooTexture`, `LavkooCutBorder`, `LavkooLight.of(context)` (every gradient there is). For what stands in a
row: `LavkooFairLineWidget(words: ..., figure: ...)` (words and a figure on one line, each with the room it
needs), `LavkooUnderPlaces` (things under places of unequal width, each near its own), `LavkooNamesUnder` with
`LavkooNameUnder` (names under marks that do not fit beside each other).

The app writes as large as the phone does, up to one and three tenths. Where `LavkooLetters.areLarge(context)` says so, what stood
side by side stands under each other and one line may become two; `LavkooLetters.widestWord(...)` tells how wide a place has to be
so that no word is broken.

## In the platform's mode

The same kit, with less light and more figures. What is different in `lib/features/platform_admin/`:

* An amount is shown digit for digit as the server wrote it, with the code of its currency before it as everywhere in the app (`PlatformAdminTexts.money`, `.codeFirst`). Nothing there rounds, adds or converts money, and nothing there reads the shop's `PriceConverter` (`test/platform_admin/platform_admin_money_rule_test.dart`).
* Over several markets only counts are put together, never amounts: markets sell in different currencies.
* A page imports from its own folder, the kit, the theme and the few helpers that `test/platform_admin/platform_admin_source_rules_test.dart` names, and from no other feature.
* An approval stays what it is: two people, a reason, a fresh code. Its page may look different, its steps may not.
* `PlatformCodeDisc('SA')` stands for a market, `PlatformTrendsStage`, `PlatformWaitingWork` and `PlatformMarketRows` are the first page and an example of the kit over figures of the platform.

## Rules a reviewer looks for

1. The page has one thing that leads, and it is the thing people come for.
2. Every amount is written by `PriceConverter` or by the server. Amounts of two currencies are never added; each has its line. In this code "amount" means money; a number of things is a quantity or a count.
3. A list says what it is sorted by. A list and its total come from the same answer.
4. Nothing is said by colour alone, by a swipe alone, or by a finger on a chart alone.
5. Every picture was looked at: day and night, Arabic and English, 360 and 390 wide, empty, waiting, refused, and with reduced motion.
6. Every function that was there is still there: `test/no_feature_is_lost_test.dart` counts them, and asks for a true reason in `tool/feature_inventory.dart` when one has moved.
7. Every screen, sheet and dialog has its row in `docs/design-register/`: `dart run tool/design_register.dart build` after a new one, `composed "<key>" "<what it is now>"` once it was judged by eye. `test/every_screen_is_in_the_design_register_test.dart` keeps the number that still waits, and it only goes down.

## Draw it

```bash
# Every part of the kit, both lights and both languages, without a server:
PICTURES=build/kit flutter test tool/draw_the_kit_test.dart

# Pages of the app against a server that holds test data (LOOK light|dark, LANGUAGE ar|en):
LOOK=dark LANGUAGE=ar WIDTH=360 TALL=740 ONLY=home,orders PICTURES=build/pictures \
  SELLER_EMAIL=... SELLER_PASSWORD=... flutter test --dart-define=GCC_STOREFRONTS_ENABLED=true \
  --dart-define=SHOP_ADDRESS=http://127.0.0.1:8420 tool/draw_the_app_test.dart

# Pages of the platform, over the answers its tests are given:
LOOK=dark LANGUAGE=ar WIDE=360 TALL=740 PICTURES=build/platform \
  flutter test tool/draw_the_platform_admin_test.dart

# The players of a product's own files, with small files of any kind in one folder.
PICTURES=build/players FILES=/a/folder/of/files \
  flutter test tool/draw_the_players_test.dart
```

`STILL=1` draws with reduced motion, `LETTERS=1.3` with larger letters. `ANSWERS=folder` answers the app from files instead: a file named after
the address holds the answer, one that ends in `.404` or `.500` refuses it, one that ends in `.never` keeps
the page waiting (`tool/answers_from_a_folder.dart`).

A movement is filmed one picture for each sixtieth of a second of the app's own clock, so that the film shows
what a phone draws when it keeps up, however slow the computer is. A circle stands where the finger is:

```bash
# FILM is today, sales, bar, swipe, order or stock:
FILM=swipe LOOK=light LANGUAGE=ar PICTURES=build/film SELLER_EMAIL=... SELLER_PASSWORD=... \
  flutter test --dart-define=GCC_STOREFRONTS_ENABLED=true --dart-define=SHOP_ADDRESS=http://127.0.0.1:8420 \
  tool/film_a_movement_test.dart
ffmpeg -framerate 60 -i build/film/%05d.png -c:v libx264 -crf 25 -pix_fmt yuv420p -movflags +faststart swipe.mp4
```

`COUNT=1` keeps no pictures and counts what a movement asks of a phone: the parts that were built anew for each
picture, and photographs decoded larger than they stand; `FILM=lists` throws the long lists. It does not say how
fast a real phone is: that is measured on one, in profile mode.

Read the log as well as the pictures. `WRONG page` is something that did not fit or broke, `CUT page` names
words that were shortened, `SMALL page` Arabic letters under 12.5 and any others under 11.

Parts are tested in `test/lavkoo_kit/` with `showPart(tester, part, isStill: true, language: 'ar')` from
`test/support/a_part_of_the_kit.dart`; `feltSince(tester)` tells what the hand felt. A page with its words
is opened with `openWithWords` from `test/support/a_page_with_words.dart`.
`test/lavkoo_kit/every_part_is_written_down_test.dart` keeps this page complete.
