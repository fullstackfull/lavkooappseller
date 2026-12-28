import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_under_places.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

import '../support/a_part_of_the_kit.dart';

/// Three things under a row of 300 whose places have their middles at 90, 200 and 270.
Widget _row(List<double> widths) => SizedBox(
      width: 300,
      child: LavkooUnderPlaces(
        middles: (double width) => const <double>[90, 200, 270],
        children: <Widget>[
          for (final (int index, double width) in widths.indexed)
            SizedBox(key: ValueKey<int>(index), width: width, height: 20),
        ],
      ),
    );

Widget _levels({int soldOut = 7}) => SizedBox(
      width: 300,
      child: LavkooLevelsWidget(parts: <LavkooLevelPart>[
        const LavkooLevelPart(
            level: LavkooLevel.plenty, count: 61, figure: '61', name: 'Plenty'),
        const LavkooLevelPart(
            level: LavkooLevel.low, count: 7, figure: '7', name: 'Low'),
        LavkooLevelPart(
            level: LavkooLevel.gone,
            count: soldOut,
            figure: '$soldOut',
            name: 'Out',
            onTap: () {}),
      ]),
    );

void main() {
  /// How far the [index]th thing stands from the start of its row.
  (double, double) reach(WidgetTester tester, int index, {bool rtl = false}) {
    final Rect row = tester.getRect(find.byType(LavkooUnderPlaces));
    final Rect thing = tester.getRect(find.byKey(ValueKey<int>(index)));
    return rtl
        ? (row.right - thing.right, row.right - thing.left)
        : (thing.left - row.left, thing.right - row.left);
  }

  testWidgets('each stands in the middle of its place, the first at the start',
      (WidgetTester tester) async {
    await showPart(tester, _row(<double>[60, 40, 40]));

    expect(reach(tester, 0), (0, 60));
    expect(reach(tester, 1), (180, 220));
    expect(reach(tester, 2), (250, 290));
  });

  testWidgets('and from the right in Arabic', (WidgetTester tester) async {
    await showPart(tester, _row(<double>[60, 40, 40]), language: 'ar');

    expect(reach(tester, 0, rtl: true), (0, 60));
    expect(reach(tester, 1, rtl: true), (180, 220));
    expect(reach(tester, 2, rtl: true), (250, 290));
  });

  testWidgets('neighbours make room for each other inside the row',
      (WidgetTester tester) async {
    await showPart(tester, _row(<double>[100, 90, 80]));

    expect(reach(tester, 2), (220, 300));
    expect(reach(tester, 1), (122, 212));
    expect(reach(tester, 0), (0, 100));
  });

  testWidgets('what is too wide for the row shares it evenly',
      (WidgetTester tester) async {
    await showPart(tester, _row(<double>[200, 200, 200]));

    for (int index = 0; index < 3; index++) {
      final (double start, double end) = reach(tester, index);
      expect(end - start, closeTo(284 / 3, .01));
    }
    expect(reach(tester, 2).$2, closeTo(300, .01));
  });

  testWidgets('the counts of a stock stand under their own part of the bar',
      (WidgetTester tester) async {
    await showPart(tester, _levels(), isStill: true);

    final Rect bar = tester.getRect(find.byType(LavkooLevelsWidget));
    // Of 300, the part that is low reaches from 203 to 247 and the one that is out from 251 to 295.
    expect(tester.getCenter(find.text('Low')).dx - bar.left,
        inInclusiveRange(203, 247));
    expect(tester.getCenter(find.text('Out')).dx - bar.left,
        inInclusiveRange(251, 295));
    expect(tester.getSize(find.byType(InkWell).last).width,
        greaterThanOrEqualTo(LavkooShape.touch));
  });

  testWidgets('and a part without a product keeps its count beside the last',
      (WidgetTester tester) async {
    await showPart(tester, _levels(soldOut: 0), isStill: true);

    final Rect bar = tester.getRect(find.byType(LavkooLevelsWidget));
    expect(tester.getRect(find.text('Out')).right,
        lessThanOrEqualTo(bar.right + .01));
    expect(tester.takeException(), isNull);
  });
}
