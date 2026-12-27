import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart'
    show Translations;
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart'
    show Language;
import 'package:syriacosmeticsmanger/localization/served_words.dart';

import 'support/a_page_with_words.dart';

void main() {
  testWidgets(
      'the languages and units of the product form are written in Arabic, and an unknown one as it came',
      (WidgetTester tester) async {
    late BuildContext page;
    await openWithWords(tester, Builder(builder: (BuildContext context) {
      page = context;
      return const SizedBox();
    }));

    expect(ServedWords.ofLanguage('english', page), 'الإنجليزية');
    expect(ServedWords.ofLanguage('Arabic', page), 'العربية');
    expect(ServedWords.ofLanguage('Kurdish', page), 'Kurdish');
    for (final String unit in <String>[
      'kg',
      'pc',
      'gms',
      'ltrs',
      'pair',
      'oz',
      'lb'
    ]) {
      expect(ServedWords.ofUnit(unit, page), isNot(contains(RegExp('[a-z]'))),
          reason: unit);
    }
    expect(ServedWords.ofUnit('carton', page), 'carton');
  });

  testWidgets(
      'the page of a product names its languages in the language of the app',
      (WidgetTester tester) async {
    await openWithWords(
        tester,
        Scaffold(
            body: TitleAndDescriptionWidget(
          translations: <Translations>[
            Translations(locale: 'en', key: 'name', value: 'Lip colour guide')
          ],
          languageList: <Language>[
            Language(code: 'en', name: 'english'),
            Language(code: 'sa', name: 'Arabic')
          ],
          productModel: null,
        )));

    expect(find.text('الإنجليزية'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('english'), findsNothing);
  });
}
