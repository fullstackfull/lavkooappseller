import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';

import '../tool/check_published_minimum.dart';

/// `tool/check_published_minimum.dart` is started by hand against a platform. Here it reads saved answers, and it is held to the
/// answer the login screen itself gives.
void main() {
  Map<String, dynamic> config(Object? android, Object? ios) =>
      <String, dynamic>{
        'seller_app_version_control': <String, dynamic>{
          'for_android': android,
          'for_ios': ios
        }
      };

  test('it says of every published minimum what the login screen says', () {
    for (final (String?, int?) published in <(String?, int?)>[
      ('16.2.2', 1),
      ('16.2.3', 1),
      ('16.3', 1),
      ('17.0.0', 0),
      ('17.0.0', null),
      ('', 1),
      (null, 1),
      ('16.2', 1),
    ]) {
      final (String? version, int? status) = published;
      final MinimumReading reading = readPublishedMinimum(
          config(<String, dynamic>{'version': version, 'status': status}, null),
          shipped: '16.2.2');

      expect(
          reading.letIn,
          !AppVersion.refusesEntryUntilUpdated(
              minimumVersion: version,
              publishedStatus: status,
              installedVersion: '16.2.2'),
          reason: '$published');
    }
  });

  test('it prints both values for both platforms, and one refusal is enough',
      () {
    final MinimumReading reading = readPublishedMinimum(
        config(<String, dynamic>{'version': '16.2.0', 'status': 1},
            <String, dynamic>{'version': '16.4.0', 'status': 1}),
        shipped: '16.2.2');

    expect(reading.lines, <String>[
      'Android: this version 16.2.2, published minimum 16.2.0, switch on: let in',
      'iOS: this version 16.2.2, published minimum 16.4.0, switch on: REFUSED',
    ]);
    expect(reading.letIn, isFalse);
  });

  test('an answer without the control is not read as permission', () {
    expect(() => readPublishedMinimum(<String, dynamic>{}, shipped: '16.2.2'),
        throwsFormatException);
    expect(() => readPublishedMinimum('<html>', shipped: '16.2.2'),
        throwsFormatException);
  });

  test('the shipped version is the one of pubspec.yaml, without its build', () {
    expect(shippedVersion('name: x\nversion: 16.2.2+7\n'), '16.2.2');
    expect(shippedVersion(File('pubspec.yaml').readAsStringSync()), isNotEmpty);
  });
}
