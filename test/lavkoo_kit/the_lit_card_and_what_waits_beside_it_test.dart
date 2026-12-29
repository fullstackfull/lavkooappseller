import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_lamp_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  final List<String> opened = <String>[];
  setUp(opened.clear);

  Widget waiting() => LavkooWaitingWidget(
        figure: '1,204',
        words: 'orders wait for you to accept them',
        onTap: () => opened.add('pending'),
        after: <LavkooCountPillWidget>[
          LavkooCountPillWidget(
              figure: '18',
              words: 'to be prepared for the courier',
              onTap: () => opened.add('confirmed')),
          LavkooCountPillWidget(
              figure: '2',
              words: 'refund requests',
              onTap: () => opened.add('refunds')),
        ],
      );

  testWidgets('each opens what it counts', (WidgetTester tester) async {
    await showPart(tester, waiting());
    await tester.pumpAndSettle();

    await tester.tap(find.text('orders wait for you to accept them'));
    await tester.tap(find.text('refund requests'));
    await tester.tap(find.byIcon(Icons.north_east_rounded));

    expect(opened, <String>['pending', 'refunds', 'pending']);
  });

  testWidgets('figure and words are heard as one sentence and one button',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(tester, waiting());

    expect(
        tester.getSemantics(
            find.bySemanticsLabel('1,204 orders wait for you to accept them')),
        isSemantics(isButton: true, hasTapAction: true));
    hearing.dispose();
  });

  for (final String language in <String>['en', 'ar']) {
    testWidgets(
        'grows with its words on a narrow phone in letters twice their size, in $language',
        (WidgetTester tester) async {
      await showPart(tester, SingleChildScrollView(child: waiting()),
          language: language, width: 320, textScale: 2);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final Rect card = tester.getRect(find.byType(LavkooLampCardWidget));
      expect(card.height, greaterThan(LavkooWaitingWidget.height));
      expect(
          tester
              .getRect(find.text('orders wait for you to accept them'))
              .bottom,
          lessThan(card.bottom));
    });
  }

  testWidgets(
      'what waits after the card lies under it as soon as larger letters would break its words',
      (WidgetTester tester) async {
    await showPart(tester, SingleChildScrollView(child: waiting()),
        width: 360, textScale: 1.3);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(LavkooCountPillWidget).first).top,
        greaterThan(tester.getRect(find.byType(LavkooLampCardWidget)).bottom));
  });

  testWidgets('the card is lit alone where nothing else waits',
      (WidgetTester tester) async {
    await showPart(
        tester,
        LavkooWaitingWidget(
            figure: '1', words: 'order waits', onTap: () => opened.add('one')));

    expect(tester.getSize(find.byType(LavkooLampCardWidget)).width, 390 - 32);
  });
}
