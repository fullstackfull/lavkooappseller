import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

import '../support/a_part_of_the_kit.dart';

/// The figure that leads a page rolls to what the server or the money writer gave, and adds nothing of its own to it.
void main() {
  Finder inTheFigure(Type part) => find.descendant(
      of: find.byType(LavkooCountWidget), matching: find.byType(part));

  Text written(WidgetTester tester) =>
      tester.widget<Text>(inTheFigure(Text).first);

  bool isShown(WidgetTester tester) =>
      tester.widget<Opacity>(inTheFigure(Opacity)).opacity == 1;

  for (final String text in <String>[
    '186,252,500SYP',
    '448.875KWD',
    'SAR 1,284.50',
    '1,284.50 ر.س',
    '-12.50AED',
    '\$9.99',
    '37%',
    '0',
  ]) {
    testWidgets('"$text" stands there letter for letter',
        (WidgetTester tester) async {
      await showPart(tester, LavkooCountWidget(text));
      await tester.pump();
      await tester.pump(LavkooMotion.roll);
      await tester.pump(const Duration(milliseconds: 1));

      expect(written(tester).textSpan!.toPlainText(), text);
      expect(isShown(tester), isTrue);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('a figure that changes twice ends on the last one',
      (WidgetTester tester) async {
    await showPart(tester, const LavkooCountWidget('1,204.00SAR'));
    await tester.pumpAndSettle();
    await showPart(tester, const LavkooCountWidget('980.25SAR'));
    await tester.pump(const Duration(milliseconds: 200));
    await showPart(tester, const LavkooCountWidget('77.10SAR'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(isShown(tester), isFalse, reason: 'it is still on its way');

    await tester.pump(LavkooMotion.roll);
    await tester.pump(const Duration(milliseconds: 1));
    expect(written(tester).textSpan!.toPlainText(), '77.10SAR');
    expect(isShown(tester), isTrue);
  });

  testWidgets('is there at once where the phone asks for less movement',
      (WidgetTester tester) async {
    await showPart(tester, const LavkooCountWidget('981'), isStill: true);
    expect(isShown(tester), isTrue);

    await showPart(tester, const LavkooCountWidget('1,042'), isStill: true);
    expect(isShown(tester), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('is heard as it is written, also while it rolls',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(tester, const LavkooCountWidget('448.875KWD'),
        language: 'ar');
    await tester.pump(const Duration(milliseconds: 100));

    expect(isShown(tester), isFalse);
    expect(find.bySemanticsLabel('448.875KWD'), findsOneWidget);
    expect(written(tester).textDirection, TextDirection.ltr);
    hearing.dispose();
  });

  testWidgets('gets smaller where it has less room and is never cut',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const SizedBox(
            width: 180, child: LavkooCountWidget('186,252,500.75SYP')),
        isStill: true);

    final Rect figure = tester.getRect(inTheFigure(Text).first);
    final Rect room = tester.getRect(find.byType(LavkooCountWidget));
    expect(room.width, lessThanOrEqualTo(180));
    expect(figure.left, greaterThanOrEqualTo(room.left - .5));
    expect(figure.right, lessThanOrEqualTo(room.right + .5));
  });

  for (final (String given, String drawn) in <(String, String)>[
    ('- SAR 4.53', 'SAR -4.53'),
    ('-SAR 4.53', 'SAR -4.53'),
    ('+ SAR 7.07', 'SAR +7.07'),
    ('+ 12.500 KWD', '+ 12.500 KWD'),
    ('-5 %', '-5 %'),
  ]) {
    testWidgets('a sign in front of "$given" stands at its number',
        (WidgetTester tester) async {
      await showPart(tester, LavkooFigureText(given), language: 'ar');

      final Text figure = tester.widget<Text>(find.descendant(
          of: find.byType(LavkooFigureText), matching: find.byType(Text)));
      expect(figure.textSpan!.toPlainText(), drawn);
      expect(figure.textDirection, TextDirection.ltr);
    });
  }
}
