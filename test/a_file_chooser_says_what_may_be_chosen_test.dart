import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// An iPhone opens no chooser for "custom" without the kinds of files, and the kinds that are refused are no list of what may be chosen.
void main() {
  test('every chooser of files opens: it names the kinds it takes or takes any',
      () {
    final List<String> wrong = <String>[];

    for (final FileSystemEntity file
        in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final String code = file.readAsStringSync();
      for (final RegExpMatch call
          in RegExp(r'\.pickFiles\(([\s\S]*?)\);').allMatches(code)) {
        final String asked = call.group(1)!;
        if (asked.contains('FileType.custom') &&
            !asked.contains('allowedExtensions:'))
          wrong.add('${file.path}: no kinds');
        if (asked.toLowerCase().contains('disallowed'))
          wrong.add('${file.path}: the refused kinds');
      }
    }

    expect(wrong, isEmpty);
  });
}
