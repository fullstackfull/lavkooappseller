import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final String language in <String>['ar', 'en']) {
    final Map<String, dynamic> words =
        jsonDecode(File('assets/language/$language.json').readAsStringSync())
            as Map<String, dynamic>;

    test('$language: every tax type an order can carry has words of its own',
        () {
      for (final String kind in <String>[
        'order_wise',
        'product_wise',
        'category_wise',
        'no_tax'
      ]) {
        expect(words[kind], isNotNull, reason: kind);
        expect(words[kind], isNot(kind));
      }
    });
  }
}
