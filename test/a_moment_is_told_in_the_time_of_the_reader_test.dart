import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';

/// The server says when something happened in UTC. A page that writes or groups by it as it came is hours away from the page that converts it, and in the
/// Gulf an order of the first hours of a day stood under the day before.
///
///   TZ=Asia/Riyadh flutter test test/a_moment_is_told_in_the_time_of_the_reader_test.dart
void main() {
  test(
      'no page reads the moment something was made without turning it into the time of the reader',
      () {
    final RegExp made =
        RegExp(r'DateTime\.(?:try)?[pP]arse\([^;]*?[cC]reatedAt[^;]*;');
    final RegExp turnedByTheHelper = RegExp(r'DateConverter\.\w+\(\s*DateTime');
    final List<String> untouched = <String>[
      for (final FileSystemEntity file
          in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.contains('/domain/'))
          for (final RegExpMatch one
              in made.allMatches(file.readAsStringSync()))
            if (!one[0]!.contains('toLocal()') &&
                !turnedByTheHelper.hasMatch(file
                    .readAsStringSync()
                    .substring((one.start - 60).clamp(0, one.start), one.end)))
              '${file.path}: ${one[0]}',
    ];

    expect(untouched, isEmpty);
  });

  test('every way of writing a moment gives the hour of the reader', () {
    final DateTime moment = DateTime.utc(2026, 12, 13, 22, 20);
    final int hour =
        moment.toLocal().hour % 12 == 0 ? 12 : moment.toLocal().hour % 12;

    for (final String written in <String>[
      DateConverter.formatTimeDateShort(moment),
      DateConverter.localDateToIsoStringAMPMOrder(moment),
      DateConverter.reviewDate(moment),
    ]) {
      expect(written, contains('$hour:20'), reason: written);
      expect(written, startsWith('${moment.toLocal().day} '), reason: written);
    }
  });
}
