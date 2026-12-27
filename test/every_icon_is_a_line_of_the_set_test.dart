import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The icon font of the app draws the names listed in tool/icon_font/icons.json as lines of one set.
/// Any other name would still appear, in another hand than its neighbours.
void main() {
  test('every icon the app uses belongs to the set', () {
    final Map<String, dynamic> lines =
        jsonDecode(File('tool/icon_font/icons.json').readAsStringSync())
            as Map<String, dynamic>;
    final Set<String> drawn = <String>{
      for (final dynamic names in lines.values)
        ...(names as List<dynamic>).cast<String>(),
    };
    final RegExp name = RegExp(r'\bIcons\.([a-z_0-9]+)');
    final Set<String> strangers = <String>{
      for (final FileSystemEntity file
          in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final RegExpMatch found
              in name.allMatches(file.readAsStringSync()))
            if (!drawn.contains(found[1])) '${file.path}: ${found[0]}',
    };

    expect(strangers, isEmpty,
        reason: 'name them in tool/icon_font/icons.json and draw the font '
            'again, as tool/icon_font/README.md says');
  });
}
