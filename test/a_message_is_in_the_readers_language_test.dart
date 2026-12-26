import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Two rules read off the source, because no screen shows them being broken: a message the app flashes comes from its language files, and the code of a
/// currency is never read as an amount.
void main() {
  final Iterable<File> sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((File file) => file.path.endsWith('.dart'));

  List<String> breaking(RegExp rule) => <String>[
        for (final File file in sources)
          for (final RegExpMatch match
              in rule.allMatches(file.readAsStringSync()))
            '${file.path}: ${match[0]}',
      ];

  test('a message that is flashed is not written in the code', () {
    expect(
        breaking(RegExp(
            r'''(showCustomSnackBarWidget\(\s*|SnackBar\(\s*content:\s*Text\(\s*)['"][A-Z][^'"]*''')),
        isEmpty);
  });

  test('a currency code is not parsed as a number', () {
    expect(breaking(RegExp(r'tryParse\([^;]*AmountCurrency')), isEmpty);
  });
}
