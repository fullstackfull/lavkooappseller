import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_day_bars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_skyline_widget.dart';

import '../support/a_part_of_the_kit.dart';

/// Seven days, the last of which has not come yet.
const List<String> _days = <String>[
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

List<LavkooBar> get _week => <LavkooBar>[
      for (final (int day, String name) in _days.indexed)
        LavkooBar(
            value: day == 6 ? null : day + 1,
            spoken: '$name: ${day + 1} orders',
            name: name.substring(0, 2)),
    ];

class _AWeek extends StatefulWidget {
  const _AWeek({super.key, this.isSkyline = false, this.onLetGo});

  final bool isSkyline;
  final VoidCallback? onLetGo;

  @override
  State<_AWeek> createState() => _AWeekState();
}

class _AWeekState extends State<_AWeek> {
  int chosen = 5;

  @override
  Widget build(BuildContext context) => widget.isSkyline
      ? LavkooSkylineWidget(
          label: 'Orders',
          bars: _week,
          chosen: chosen,
          onChosen: (int day) => setState(() => chosen = day),
          onLetGo: widget.onLetGo)
      : LavkooDayBarsWidget(
          label: 'Orders',
          bars: _week,
          chosen: chosen,
          onChosen: (int day) => setState(() => chosen = day),
          onLetGo: widget.onLetGo);
}

void main() {
  int chosenIn(WidgetTester tester) =>
      tester.state<_AWeekState>(find.byType(_AWeek)).chosen;

  for (final bool isSkyline in <bool>[false, true]) {
    group(isSkyline ? 'a skyline' : 'a row of bars', () {
      testWidgets('begins where the reader begins',
          (WidgetTester tester) async {
        for (final (String language, bool isFirstAtTheLeft) in <(String, bool)>[
          ('en', true),
          ('ar', false)
        ]) {
          await showPart(tester,
              _AWeek(key: ValueKey<String>(language), isSkyline: isSkyline),
              language: language);
          await tester.pumpAndSettle();
          final Rect chart = tester.getRect(find.byType(_AWeek));

          await tester.tapAt(Offset(
              isFirstAtTheLeft ? chart.left + 9 : chart.right - 9,
              chart.top + 40));
          await tester.pumpAndSettle();
          expect(chosenIn(tester), 0, reason: language);
        }
      });

      testWidgets('is felt once for every day the finger passes',
          (WidgetTester tester) async {
        final List<String> felt = feltSince(tester);
        int letGo = 0;
        await showPart(
            tester, _AWeek(isSkyline: isSkyline, onLetGo: () => letGo++));
        await tester.pumpAndSettle();
        final Rect chart = tester.getRect(find.byType(_AWeek));

        final TestGesture finger =
            await tester.startGesture(Offset(chart.left + 9, chart.top + 40));
        for (int step = 0; step < 34; step++) {
          await finger.moveBy(const Offset(10, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await tester.pumpAndSettle();

        expect(chosenIn(tester), 5, reason: 'Saturday has not come yet');
        expect(felt, List<String>.filled(6, 'selectionClick'));
        expect(letGo, 1);
      });

      testWidgets('is walked through day by day by a screen reader',
          (WidgetTester tester) async {
        final SemanticsHandle hearing = tester.ensureSemantics();
        await showPart(tester, _AWeek(isSkyline: isSkyline));
        await tester.pumpAndSettle();
        final SemanticsFinder chart = find.semantics.byLabel('Orders');

        expect(chart.evaluate().single.value, 'Friday: 6 orders');
        expect(chart.evaluate().single.getSemanticsData().increasedValue, '',
            reason: 'there is no day after the last');

        tester.semantics.decrease(chart);
        await tester.pump();
        expect(chart.evaluate().single.value, 'Thursday: 5 orders');
        expect(
            chart
                .evaluate()
                .single
                .getSemanticsData()
                .hasAction(SemanticsAction.increase),
            isTrue);
        hearing.dispose();
      });

      testWidgets('stands there at once where the phone asks for less movement',
          (WidgetTester tester) async {
        await showPart(tester, _AWeek(isSkyline: isSkyline), isStill: true);

        expect(tester.hasRunningAnimations, isFalse);
      });
    });
  }
}
