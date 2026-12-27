import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'no word of the app names the dollar: the money of a page is the money of its market',
      () {
    for (final String language in <String>['ar', 'en']) {
      final Map<String, dynamic> words =
          jsonDecode(File('assets/language/$language.json').readAsStringSync())
              as Map<String, dynamic>;

      expect(
          words.entries
              .where((MapEntry<String, dynamic> word) =>
                  '${word.value}'.contains(r'$'))
              .map((MapEntry<String, dynamic> word) => word.key),
          isEmpty,
          reason: language);
    }
  });
}
