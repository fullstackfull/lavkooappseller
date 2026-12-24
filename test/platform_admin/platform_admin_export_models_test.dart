import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';

import 'support/fixtures.dart';

/// The two shapes of the export: the proof the server wants before it will make
/// a file, and the file itself. Both are written by hand from the contract
/// (`GCC-20-PLATFORM-ADMIN-API.md`, `POST /auth/step-up` and
/// `GET /exports/orders`), see `support/fixtures.dart`.
void main() {
  PlatformExportFile fileOf(String name) =>
      PlatformExportFile(name: fixtureFileName(name), text: rawFixture(name));

  group('the second factor proved again', () {
    test('says until when it counts', () {
      final PlatformStepUp proof =
          PlatformStepUp.fromJson(fixtureData('step_up_fresh'));

      expect(proof.freshUntil, DateTime.utc(2026, 11, 17, 9, 5));
      expect(proof.reason, isNull,
          reason: 'a code was read, so there is no reason no code was read');
    });

    test('says so when there was nothing to prove, and names no moment', () {
      final PlatformStepUp proof =
          PlatformStepUp.fromJson(fixtureData('step_up_not_required'));

      expect(proof.reason, 'second_factor_not_required');
      expect(proof.freshUntil, isNull,
          reason:
              'a server that asks for no second factor has nothing to stop counting');
    });
  });

  group("one market's orders, as the file that left the platform", () {
    test('is named by the server and not by what the app asked for', () {
      expect(fileOf('export_orders_sa').name,
          'lavkoo-orders-sa-2026-10-19-to-2026-11-17.csv');
    });

    test('says who took it, of which market, over which window and when', () {
      expect(fileOf('export_orders_sa').watermark, <String>[
        'LAVKOO platform export',
        'operator: 4 Admin 0GFmZ',
        'market: SA',
        'window: 2026-10-19 to 2026-11-17',
        'taken_at: 2026-11-17T09:00:00Z',
      ]);
    });

    test('counts its rows, and a market that sold nothing is zero', () {
      expect(fileOf('export_orders_sa').rowCount, 3);
      expect(fileOf('export_orders_kw_none').rowCount, 0,
          reason:
              'a watermark and a header row and nothing else: a real zero, not a failure');
      expect(fileOf('export_orders_kw_none').watermark, hasLength(5),
          reason: 'the empty file still says who took it');
    });

    test('holds the seven columns of the contract and no eighth', () {
      final List<String> lines =
          const LineSplitter().convert(rawFixture('export_orders_sa'));
      final String header =
          lines.firstWhere((String line) => !line.startsWith('#'));

      expect(header,
          'order_id,placed_on,status,market,legal_entity_id,currency,amount');
    });

    test('carries no customer: no name, address, telephone or e-mail', () {
      for (final String name in <String>[
        'export_orders_sa',
        'export_orders_kw_none'
      ]) {
        final String text = rawFixture(name);

        expect(text, isNot(contains('@')), reason: '$name: an e-mail address');
        expect(text, isNot(matches(RegExp(r'\+\d{6}'))),
            reason: '$name: a telephone number');
        expect(
            const LineSplitter()
                .convert(text)
                .where((String line) => !line.startsWith('#'))
                .skip(1)
                // Seven columns and no more, so no eighth field of anything
                // else can have been added to a row.
                .every((String row) => row.split(',').length == 7),
            isTrue,
            reason: '$name: a row with something other than seven fields');
      }
    });

    test('measures itself in bytes, for the sentence that says how large it is',
        () {
      final PlatformExportFile file = fileOf('export_orders_sa');

      expect(file.byteLength, utf8.encode(file.text).length);
      expect(file.byteLength,
          greaterThan(fileOf('export_orders_kw_none').byteLength));
    });

    test('reads a file with no watermark at all as rows after its header', () {
      const PlatformExportFile bare = PlatformExportFile(
        name: null,
        text: 'order_id,placed_on\n1,2026-11-16\n2,2026-11-17\n',
      );

      expect(bare.watermark, isEmpty);
      expect(bare.rowCount, 2);
    });

    test('reads a file that is only a watermark as no rows', () {
      const PlatformExportFile nothing = PlatformExportFile(
        name: null,
        text: '# LAVKOO platform export\n# market: SA\n',
      );

      expect(
          nothing.watermark, <String>['LAVKOO platform export', 'market: SA']);
      expect(nothing.rowCount, 0,
          reason: 'there is no header row, so there is nothing after one');
    });
  });
}
