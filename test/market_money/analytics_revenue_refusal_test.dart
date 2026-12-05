import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';

/// What the analytics screen does with the revenue figure the server refused to produce (K-04.2).
///
/// This was the last surface of the money rule nobody had named. Every other seller figure that can span markets was already dealt with --
/// the payout screen, the ledger statement, the stock value, the order report, the product report, the daily briefing -- and the analytics
/// summary was not: `revenue` was `SUM(value)` over every `order_placed` event of the window whatever currency the order was taken in, so a
/// seller trading in Riyadh and Dubai read one money figure that was riyals plus dirhams, under no currency at all.
///
/// `AnalyticsReporting::revenueByCurrency` now withholds that figure the moment a second currency is present and gives each currency's own
/// revenue beside a reason. The fix nobody should make on this side is the obvious one of reading the refusal as zero: the model read
/// `double.tryParse('${json['revenue']}') ?? 0`, which turns a withheld figure into **revenue 0.00** -- and a zero on this card says the
/// window sold nothing, which is a claim, where a dash says there is no one figure.
void main() {
  /// A seller of one currency, which is every seller while markets are off: the figure the card has always printed, and no refusal keys
  /// anywhere in the answer.
  const String oneCurrency = '''
  {"range":"30d","range_label":"last_30_days","ranges":["today","7d","30d"],"from":"2026-10-30","to":"2026-11-29",
   "state":"ok",
   "summary":{"visitors":12,"sessions":14,"product_views":30,"cart_adds":6,"orders":3,"revenue":150.5},
   "products":[]}''';

  /// The same shop once the window holds riyals and dirhams: no combined revenue, the counts still added, each currency's own figure, and
  /// the reason.
  const String twoCurrencies = '''
  {"range":"30d","range_label":"last_30_days","ranges":["today","7d","30d"],"from":"2026-10-30","to":"2026-11-29",
   "state":"ok",
   "summary":{"visitors":12,"sessions":14,"product_views":30,"cart_adds":6,"orders":3,"revenue":null,
     "revenue_by_currency":[{"currency_code":"AED","revenue":40},{"currency_code":"SAR","revenue":100.5}],
     "revenue_refused_because":"totals_of_different_currencies_are_not_added"},
   "products":[]}''';

  Map<String, dynamic> bodyOf(String body) =>
      jsonDecode(body) as Map<String, dynamic>;

  AnalyticsSummaryModel summaryOf(String body) =>
      SellerAnalyticsModel.fromJson(bodyOf(body)).summary!;

  group('the answer the app is reading', () {
    test(
        'a one-currency answer carries no refusal KEY AT ALL, not a refusal key holding null',
        () {
      final Map<String, dynamic> summary =
          bodyOf(oneCurrency)['summary'] as Map<String, dynamic>;

      // A key that is present and null and a key that was never there are different answers, and a reader of `json['x']?.toString()`
      // cannot tell them apart afterwards -- so the dormant shape is pinned here, where it can be.
      expect(summary.containsKey('revenue_refused_because'), isFalse);
      expect(summary.containsKey('revenue_by_currency'), isFalse);
      expect(summary['revenue'], 150.5);
    });

    test(
        'a two-currency answer carries revenue present-and-null, which is the whole point',
        () {
      final Map<String, dynamic> summary =
          bodyOf(twoCurrencies)['summary'] as Map<String, dynamic>;

      expect(summary.containsKey('revenue'), isTrue,
          reason: 'present, so a client cannot read the old figure');
      expect(summary['revenue'], isNull,
          reason: 'and null, so it cannot read a sum that was never money');
      expect(summary['orders'], 3,
          reason: 'a count is a count: nothing to refuse');
    });
  });

  group('the model', () {
    test('one currency keeps every figure and every shape it had', () {
      final AnalyticsSummaryModel summary = summaryOf(oneCurrency);

      expect(summary.revenue, 150.5);
      expect(summary.hasRevenueFigure, isTrue);
      expect(summary.revenueRefused, isFalse);
      expect(summary.revenueRefusedBecause, isNull);
      expect(summary.revenueByCurrency, isEmpty);
      expect(summary.orders, 3);
    });

    test(
        'two currencies read NO revenue, and no figure is not a figure of zero',
        () {
      final AnalyticsSummaryModel summary = summaryOf(twoCurrencies);

      expect(summary.revenue, isNull);
      expect(summary.revenue, isNot(0),
          reason: 'the zero the obvious fix would have drawn');
      expect(summary.hasRevenueFigure, isFalse);
      expect(summary.revenueRefused, isTrue);
      expect(summary.revenueRefusedBecause,
          'totals_of_different_currencies_are_not_added');
    });

    test(
        'the counts survive the refusal, because a sale in Riyadh and a sale in Dubai are two sales',
        () {
      final AnalyticsSummaryModel summary = summaryOf(twoCurrencies);

      expect(summary.orders, 3);
      expect(summary.sessions, 14);
      expect(summary.visitors, 12);
      expect(summary.productViews, 30);
      expect(summary.cartAddRate, closeTo(6 / 30, 0.0001));
    });

    test(
        'each currency keeps its own real figure, in the order the server listed them',
        () {
      final AnalyticsSummaryModel summary = summaryOf(twoCurrencies);

      expect(summary.revenueByCurrency.map((group) => group.currencyCode),
          <String>['AED', 'SAR']);
      expect(summary.revenueByCurrency.first['revenue'], 40);
      expect(summary.revenueByCurrency.last['revenue'], 100.5);
      // 40 + 100.5 is the figure the server refuses to give, so it must not be anywhere in what the app holds either.
      expect(
          summary.revenueByCurrency.map((group) => group['revenue']).toList(),
          isNot(contains(140.5)));
    });

    test(
        'a summary with no revenue key at all reads no revenue, and refuses nothing',
        () {
      final AnalyticsSummaryModel summary =
          AnalyticsSummaryModel.fromJson(<String, dynamic>{});

      expect(summary.revenue, isNull);
      expect(summary.revenueRefused, isFalse);
      expect(summary.revenueByCurrency, isEmpty);
      expect(summary.orders, 0);
    });

    test('a malformed breakdown is no breakdown, never a breakdown of zeros',
        () {
      final AnalyticsSummaryModel summary =
          AnalyticsSummaryModel.fromJson(<String, dynamic>{
        'revenue': null,
        'revenue_by_currency': 'not a list',
        'revenue_refused_because':
            'totals_of_different_currencies_are_not_added',
      });

      expect(summary.revenueByCurrency, isEmpty);
      expect(summary.revenueRefused, isTrue,
          reason: 'the refusal still holds: there is still no one figure');
    });
  });

  group('by reading the source', () {
    /// The screen with its comments stripped and every run of whitespace flattened to one space.
    ///
    /// Flattened on purpose: `dart format` wraps at 80 columns and the style it picks depends on the package's language version, so an
    /// assertion written against one line break goes red the day the other style is used -- which says nothing about whether the screen
    /// still refuses to draw a refusal as money.
    String codeOf(String path) => File(path)
        .readAsStringSync()
        .replaceAll(RegExp(r'//[^\n]*'), '')
        .replaceAll(RegExp(r'\s+'), ' ');

    final String screen =
        codeOf('lib/features/seller_center/screens/analytics_screen.dart');

    test('the revenue card prints a figure only where there is one to print',
        () {
      expect(screen, contains('summary.hasRevenueFigure'));
      // What it used to do: hand whatever the server said -- a withheld figure included -- to the converter.
      expect(
          screen,
          isNot(contains(
              "value: PriceConverter.convertPrice(context, summary.revenue),")),
          reason:
              'the unconditional call that would have drawn the refusal as money');
    });

    test('the refusal is shown with its reason and each currency\'s own figure',
        () {
      expect(screen, contains('if (summary.revenueRefused)'));
      expect(screen, contains('summary.revenueRefusedBecause!'));
      expect(screen, contains('in summary.revenueByCurrency'));
    });

    test(
        'a per-currency figure is never put through the display-currency converter',
        () {
      expect(screen, isNot(contains('convertPrice( context, group[')));
      expect(screen, isNot(contains('convertPrice(context, group[')));
    });
  });
}
