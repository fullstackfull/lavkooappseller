import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';

import 'support/a_page_with_words.dart';

void main() {
  testWidgets('the languages and units of the product form are written in Arabic, and an unknown one as it came', (WidgetTester tester) async {
    late BuildContext page;
    await openWithWords(tester, Builder(builder: (BuildContext context) {
      page = context;
      return const SizedBox();
    }));

    expect(ServedWords.ofLanguage('english', page), 'الإنجليزية');
    expect(ServedWords.ofLanguage('Arabic', page), 'العربية');
    expect(ServedWords.ofLanguage('Kurdish', page), 'Kurdish');
    for (final String unit in <String>['kg', 'pc', 'gms', 'ltrs', 'pair', 'oz', 'lb']) {
      expect(ServedWords.ofUnit(unit, page), isNot(contains(RegExp('[a-z]'))), reason: unit);
    }
    expect(ServedWords.ofUnit('carton', page), 'carton');
  });
}
