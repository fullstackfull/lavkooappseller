import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  testWidgets('a price from before is struck through and said to be one',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const LavkooPriceWidget(
            now: 'SAR 76.00', before: 'SAR 80.00', off: '-5 %'));

    final Text before = tester.widget<Text>(find.text('SAR 80.00'));
    expect(before.style!.decoration, TextDecoration.lineThrough);
    expect(before.semanticsLabel, 'price_before SAR 80.00');
    expect(before.textDirection, TextDirection.ltr);
  });

  testWidgets('a price that was not reduced says nothing of another one',
      (WidgetTester tester) async {
    await showPart(tester, const LavkooPriceWidget(now: '9.500 KWD'));
    expect(find.byType(LavkooPriceBeforeText), findsNothing);
  });

  testWidgets('the largest amount stays inside a narrow place',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const SizedBox(
            width: 90,
            child: LavkooPriceWidget(now: '186,252,500.75 SYP', size: 24)));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(LavkooPriceWidget)).width,
        lessThanOrEqualTo(90));
  });

  group('tiles that can be ticked', () {
    Future<Map<String, bool>> show(WidgetTester tester,
        {double width = 390, double textScale = 1}) async {
      final Map<String, bool> ticked = <String, bool>{
        'Paid': true,
        'Not paid': false,
      };
      await showPart(
        tester,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter change) =>
              LavkooTickTilesWidget(ticks: <LavkooTick>[
            for (final String name in ticked.keys.toList())
              LavkooTick(
                  name: name,
                  icon: Icons.payments_outlined,
                  isOn: ticked[name]!,
                  onChanged: (bool isOn) => change(() => ticked[name] = isOn)),
          ]),
        ),
        width: width,
        textScale: textScale,
        isStill: true,
      );
      return ticked;
    }

    testWidgets('are changed one by one and are felt in the hand',
        (WidgetTester tester) async {
      final Map<String, bool> ticked = await show(tester);
      final List<String> felt = feltSince(tester);

      await tester.tap(find.text('Not paid'));
      await tester.pump();
      expect(ticked, <String, bool>{'Paid': true, 'Not paid': true});
      await tester.tap(find.text('Paid'));
      await tester.pump();
      expect(ticked, <String, bool>{'Paid': false, 'Not paid': true});
      expect(felt, hasLength(2));
    });

    testWidgets('are heard with their name and whether they are on',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await show(tester);

      expect(
          tester.getSemantics(find.bySemanticsLabel('Paid')),
          matchesSemantics(
              label: 'Paid',
              isButton: true,
              hasCheckedState: true,
              isChecked: true,
              hasTapAction: true));
      hearing.dispose();
    });

    testWidgets(
        'stand under each other where two have no room beside each other',
        (WidgetTester tester) async {
      await show(tester, width: 320, textScale: 1.5);
      expect(tester.getTopLeft(find.text('Not paid')).dy,
          greaterThan(tester.getBottomLeft(find.text('Paid')).dy));
      expect(tester.takeException(), isNull);
    });
  });
}
