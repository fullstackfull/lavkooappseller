import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_answer_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';

import '../support/a_part_of_the_kit.dart';

/// What moves an order, money or stock is asked first, sent once and answered where it was asked.
void main() {
  late int sent;
  late Completer<String?> answer;
  bool? ended;
  bool isFilledIn = true;

  Future<void> open(WidgetTester tester,
      {bool isGrave = false, bool isStill = true}) async {
    sent = 0;
    ended = null;
    answer = Completer<String?>();
    await showPart(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () async => ended = await showLavkooSheet<bool>(
            context,
            (_) => LavkooDeedSheetWidget(
              title: 'Accept order 102999',
              action: 'Accept it',
              done: 'It was accepted',
              refused: 'It was not accepted',
              isGrave: isGrave,
              mayGo: () => isFilledIn,
              about: (_, bool isDone) =>
                  Text(isDone ? 'Stands on confirmed' : 'Stands on pending'),
              onDeed: () {
                sent++;
                answer = Completer<String?>();
                return answer.future;
              },
              child: const Text('The customer is told.'),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
      isStill: isStill,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  setUp(() => isFilledIn = true);

  testWidgets('says what follows, and does nothing by being opened',
      (WidgetTester tester) async {
    await open(tester);

    expect(find.text('The customer is told.'), findsOneWidget);
    expect(find.text('Stands on pending'), findsOneWidget);
    expect(sent, 0);
  });

  testWidgets('is sent once however often its button is touched',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();

    expect(sent, 1);
    expect(find.text('The customer is told.'), findsOneWidget,
        reason: 'only the button waits');
  });

  testWidgets('cannot be left while it is on its way',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('The customer is told.'), findsOneWidget);

    answer.complete(null);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LavkooDeedSheetWidget), findsNothing);
  });

  testWidgets('tells in the same place that it is done, and closes with that',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    answer.complete(null);
    await tester.pumpAndSettle();

    expect(find.text('It was accepted'), findsOneWidget);
    expect(find.text('Stands on confirmed'), findsOneWidget);
    expect(find.text('The customer is told.'), findsNothing);
    expect(find.text('Accept it'), findsNothing);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(ended, isTrue);
  });

  testWidgets('tells why it was refused and can be tried again',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    answer.complete('The customer took it back');
    await tester.pumpAndSettle();

    expect(find.text('It was not accepted'), findsOneWidget);
    expect(find.text('The customer took it back'), findsOneWidget);
    expect(find.text('Stands on pending'), findsOneWidget);
    expect(find.byType(LavkooAnswerWidget), findsOneWidget);

    await tester.tap(find.text('retry'));
    await tester.pumpAndSettle();
    expect(find.text('The customer is told.'), findsOneWidget);
    expect(sent, 1, reason: 'trying again asks first');
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    expect(sent, 2);
    answer.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('keeps what was filled in under a refusal, to be put right',
      (WidgetTester tester) async {
    int number = 900;
    late StateSetter change;
    await showPart(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => showLavkooSheet<bool>(
            context,
            (_) => StatefulBuilder(
              builder: (_, StateSetter setState) {
                change = setState;
                return LavkooDeedSheetWidget(
                  title: 'Correct the stock',
                  action: 'Apply',
                  done: 'It was corrected',
                  refused: 'It was not corrected',
                  filled: number,
                  onDeed: () async => number > 100 ? 'Too many' : null,
                  child: Text('Will become $number'),
                );
              },
            ),
          ),
          child: const Text('Open'),
        ),
      ),
      isStill: true,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Too many'), findsOneWidget);
    expect(find.text('Will become 900'), findsOneWidget);
    expect(find.text('retry'), findsNothing,
        reason: 'its own button sends it again');

    change(() => number = 90);
    await tester.pumpAndSettle();
    expect(find.text('Too many'), findsNothing,
        reason: 'it was said of another number');

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('It was corrected'), findsOneWidget);
  });

  testWidgets('is not sent while something is missing',
      (WidgetTester tester) async {
    isFilledIn = false;
    await open(tester);
    await tester.tap(find.text('Accept it'));
    await tester.pumpAndSettle();
    expect(sent, 0);
  });

  testWidgets('has no lit button when it takes something away',
      (WidgetTester tester) async {
    await open(tester, isGrave: true);

    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(LavkooGraveButtonWidget), findsOneWidget);
  });

  testWidgets('comes to rest', (WidgetTester tester) async {
    await open(tester, isStill: false);
    await tester.tap(find.text('Accept it'));
    await tester.pump();
    answer.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('It was accepted'), findsOneWidget);
  });

  Future<void> openThis(WidgetTester tester, LavkooDeedSheetWidget sheet,
      {double width = 390, double textScale = 1, double height = 844}) async {
    await showPart(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => showLavkooSheet<bool>(context, (_) => sheet),
          child: const Text('Open'),
        ),
      ),
      isStill: true,
      width: width,
      textScale: textScale,
      height: height,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('its button is dead while something it needs is missing',
      (WidgetTester tester) async {
    int sent = 0;
    await openThis(
        tester,
        LavkooDeedSheetWidget(
            title: 'Apply a coupon',
            action: 'Apply',
            done: 'It is on the bill',
            refused: 'It cannot be used',
            isReady: false,
            onDeed: () async {
              sent++;
              return null;
            },
            child: const Text('Write its code')));

    await tester.tap(find.text('Apply'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(sent, 0);
    expect(find.text('Write its code'), findsOneWidget);
  });

  testWidgets('leads on from where it is done, in the place of closing',
      (WidgetTester tester) async {
    bool isNext = false;
    await openThis(
        tester,
        LavkooDeedSheetWidget(
            title: 'Payment',
            action: 'Record the sale',
            done: 'The sale is recorded',
            refused: 'It was not recorded',
            onDeed: () async => null,
            onward: (_) => <Widget>[
                  FilledButton(
                      onPressed: () => isNext = true,
                      child: const Text('Next customer')),
                ],
            child: const Text('To pay')));
    await tester.tap(find.text('Record the sale'));
    await tester.pumpAndSettle();

    expect(find.text('close'), findsNothing);
    await tester.tap(find.text('Next customer'));
    expect(isNext, isTrue);
  });

  testWidgets('says one thing where the refusal has no reason of its own',
      (WidgetTester tester) async {
    await openThis(
        tester,
        LavkooDeedSheetWidget(
            title: 'Write the sale off',
            action: 'Write it off',
            done: 'It is written off',
            refused: 'It is still waiting to be sent',
            onDeed: () async => '',
            child: const Text('It never reached the server')));
    await tester.tap(find.text('Write it off'));
    await tester.pumpAndSettle();

    expect(find.text('It is still waiting to be sent'), findsOneWidget);
    expect(find.text(''), findsNothing);
  });

  testWidgets(
      'in letters twice their size its name goes with what is read, and the button stays on the smallest phone',
      (WidgetTester tester) async {
    await openThis(
        tester,
        LavkooDeedSheetWidget(
            title: 'Several products of the shop share this code',
            action: 'Open the list of the products',
            done: 'Done',
            refused: 'Not done',
            onDeed: () async => null,
            child: Text('What is to be read. ' * 30)),
        width: 320,
        height: 640,
        textScale: 2);

    expect(tester.takeException(), isNull);
    final Rect button = tester.getRect(find.byType(FilledButton));
    expect(button.bottom, lessThanOrEqualTo(640));
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(FilledButton)).bottom,
        lessThanOrEqualTo(640));
  });
}
