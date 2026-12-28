import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// The platform admin app shows money only as the server wrote it: a string, beside its own currency, in the market it was
/// taken in. It never computes an amount, converts one, or adds two, whether of two currencies or of two markets.
///
/// Three ways to break that are closed here: a helper that formats money cannot be used, a model has no place to keep an
/// amount as a number, and a screen shows no amount but the ones the server sent as sales.
void main() {
  final List<File> sources = Directory('lib/features/platform_admin')
      .listSync(recursive: true)
      .whereType<File>()
      .where((File file) => file.path.endsWith('.dart'))
      .toList();

  String codeOf(File file) =>
      file.readAsLinesSync().where((String line) => !line.trimLeft().startsWith('//')).join('\n');

  group('in the source', () {
    test('no helper that turns a number into money is used', () {
      final RegExp money = RegExp(
          r'PriceConverter|price_converter|NumberFormat\.(currency|simpleCurrency|compactCurrency|compactSimpleCurrency)|convertPrice|currencySymbol|toStringAsFixed|\.symbol\b|exchangeRate|SplashController');

      expect(sources.where((File file) => money.hasMatch(codeOf(file))).map((File file) => file.path), isEmpty);
    });

    test(
        'the models have nowhere to keep a fraction, which is what an amount is, and the controller and screens work in whole counts',
        () {
      final RegExp fraction = RegExp(r'\bdouble\b|\bDecimal\b|\bBigInt\b');

      expect(
        sources
            .where((File file) => file.path.contains('/domain/') || file.path.contains('/controllers/'))
            .where((File file) => fraction.hasMatch(codeOf(file)))
            .map((File file) => file.path),
        isEmpty,
      );
    });

    test('a number is read from the answer only as a whole one', () {
      final String json = codeOf(File('lib/features/platform_admin/domain/models/platform_admin_json.dart'));

      expect(json, isNot(contains('double.')));
      expect(json, contains('int.tryParse'));
      expect(json, isNot(contains('toDouble')));
    });

    test('an amount of the sales of a market is a string, and no member adds two', () {
      final String sales = codeOf(File('lib/features/platform_admin/domain/models/platform_admin_sales_models.dart'));

      expect(sales, contains('typedef PlatformMoney = String?;'));
      expect(RegExp(r'final\s+(\S+)\s+gross;').allMatches(sales).map((RegExpMatch match) => match.group(1)).toSet(),
          <String?>{'PlatformMoney'});
      expect(sales, isNot(matches(RegExp(r'\.fold|\.reduce|\.parse|\s\+\s'))));
    });
  });

  group('on the screen', () {
    late FakePlatformAdminService service;
    late PlatformAdminController controller;

    setUp(() async {
      service = FakePlatformAdminService();
      controller = PlatformAdminController(platformAdminServiceInterface: service);
      service.onRestore = () async => PlatformAdminResult<PlatformAdminProfile?>.success(ownerProfile());
      await controller.restoreSession();
    });

    Future<List<String>> textsOfOverview(WidgetTester tester, Map<String, dynamic> body) async {
      service.onOverview = (String market, int? windowDays) async =>
          PlatformAdminResult<PlatformOverviewModel>.success(PlatformOverviewModel.fromJson(body));
      await controller.loadOverview();
      PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.tallPhone);
      await tester.pumpWidget(await PlatformAdminHarness.app(tester,
          home: const Scaffold(body: PlatformAdminOverviewScreen()), controller: controller));
      await tester.pump();
      return PlatformAdminHarness.texts(tester);
    }

    /// What the server sends once orders record their currency: each market's own, one of them in two currencies.
    Map<String, dynamic> answerWithSales() {
      final Map<String, dynamic> body = fixtureData('overview_owner_all');
      Map<String, dynamic> row(String currency, String gross) => <String, dynamic>{
            'currency': currency,
            'legal_entity_id': 1,
            'legal_entity': 'Lavkoo Trading',
            'orders': 5,
            'gross': gross,
          };
      Map<String, dynamic> sales(List<Map<String, dynamic>> rows, {int unpriced = 0}) => <String, dynamic>{
            'by_currency': rows,
            'unpriced': <String, dynamic>{'orders': unpriced, 'reason': 'order_currency_not_recorded'},
            'combined': null,
            'reason': 'no_conversion_rule_recorded',
          };
      final Map<String, List<Map<String, dynamic>>> sold = <String, List<Map<String, dynamic>>>{
        'SA': <Map<String, dynamic>>[row('SAR', '1234567.89')],
        'KW': <Map<String, dynamic>>[row('KWD', '90.125'), row('SAR', '10.00')],
      };
      for (final Map<String, dynamic> market in (body['markets'] as List).cast<Map<String, dynamic>>()) {
        market['sales'] = sales(sold[market['market']] ?? <Map<String, dynamic>>[]);
        market['revenue'] = 4242424.24;
      }
      (body['unattributed'] as Map<String, dynamic>)['sales'] = sales(<Map<String, dynamic>>[], unpriced: 3);
      return body;
    }

    testWidgets('an amount is shown digit for digit with its thousands set apart beside its own currency, and no other figure is one',
        (WidgetTester tester) async {
      final List<String> texts = await textsOfOverview(tester, answerWithSales());

      expect(
          texts.where((String text) => RegExp(r'\d[.,]\d').hasMatch(text)).map((String text) => text.replaceAll(RegExp('[\u2066\u2069]'), '')),
          <String>['SAR 1,234,567.89', 'KWD 90.125', 'SAR 10.00']);
      expect(texts.where((String text) => text.contains('4242424')), isEmpty,
          reason: 'a member the app does not know is not shown');
    });

    testWidgets('two amounts are never added: not of two currencies, and not of one currency in two markets',
        (WidgetTester tester) async {
      final String everything = (await textsOfOverview(tester, answerWithSales())).join(' | ');

      for (final String sum in <String>['1234577.89', '1234658', '1234668', '100.12']) {
        expect(everything, isNot(contains(sum)), reason: sum);
      }
    });

    testWidgets('a market that sold nothing says so, and orders without a currency are counted and given no amount',
        (WidgetTester tester) async {
      final List<String> texts = await textsOfOverview(tester, answerWithSales());

      expect(texts.where((String text) => text == 'Nothing was sold in this period.'), hasLength(4));
      expect(texts.where((String text) => text == 'Orders with no currency recorded'), hasLength(1));
      expect(texts, contains('3'));
    });

    testWidgets('where the platform records no currency there is a reason and no amount', (WidgetTester tester) async {
      final List<String> texts = await textsOfOverview(tester, fixtureData('overview_owner_all'));

      expect(
          texts.where((String text) => text == 'Sales are not shown: orders do not record their currency yet.'), hasLength(7));
      expect(texts.where((String text) => RegExp(r'\d+[.,]\d+').hasMatch(text)), isEmpty);
      expect(texts.where((String text) => RegExp(r'(?<![\d:])\d{5,}').hasMatch(text)), isEmpty);
    });

    testWidgets('the currency of a market is shown as a label of the market, never beside a count',
        (WidgetTester tester) async {
      final List<String> texts = await textsOfOverview(tester, fixtureData('overview_owner_all'));

      expect(texts.where((String text) => <String>{'SAR', 'AED', 'KWD', 'QAR', 'BHD', 'OMR'}.contains(text)),
          hasLength(6));
      expect(
          texts
              .where((String text) => RegExp(r'\d').hasMatch(text) && RegExp('SAR|AED|KWD|QAR|BHD|OMR').hasMatch(text)),
          isEmpty);
    });

    testWidgets('no figure of one market is added to another\'s: not the orders and not the backlog',
        (WidgetTester tester) async {
      final Map<String, dynamic> body = fixtureData('overview_owner_all');
      final PlatformOverviewModel overview = PlatformOverviewModel.fromJson(body);
      final Iterable<int> orders = overview.markets.map((PlatformMarketOverview market) => market.figures.orders.total);
      final int ofMarkets = orders.reduce((int left, int right) => left + right);
      final int withBucket = ofMarkets + overview.unattributed!.figures.orders.total;
      final int backlog = overview.markets
          .map((PlatformMarketOverview market) => market.figures.pendingFulfilment)
          .reduce((int left, int right) => left + right);

      final List<String> texts = await textsOfOverview(tester, body);

      for (final int sum in <int>{ofMarkets, withBucket, backlog}) {
        expect(texts.where((String text) => text == '$sum'), isEmpty,
            reason: 'a text that is only $sum would be a total across markets');
      }
      expect(<int>{ofMarkets, withBucket, backlog}, <int>{9, 13, 6},
          reason: 'the sums the test looks for are the ones of this answer');
    });
  });
}
