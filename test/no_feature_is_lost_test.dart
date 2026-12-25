import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/feature_inventory.dart';

/// What was moved on purpose: its name, and where it is now.
const Map<String, String> _movedTo = <String, String>{};

void main() {
  test('everything the app could do before the redesign can still be done', () {
    final Map<String, dynamic> before =
        jsonDecode(File('test/feature_baseline.json').readAsStringSync())
            as Map<String, dynamic>;
    final Inventory now = readTheApp();
    final List<String> lost = <String>[];

    before.forEach((String feature, dynamic kinds) {
      (kinds as Map<String, dynamic>).forEach((String kind, dynamic names) {
        for (final String name in (names as List<dynamic>).cast<String>()) {
          final String place = _movedTo['$feature/$kind/$name'] ?? feature;
          if (!(now[place]?[kind]?.contains(name) ?? false)) {
            lost.add('$place: the $kind "$name"');
          }
        }
      });
    });

    expect(lost, isEmpty,
        reason: 'a redesign moves things, it does not drop them');
    expect(before.length, greaterThan(40),
        reason: 'the inventory taken before the redesign is read');
  });
}
