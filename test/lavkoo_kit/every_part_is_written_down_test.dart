import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A part nobody can find is built a second time. The page that says what the kit has names every part
/// that can be put on a page and every function a page can call.
void main() {
  test('the page about the design names every part of the kit', () {
    final String page = File('docs/design-system.md').readAsStringSync();
    final RegExp part = RegExp(
        r'^(?:class (Lavkoo\w+Widget)\b|\w[\w<>?]* ((?:show|pick)?[lL]avkoo\w+)(?:<\w+>)?\()',
        multiLine: true);

    final List<String> unnamed = <String>[
      for (final File file in Directory('lib/common/basewidgets/lavkoo')
          .listSync()
          .whereType<File>())
        for (final RegExpMatch found
            in part.allMatches(file.readAsStringSync()))
          if (!RegExp('\\b${found[1] ?? found[2]}\\b').hasMatch(page))
            '${found[1] ?? found[2]} (${file.uri.pathSegments.last})',
    ];

    expect(unnamed, isEmpty);
  });
}
