import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';

import '../support/a_part_of_the_kit.dart';

const Map<int, String> _periods = <int, String>{
  7: '7 days',
  30: '30 days',
  92: '92 days',
};

void main() {
  group('segments', () {
    testWidgets('tell which one is lit, and answer the hand',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      final List<String> felt = feltSince(tester);
      final List<int> chosen = <int>[];
      await showPart(
          tester,
          LavkooSegmentsWidget<int>(
              segments: _periods, chosen: 30, onChosen: chosen.add));

      expect(
          tester.getSemantics(find.text('30 days')),
          isSemantics(
              isSelected: true, hasSelectedState: true, isButton: true));
      await tester.tap(find.text('30 days'));
      await tester.tap(find.text('92 days'));
      expect(chosen, <int>[92]);
      expect(felt, <String>['selectionClick']);
      hearing.dispose();
    });

    testWidgets('light none where another period was asked for',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await showPart(
          tester,
          LavkooSegmentsWidget<int>(
              segments: _periods, chosen: 45, onChosen: (_) {}));

      for (final String word in _periods.values) {
        expect(tester.getSemantics(find.text(word)),
            isSemantics(isSelected: false, hasSelectedState: true));
      }
      expect(tester.takeException(), isNull);
      hearing.dispose();
    });
  });

  group('a row of choices', () {
    Widget states(int chosen) => LavkooChoicesWidget<int>(
          choices: <int, String>{
            for (int state = 0; state < 9; state++)
              state: 'State number $state',
          },
          counts: const <int, int>{0: 4, 8: 0},
          chosen: chosen,
          onChosen: (_) {},
        );

    for (final String language in <String>['en', 'ar']) {
      testWidgets('has the chosen one in sight, in $language',
          (WidgetTester tester) async {
        for (final int chosen in <int>[8, 0, 4]) {
          await showPart(tester, states(chosen), language: language);
          await tester.pumpAndSettle();

          final Rect chip = tester.getRect(find.text('State number $chosen'));
          expect(chip.left, greaterThanOrEqualTo(0), reason: '$chosen');
          expect(chip.right, lessThanOrEqualTo(390), reason: '$chosen');
        }
      });
    }

    testWidgets('says how many wait behind each, none too',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await showPart(tester, states(0));

      expect(find.bySemanticsLabel('State number 0, 4'), findsOneWidget);
      expect(find.bySemanticsLabel('State number 8, 0'), findsOneWidget);
      expect(find.bySemanticsLabel('State number 5'), findsOneWidget);
      hearing.dispose();
    });
  });
}
