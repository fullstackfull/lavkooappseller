import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_report_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_report_card.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// What ONE market sold over ONE window, as the platform owner and a country
/// manager meet it.
///
/// The third drill-down with no rows, and the first of those that HAS a window:
/// the two before it answer with a state, and this one answers with figures of
/// days, so unlike them it must say which days.
///
/// The rest of these tests are about the three ways a money figure can lie and
/// which the screen must not tell. **It must not add two of the four** -- what
/// was billed, what arrived, what the authority is owed and what left for the
/// shops are different questions, and an order billed inside the window and paid
/// after it makes the first two differ legitimately. **It must not add two
/// currencies**, and a combined figure stands only beside the rate, the source
/// and the day that justify it. And **null is not zero**: a block whose record
/// this installation does not keep says which question cannot be asked, where a
/// zero would say the market sold, took or settled nothing.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  setUp(() {
    service = FakePlatformAdminService();
    controller =
        PlatformAdminController(platformAdminServiceInterface: service);
  });

  Future<void> signIn({PlatformAdminProfile? as}) async {
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(
            as ?? ownerProfile());
    await controller.restoreSession();
  }

  /// The report screen, with what it asks for already answered.
  Future<void> pumpReport(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadReport();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminReportScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  Finder inCard(Finder what) =>
      find.descendant(of: find.byType(PlatformReportCard), matching: what);

  /// One market's report, with the blocks a test asks for and the Saudi world's
  /// answer for the rest.
  PlatformReportState report({
    String market = 'SA',
    Object? legalEntity,
    Map<String, dynamic>? orders,
    Map<String, dynamic>? returns,
    Map<String, dynamic>? sales,
    Map<String, dynamic>? payments,
    Map<String, dynamic>? tax,
    Map<String, dynamic>? settlements,
  }) {
    final Map<String, dynamic> saudi =
        fixtureData('report_owner_sa_everything_recorded');

    return PlatformReportState.fromJson(<String, dynamic>{
      ...saudi,
      'market': market,
      if (legalEntity != null) 'legal_entity': legalEntity,
      if (orders != null) 'orders': orders,
      if (returns != null) 'returns': returns,
      if (sales != null) 'sales': sales,
      if (payments != null) 'payments': payments,
      if (tax != null) 'tax': tax,
      if (settlements != null) 'settlements': settlements,
    });
  }

  void answerWith(PlatformReportState state) =>
      service.onReports = (String market, int? windowDays) async =>
          PlatformAdminResult<PlatformReportState>.success(state);

  const String noCompany = 'No selling company is recorded for this market.';
  const String noCurrency =
      'Orders here do not record a currency, so nothing can be totalled.';
  const String noPayment = 'Orders here do not record how they were paid.';
  const String noTax = 'Orders here do not record tax.';
  const String noLedger =
      'This platform keeps no settlement ledger, so nothing can be said about what left for the shops.';
  const String noRule =
      'No currency is recorded to convert into, so there is no one figure.';
  const String noRate =
      'No rate is recorded for every currency in this window, so there is no one figure.';
  const String fourFigures =
      'What was billed, what arrived, the tax recorded and what was settled answer different questions and are never added together.';

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because a report is of one market',
        (WidgetTester tester) async {
      await pumpReport(tester);

      expect(
          find.text('Choose one market to see what it sold.'), findsOneWidget);
      expect(find.byType(PlatformReportCard), findsNothing);
    });

    testWidgets(
        'asks the server for nothing at all: there is no report of every market',
        (WidgetTester tester) async {
      await pumpReport(tester);
      await controller.loadReport(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('reports')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpReport(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('reports')),
          <String>['reports SA null']);
    });

    testWidgets('says no figure of any kind until it has been told',
        (WidgetTester tester) async {
      await pumpReport(tester);

      for (final String sentence in <String>[
        fourFigures,
        noCurrency,
        noPayment,
        noLedger
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });
  });

  group('the days the figures are of', () {
    setUp(signIn);

    testWidgets(
        'are SAID, unlike the two drill-downs beside it: a total of thirty days under a chip reading seven would lie',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(find.textContaining('30 days'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets(
        'are dropped the moment the window changes: thirty days of figures are never left under a chip reading seven',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');
      expect(find.byType(PlatformReportCard), findsOneWidget);

      controller.selectWindow(7);
      await tester.pump();

      expect(find.byType(PlatformReportCard), findsNothing);
      expect(find.textContaining('30 days'), findsNothing);

      await controller.loadReport();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('reports')),
          <String>['reports SA 7']);
      expect(find.byType(PlatformReportCard), findsOneWidget);
    });

    testWidgets('say when the server cut the window it was asked for',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'QA');

      expect(find.textContaining('4 days'), findsOneWidget);
      expect(find.text('Shortened to the longest window the server allows.'),
          findsOneWidget);
    });
  });

  group("one market's report", () {
    setUp(signIn);

    testWidgets('reads as the four money questions and never as one figure',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      for (final String heading in <String>[
        'Orders and returns',
        'Sold',
        'Money taken',
        'Tax recorded',
        'Settled with the shops',
      ]) {
        expect(inCard(find.text(heading)), findsOneWidget, reason: heading);
      }
      expect(inCard(find.text(fourFigures)), findsOneWidget);
    });

    testWidgets('names the company whose books the money belongs in',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Selling company')), findsOneWidget);
      expect(inCard(find.text('Lavkoo Arabia Trading Co.')), findsNWidgets(1));
      expect(inCard(find.text('Trading as')), findsOneWidget);
      expect(find.text(noCompany), findsNothing);
    });

    testWidgets('counts the orders, their states and the returns',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Orders in this window')), findsOneWidget);
      expect(inCard(find.text('412')), findsOneWidget);
      expect(inCard(find.textContaining('Delivered 301')), findsOneWidget);
      expect(inCard(find.text('Refund requests')), findsOneWidget);
      expect(inCard(find.text('Returns still open')), findsOneWidget);
    });

    testWidgets(
        'leaves out the states nothing is in, rather than drawing a row of zeros',
        (WidgetTester tester) async {
      answerWith(report(orders: <String, dynamic>{
        'total': 5,
        'by_status': <String, dynamic>{'delivered': 5, 'canceled': 0},
      }));
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.textContaining('Delivered 5')), findsOneWidget);
      expect(inCard(find.textContaining('Canceled')), findsNothing);
    });

    testWidgets(
        'shows a state this app has never heard of under the word the server used',
        (WidgetTester tester) async {
      answerWith(report(orders: <String, dynamic>{
        'total': 3,
        'by_status': <String, dynamic>{'held_for_customs_clearance': 3},
      }));
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Held For Customs Clearance 3')), findsOneWidget);
    });
  });

  group('money of two currencies, and of two companies', () {
    setUp(signIn);

    testWidgets(
        'is drawn under a caption naming both, so no two rows read as one total',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'AE');

      // Three blocks name a currency AND a company -- what was sold, the tax of
      // it, what was settled -- and the fourth names the method instead, so the
      // same caption is drawn three times and is a different figure each time.
      expect(inCard(find.text('AED \u2014 Lavkoo Emirates DMCC')),
          findsNWidgets(3));
      expect(
          inCard(find.text('USD \u2014 Lavkoo Emirates DMCC')), findsOneWidget);
      expect(inCard(find.text('AED \u2014 Lavkoo Free Zone FZ-LLC')),
          findsNWidgets(3));
      expect(inCard(find.text('AED \u2014 card')), findsOneWidget);
    });

    testWidgets(
        'has NO one figure where no rate covers every currency, and says why',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'AE');

      expect(inCard(find.text(noRate)), findsOneWidget);
      expect(inCard(find.text('Combined')), findsNothing);
    });

    testWidgets(
        'has none either where no currency to convert into was recorded',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'QA');

      expect(inCard(find.text(noRule)), findsOneWidget);
      expect(inCard(find.text('Combined')), findsNothing);
    });

    testWidgets(
        'has one only WITH the rate, the source and the day that justify it',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Combined (SAR)')), findsOneWidget);
      expect(inCard(find.text('Rate source')), findsOneWidget);
      expect(inCard(find.text('SAMA daily reference')), findsOneWidget);
      expect(inCard(find.text('Rate date')), findsOneWidget);
      expect(inCard(find.text('1.000000')), findsOneWidget);
    });

    testWidgets(
        'counts the orders that record no currency rather than leaving them out',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Orders with no currency recorded')),
          findsOneWidget);
      expect(inCard(find.text('9')), findsOneWidget);
    });

    testWidgets('says nothing of unpriced orders where there are none',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'AE');

      expect(
          inCard(find.text('Orders with no currency recorded')), findsNothing);
    });
  });

  group('the money that arrived', () {
    setUp(signIn);

    testWidgets(
        'is counted by the method it arrived through, paid apart from unpaid',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('SAR \u2014 mada')), findsOneWidget);
      expect(inCard(find.text('Paid orders')), findsNWidgets(2));
      expect(inCard(find.text('Unpaid orders')), findsNWidgets(2));
      expect(inCard(find.text('Money received')), findsNWidgets(2));
      expect(inCard(find.text('92140.00')), findsOneWidget);
    });

    testWidgets(
        'says that marketplace orders are in none of it, where the server says they record no market',
        (WidgetTester tester) async {
      const String notCounted =
          'Orders that come from a marketplace record no market on this platform, so they are in none of these figures.';
      final Map<String, dynamic> took =
          fixtureData('report_owner_sa_everything_recorded')['payments']
              as Map<String, dynamic>;

      answerWith(report(payments: <String, dynamic>{
        ...took,
        'marketplace_orders_counted': false,
      }));
      await pumpReport(tester, market: 'SA');
      expect(inCard(find.text(notCounted)), findsOneWidget);

      answerWith(report(payments: <String, dynamic>{
        ...took,
        'marketplace_orders_counted': true,
      }));
      await controller.loadReport(force: true);
      await tester.pump();
      expect(inCard(find.text(notCounted)), findsNothing);

      answerWith(report(payments: took));
      await controller.loadReport(force: true);
      await tester.pump();
      expect(inCard(find.text(notCounted)), findsNothing,
          reason:
              'an older server does not say, and the screen does not guess');
    });

    testWidgets(
        'puts the orders that record no method in a row of their own, named as such',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'QA');

      expect(inCard(find.text('No method recorded')), findsOneWidget);
      expect(inCard(find.text('Unpaid orders')), findsOneWidget);
    });

    testWidgets('claims no amount at all on a row whose money is not recorded',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'QA');

      // Six orders counted -- in the window, unpriced, on the method's row and
      // unpaid on it -- and NO amount anywhere: a figure here would be a zero
      // this market never reported.
      expect(inCard(find.text('Money received')), findsNothing);
      expect(inCard(find.text('Billed')), findsNothing);
      expect(inCard(find.text('6')), findsNWidgets(4));
    });
  });

  group('the tax', () {
    setUp(signIn);

    testWidgets('is the two kinds apart, never added, and says it is a summary',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Tax charged on top')), findsOneWidget);
      expect(inCard(find.text('21430.80')), findsOneWidget);
      expect(inCard(find.text('Tax inside the price')), findsOneWidget);
      expect(inCard(find.text('4012.05')), findsOneWidget);
      expect(
          inCard(find.text(
              'These are the amounts the orders recorded, not a tax return.')),
          findsOneWidget);
    });

    testWidgets(
        'counts how many were sold tax-inclusive, and how many of those wrote no amount',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('Orders sold tax-inclusive')), findsOneWidget);
      expect(inCard(find.text('64')), findsOneWidget);
      expect(inCard(find.text('Of those, with no tax amount written')),
          findsOneWidget);
      expect(inCard(find.text('2')), findsOneWidget);
    });

    testWidgets(
        'draws NEITHER count where the installation cannot tell the two kinds of sale apart',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'AE');

      // Null and not zero: "0 of 0" would say every sale was checked and none was
      // tax-inclusive, which is not what a missing column says.
      expect(inCard(find.text('Orders sold tax-inclusive')), findsNothing);
      expect(inCard(find.text('Of those, with no tax amount written')),
          findsNothing);
      expect(inCard(find.text('Tax inside the price')), findsNothing);
    });

    testWidgets(
        'says once, for the whole block, where no price ever carries tax inside it',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'AE');

      expect(
          inCard(find.text(
              'This platform never writes the tax inside a price, so only the tax charged on top is counted.')),
          findsOneWidget);
    });

    testWidgets(
        'says it only where the answer said so, and not where it is silent',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA');

      expect(
          inCard(find.text(
              'This platform never writes the tax inside a price, so only the tax charged on top is counted.')),
          findsNothing);
    });
  });

  group('a block that keeps no record of its own', () {
    setUp(signIn);

    testWidgets('says which question cannot be asked, in place of the figures',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'KW');

      for (final String sentence in <String>[
        noCompany,
        noCurrency,
        noPayment,
        noTax,
        noLedger
      ]) {
        expect(inCard(find.text(sentence)), findsOneWidget, reason: sentence);
      }
    });

    testWidgets('draws no figure of any kind beside the reason',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'KW');

      for (final String label in <String>[
        'Billed',
        'Money received',
        'Tax charged on top',
        'Net settled',
      ]) {
        expect(inCard(find.text(label)), findsNothing, reason: label);
      }
    });

    testWidgets('still counts the orders, which ARE recorded',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'KW');

      expect(inCard(find.text('38')), findsOneWidget);
      expect(inCard(find.textContaining('Canceled 31')), findsOneWidget);
    });

    testWidgets(
        'is told apart from a market that really sold nothing, which gets no reason',
        (WidgetTester tester) async {
      await pumpReport(tester, market: 'QA');

      // Its rows are EMPTY, not absent: the records are kept, and what they hold
      // for these days is nothing. The three blocks that CAN send a reason send
      // none, and the sales block's one sentence is about its six unpriced
      // orders and not about the block, which is why the figures above it are
      // drawn at all.
      for (final String sentence in <String>[noPayment, noTax, noLedger]) {
        expect(inCard(find.text(sentence)), findsNothing, reason: sentence);
      }
      expect(inCard(find.text('Settled with the shops')), findsOneWidget);
      expect(inCard(find.text('Orders with no currency recorded')),
          findsOneWidget);
      expect(inCard(find.text(noCurrency)), findsOneWidget);
    });

    testWidgets(
        'shows a reason this app has never heard of as the server wrote it',
        (WidgetTester tester) async {
      answerWith(report(settlements: <String, dynamic>{
        'by_currency': null,
        'reason': 'a_reason_this_version_has_never_heard_of',
      }));
      await pumpReport(tester, market: 'SA');

      expect(inCard(find.text('a_reason_this_version_has_never_heard_of')),
          findsOneWidget);
    });
  });

  group('when it cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onReports = (String market, int? windowDays) async =>
          unreachable<PlatformReportState>();
      await pumpReport(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformReportCard), findsNothing);

      service.onReports = (String market, int? windowDays) async =>
          PlatformAdminResult<PlatformReportState>.success(
              FakePlatformAdminService.reportOf(market));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformReportCard), findsOneWidget);
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onReports = (String market, int? windowDays) async =>
          refused<PlatformReportState>('error_market_not_allowed');
      await pumpReport(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(
          find.text('Choose one market to see what it sold.'), findsOneWidget);
    });

    testWidgets(
        'a grant that does not include the reports says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onReports = (String market, int? windowDays) async =>
          refused<PlatformReportState>('error_capability_not_allowed');
      await pumpReport(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformReportCard), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and no figure until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformReportState>> gate =
          Gate<PlatformAdminResult<PlatformReportState>>();
      service.onReports = (String market, int? windowDays) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadReport();

      await pumpReport(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformReportCard), findsNothing);
      gate.open(PlatformAdminResult<PlatformReportState>.success(
          FakePlatformAdminService.reportOf('SA')));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformReportCard), findsOneWidget);
    });

    testWidgets('pulling down asks for it again', (WidgetTester tester) async {
      await pumpReport(tester, market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls.where((String call) => call.startsWith('reports')),
          isNotEmpty);
    });
  });

  group('a country manager', () {
    setUp(() => signIn(as: restrictedProfile()));

    setUp(() {
      service.onMarkets = () async =>
          PlatformAdminResult<PlatformMarketDirectory>.success(
              PlatformMarketDirectory.fromJson(
                  fixtureData('markets_restricted')));
    });

    testWidgets('is offered the markets of the grant and not the others',
        (WidgetTester tester) async {
      await pumpReport(tester);

      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpReport(tester);

      controller.selectMarket('SA');
      await controller.loadReport();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('reports SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpReport(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminReportScreen))),
          TextDirection.rtl);
      expect(inCard(find.text('المبيعات')), findsOneWidget);
      expect(inCard(find.text('المبالغ المحصّلة')), findsOneWidget);
      expect(inCard(find.text('الضريبة المسجّلة')), findsOneWidget);
      expect(inCard(find.text('ما جرت تسويته مع المتاجر')), findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets(
        'says which record the installation does not keep in Arabic too',
        (WidgetTester tester) async {
      await pumpReport(tester,
          market: 'KW', locale: PlatformAdminHarness.arabic);

      expect(find.text('الطلبات هنا لا تسجّل عملة، فلا يمكن جمع أي مبلغ.'),
          findsOneWidget);
      expect(find.text('الطلبات هنا لا تسجّل طريقة دفعها.'), findsOneWidget);
      expect(
          find.text(
              'هذه المنصة لا تحتفظ بدفتر تسويات، فلا شيء يمكن قوله عمّا صُرف للمتاجر.'),
          findsOneWidget);
    });

    testWidgets(
        'says why there is no one figure across currencies in Arabic too',
        (WidgetTester tester) async {
      await pumpReport(tester,
          market: 'AE', locale: PlatformAdminHarness.arabic);

      expect(
          find.text(
              'لا يوجد سعر صرف مسجّل لكل عملة في هذه الفترة، فلا يوجد رقم موحّد.'),
          findsOneWidget);
    });
  });

  group('on a small phone with large text', () {
    setUp(signIn);

    testWidgets(
        'fits at the narrowest width with the text at twice its size, in either language, all the way down',
        (WidgetTester tester) async {
      for (final Locale locale in <Locale>[
        PlatformAdminHarness.english,
        PlatformAdminHarness.arabic
      ]) {
        await pumpReport(tester,
            market: 'AE',
            locale: locale,
            textScale: 2.0,
            size: PlatformAdminHarness.narrowPhone);

        expect(tester.takeException(), isNull, reason: locale.languageCode);
        for (int step = 0; step < 10; step++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
          expect(tester.takeException(), isNull,
              reason: '${locale.languageCode} after scrolling $step times');
        }
      }
    });

    testWidgets(
        'and with a company name and a currency caption longer than any screen',
        (WidgetTester tester) async {
      answerWith(report(
        legalEntity: <String, dynamic>{
          'id': 9,
          'name':
              'A Selling Company With A Name Nobody Would Ever Type Twice LLC',
          'trade_name': 'And A Trade Name Just As Long As The One Above It',
        },
        sales: <String, dynamic>{
          'by_currency': <Map<String, dynamic>>[
            <String, dynamic>{
              'currency': 'A_CURRENCY_CODE_NOBODY_WOULD_EVER_MINT',
              'legal_entity_id': 9,
              'legal_entity':
                  'A Selling Company With A Name Nobody Would Ever Type Twice LLC',
              'orders': 1,
              'gross': '1.00',
            },
          ],
          'unpriced': <String, dynamic>{'orders': 0, 'reason': null},
          'combined': null,
          'reason': 'no_conversion_rule_recorded',
        },
      ));
      await pumpReport(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 6000));

      expect(tester.takeException(), isNull);
      expect(
          inCard(find.textContaining('A_CURRENCY_CODE_NOBODY_WOULD_EVER_MINT')),
          findsOneWidget);
    });
  });
}
