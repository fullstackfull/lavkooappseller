import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  testWidgets(
      'a Latin name stands at the right of an Arabic page and is read from its own left',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const SizedBox(
            width: 300,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  LavkooNameText('Lavkoo Trading Co.'),
                  LavkooNameText('شركة لافكو للتجارة'),
                ])),
        language: 'ar');

    final Text latin = tester.widget<Text>(find.text('Lavkoo Trading Co.'));
    expect(latin.textDirection, TextDirection.ltr);
    expect(latin.textAlign, TextAlign.right);
    final Text arabic = tester.widget<Text>(find.text('شركة لافكو للتجارة'));
    expect(arabic.textDirection, TextDirection.rtl);
  });

  testWidgets('an Arabic name stands at the left of an English page',
      (WidgetTester tester) async {
    await showPart(tester, const LavkooNameText('شركة لافكو للتجارة'));

    final Text arabic = tester.widget<Text>(find.text('شركة لافكو للتجارة'));
    expect(arabic.textDirection, TextDirection.rtl);
    expect(arabic.textAlign, TextAlign.left);
  });

  test('a number at the end of a name keeps to the word before it', () {
    expect(lavkooProductName('عطر الورد 50 ml '), 'عطر الورد\u00A050\u00A0ml');
    expect(lavkooProductName('Rouge 214'), 'Rouge\u00A0214');
    expect(lavkooProductName('Rouge'), 'Rouge');
    expect(lavkooProductName(null), '');
  });

  test('what the server names between marks is set apart with them', () {
    expect(lavkooQuotesApart('نفد «Rouge 214» من المخزن'),
        'نفد «\u2068Rouge 214\u2069» من المخزن');
    expect(lavkooQuotesApart('لا شيء'), 'لا شيء');
  });

  testWidgets('an amount is read from the left on both pages',
      (WidgetTester tester) async {
    for (final String language in <String>['ar', 'en']) {
      await showPart(tester, const LavkooFigureText('-1,284.50SAR'),
          language: language);

      final RichText amount = tester.widget<RichText>(find.descendant(
          of: find.byType(LavkooFigureText), matching: find.byType(RichText)));
      expect(amount.textDirection, TextDirection.ltr);
      expect(amount.text.toPlainText(), '-1,284.50SAR');
    }
  });
}
