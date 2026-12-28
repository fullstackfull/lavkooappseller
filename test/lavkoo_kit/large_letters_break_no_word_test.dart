import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/light_theme.dart';

/// A phone that writes large is still read word by word: no name is broken inside a word, and no choice is written much
/// smaller than the one beside it.
void main() {
  Future<void> show(WidgetTester tester, Widget body, {double grown = 1.3}) =>
      tester.pumpWidget(MaterialApp(
        theme: light,
        home: MediaQuery(
          data: MediaQueryData(
              size: const Size(360, 740), textScaler: TextScaler.linear(grown)),
          child: body,
        ),
      ));

  testWidgets('the name of a page keeps its words whole beside wide buttons',
      (WidgetTester tester) async {
    await show(
        tester,
        const Scaffold(
          appBar: LavkooPageBarWidget(
              name: 'Reservations', offers: SizedBox(width: 160, height: 44)),
        ));
    final Text name = tester.widget<Text>(find.text('Reservations'));
    final double room = tester.getSize(find.text('Reservations')).width;

    expect(
        LavkooLetters.widestWord(tester.element(find.text('Reservations')),
            <String>['Reservations'], name.style!),
        lessThanOrEqualTo(room + 1));
    expect(tester.takeException(), isNull);
  });

  Future<List<double>> widths(WidgetTester tester, double grown) async {
    await show(
        tester,
        Scaffold(
          body: LavkooSegmentsWidget<int>(
            segments: const <int, String>{0: 'Shop', 1: 'Payment information'},
            chosen: 0,
            onChosen: (_) {},
          ),
        ),
        grown: grown);
    return tester
        .widgetList<Expanded>(find.byType(Expanded))
        .map((Expanded share) => share.flex.toDouble())
        .toList();
  }

  testWidgets(
      'a long choice has more of the width only where letters are large',
      (WidgetTester tester) async {
    final List<double> usual = await widths(tester, 1);
    expect(usual.first, usual.last);

    final List<double> large = await widths(tester, 1.3);
    expect(large.last, greaterThan(large.first * 1.5));
  });
}
