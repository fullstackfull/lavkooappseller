import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_logistics_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_logistics_card.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// Whether ONE market can get a parcel to a customer, as the platform owner and
/// a country manager meet it.
///
/// This is the drill-down with no rows, and that is most of what these tests are
/// about. It is one market's STATE, so it asks for no page, passes on no window,
/// never offers more of itself, and never says the market holds nothing -- there
/// is nothing it could hold.
///
/// The other half is the verdict. Yes and no each have more than one cause here,
/// and the causes are what an operator acts on: a market that can quote because
/// a method of its own is offered and one that can quote because the gate is
/// switched off read identically in the verdict alone. So the gate's own reason
/// is shown under every verdict, in its own words, and a word this version has
/// never heard of is passed through rather than guessed at.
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

  /// The delivery screen, with what it asks for already answered.
  Future<void> pumpLogistics(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadLogistics();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminLogisticsScreen()),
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
      find.descendant(of: find.byType(PlatformLogisticsCard), matching: what);

  /// One market's state, with the delivery facts and the sources a test asks
  /// for.
  PlatformLogisticsState answer({
    String market = 'SA',
    bool keptPerMarket = true,
    bool? ownMethods,
    bool canQuote = true,
    String? reason = 'ready',
    bool asked = true,
    Object? sources = const <String, dynamic>{'in_house': 3},
  }) =>
      PlatformLogisticsState.fromJson(<String, dynamic>{
        ...fixtureData('logistics_owner_sa_not_asked'),
        'market': market,
        'delivery': <String, dynamic>{
          'methods_kept_per_market': keptPerMarket,
          'has_methods_of_its_own': ownMethods,
          'can_quote_a_delivery_charge': canQuote,
          'reason': reason,
          'asked_before_a_market_may_sell': asked,
        },
        'fulfillment_sources': sources,
      });

  const String notAsked =
      'Delivery is not asked of a market before it may sell, so nothing here holds this market back.';
  const String oneSet =
      'Shipping methods are not kept per market yet, so every market reads the one set.';
  const String noMethod =
      'No shipping method of this market is one its customers could be offered.';
  const String ready =
      'A shipping method of this market is one its customers could be offered.';
  const String chargedPerProduct =
      'A delivery charge comes from the products here and not from a shipping method.';

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpLogistics(tester);

      expect(find.text('Choose one market to see whether it can deliver.'),
          findsOneWidget);
      expect(find.byType(PlatformLogisticsCard), findsNothing);
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpLogistics(tester);
      await controller.loadLogistics(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('logistics')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpLogistics(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('logistics')),
          <String>['logistics SA']);
    });

    testWidgets('says nothing about delivery until it has been told',
        (WidgetTester tester) async {
      await pumpLogistics(tester);

      for (final String sentence in <String>[notAsked, oneSet, noMethod]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });
  });

  group('one market\'s state', () {
    setUp(signIn);

    testWidgets('reads as the verdict, the facts behind it, and the sources',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      expect(inCard(find.text('Can quote a delivery charge')), findsOneWidget);
      expect(inCard(find.text('Asked of a market before it may sell')),
          findsOneWidget);
      expect(inCard(find.text('Shipping methods kept per market')),
          findsOneWidget);
      expect(
          inCard(find.text('Where this market\u2019s stock would ship from')),
          findsOneWidget);
    });

    testWidgets(
        'says when it was worked out and NAMES NO DAYS: this is a state, not a span',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      expect(find.textContaining('Updated'), findsOneWidget);
      expect(find.textContaining('days'), findsNothing);
      expect(find.textContaining('30'), findsNothing,
          reason: 'the window the overview is showing says nothing here');
    });

    testWidgets('is asked for the same way whatever window the overview shows',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      controller.selectWindow(7);
      await controller.loadLogistics();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('logistics')),
          isEmpty);
      expect(find.text(notAsked), findsOneWidget);
    });

    testWidgets('never offers more of itself: there are no pages to ask for',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets(
        'says nothing about holding nothing: the drill-down has no rows to be empty of',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'KW');

      // The Kuwaiti market cannot deliver and has no live product to ship, and
      // its answer is still COMPLETE. The one sentence about having nothing
      // belongs to the sources section, which is making a statement about the
      // catalogue; the drill-down itself adds none of its own above it.
      expect(find.byType(PlatformLogisticsCard), findsOneWidget);
      expect(find.text('No products on sale in this market.'), findsOneWidget);
      expect(inCard(find.text('No products on sale in this market.')),
          findsOneWidget);
    });

    testWidgets(
        'one market\'s state is not shown as another\'s: the two are kept apart',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');
      expect(find.text(notAsked), findsOneWidget);

      controller.selectMarket('KW');
      await controller.loadLogistics();
      await tester.pump();
      expect(find.text(noMethod), findsOneWidget);
      expect(find.text(notAsked), findsNothing);

      controller.selectMarket('SA');
      await controller.loadLogistics();
      await tester.pump();
      expect(find.text(notAsked), findsOneWidget);
    });
  });

  group('the verdict and the reason under it', () {
    setUp(signIn);

    testWidgets('a market that can quote says so, with the gate\'s own reason',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      expect(inCard(find.text('Yes')), findsWidgets);
      expect(find.text(notAsked), findsOneWidget);
    });

    testWidgets('a market that cannot says that, with its own reason',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'KW');

      expect(find.text(noMethod), findsOneWidget);
      expect(find.text(notAsked), findsNothing);
    });

    testWidgets(
        'the two YESES are told apart by their reasons and not by the verdict',
        (WidgetTester tester) async {
      // Switched off, so nobody is asking.
      await pumpLogistics(tester, market: 'SA');
      expect(find.text(notAsked), findsOneWidget);
      expect(find.text(ready), findsNothing);

      // Asked, and a method of its own is offered. The same verdict.
      controller.selectMarket('QA');
      await controller.loadLogistics();
      await tester.pump();
      expect(find.text(ready), findsOneWidget);
      expect(find.text(notAsked), findsNothing);
    });

    testWidgets(
        'a platform before the shipping migration says every market reads the one set',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'AE');

      expect(find.text(oneSet), findsOneWidget);
    });

    testWidgets('a platform that charges per product says THAT',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(answer(
              reason:
                  'no_shipping_type_is_order_wise_so_a_delivery_charge_comes_from_the_products_and_not_from_a_method'));
      await pumpLogistics(tester, market: 'SA');

      expect(find.text(chargedPerProduct), findsOneWidget);
    });

    testWidgets(
        'a reason this app has never heard of is shown as the server said it',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(
              answer(reason: 'the_carrier_contract_has_lapsed'));
      await pumpLogistics(tester, market: 'SA');

      expect(find.text('the_carrier_contract_has_lapsed'), findsOneWidget);
    });

    testWidgets('an answer with no reason at all shows none',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(
              answer(reason: null));
      await pumpLogistics(tester, market: 'SA');

      for (final String sentence in <String>[
        notAsked,
        oneSet,
        ready,
        noMethod
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
      expect(inCard(find.text('Can quote a delivery charge')), findsOneWidget);
    });
  });

  group('methods of a market\'s own', () {
    setUp(signIn);

    testWidgets(
        'are not asked about while the table carries no market: a No there would be a finding',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'AE');

      expect(find.text('Shipping methods kept per market'), findsOneWidget);
      expect(find.text('Has shipping methods of its own'), findsNothing);
    });

    testWidgets('are asked about, and answered, once the table can hold one',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'KW');

      expect(find.text('Has shipping methods of its own'), findsOneWidget);
    });
  });

  group('where the stock would ship from', () {
    setUp(signIn);

    testWidgets('is divided in the order the server gave it',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'SA');

      expect(inCard(find.text('In house')), findsOneWidget);
      expect(inCard(find.text('aramex')), findsOneWidget);
      expect(inCard(find.text('Unknown carrier')), findsOneWidget);
    });

    testWidgets(
        'names a carrier the platform has forgotten as unknown, and does not read it as in house',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'AE');

      // Four of the five products of this market name a carrier that is no
      // longer configured. That is the state an operator should see; adding them
      // to the in-house figure would hide it.
      expect(inCard(find.text('Unknown carrier')), findsOneWidget);
      expect(inCard(find.text('4')), findsOneWidget);
      expect(inCard(find.text('1')), findsOneWidget);
    });

    testWidgets(
        'a platform that records no source says so, and is not drawn as shipping everything itself',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'QA');

      expect(
          find.text(
              'This platform does not record where a product ships from.'),
          findsOneWidget);
      expect(inCard(find.text('In house')), findsNothing);
    });

    testWidgets(
        'a market that records sources and has no products says THAT instead',
        (WidgetTester tester) async {
      await pumpLogistics(tester, market: 'KW');

      expect(find.text('No products on sale in this market.'), findsOneWidget);
      expect(
          find.text(
              'This platform does not record where a product ships from.'),
          findsNothing);
    });
  });

  group('when it cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onLogistics =
          (String market) async => unreachable<PlatformLogisticsState>();
      await pumpLogistics(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformLogisticsCard), findsNothing);

      service.onLogistics = (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(
              FakePlatformAdminService.logisticsOf(market));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformLogisticsCard), findsOneWidget);
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          refused<PlatformLogisticsState>('error_market_not_allowed');
      await pumpLogistics(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(find.text('Choose one market to see whether it can deliver.'),
          findsOneWidget);
    });

    testWidgets(
        'a grant that does not include delivery says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          refused<PlatformLogisticsState>('error_capability_not_allowed');
      await pumpLogistics(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformLogisticsCard), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a verdict until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformLogisticsState>> gate =
          Gate<PlatformAdminResult<PlatformLogisticsState>>();
      service.onLogistics = (String market) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadLogistics();

      await pumpLogistics(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformLogisticsCard), findsNothing);
      gate.open(PlatformAdminResult<PlatformLogisticsState>.success(
          FakePlatformAdminService.logisticsOf('SA')));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformLogisticsCard), findsOneWidget);
    });

    testWidgets('pulling down asks for it again', (WidgetTester tester) async {
      await pumpLogistics(tester,
          market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['logistics SA']);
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
      await pumpLogistics(tester);

      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpLogistics(tester);

      controller.selectMarket('SA');
      await controller.loadLogistics();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('logistics SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpLogistics(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminLogisticsScreen))),
          TextDirection.rtl);
      expect(inCard(find.text('يمكن تسعير رسوم التوصيل')), findsOneWidget);
      expect(inCard(find.text('نعم')), findsWidgets);
      expect(find.text('من أين يُشحن مخزون هذا السوق'), findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets('says a market that cannot deliver, and why, in Arabic too',
        (WidgetTester tester) async {
      await pumpLogistics(tester,
          market: 'KW', locale: PlatformAdminHarness.arabic);

      expect(find.text('لا توجد طريقة شحن لهذا السوق يمكن عرضها على عملائه.'),
          findsOneWidget);
      expect(inCard(find.text('لا')), findsWidgets);
    });

    testWidgets('says a platform that records no source in Arabic too',
        (WidgetTester tester) async {
      await pumpLogistics(tester,
          market: 'QA', locale: PlatformAdminHarness.arabic);

      expect(find.text('هذه المنصة لا تسجّل من أين يُشحن المنتج.'),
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
        await pumpLogistics(tester,
            market: 'SA',
            locale: locale,
            textScale: 2.0,
            size: PlatformAdminHarness.narrowPhone);

        expect(tester.takeException(), isNull, reason: locale.languageCode);
        for (int step = 0; step < 8; step++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
          expect(tester.takeException(), isNull,
              reason: '${locale.languageCode} after scrolling $step times');
        }
      }
    });

    testWidgets(
        'and with very large counts and a carrier code nobody has heard of',
        (WidgetTester tester) async {
      service.onLogistics = (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(answer(
            ownMethods: true,
            sources: <String, dynamic>{
              'in_house': 987654321,
              'a_carrier_code_nobody_has_ever_heard_of_before': 123456789,
              'unknown': 7,
            },
          ));
      await pumpLogistics(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));

      expect(tester.takeException(), isNull);
      expect(
          inCard(find.text('a_carrier_code_nobody_has_ever_heard_of_before')),
          findsOneWidget);
    });
  });
}
