import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_orders_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_order_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// One market's orders, as the platform owner and a country manager meet them.
///
/// This answer is of ONE market, so the screen's first state is a choice and not
/// a list: what every other screen of the shell shows for `all` markets, this one
/// cannot, and the server would refuse the request with a 422.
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

  /// The orders screen, with what it asks for already answered.
  Future<void> pumpOrders(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadOrders();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminOrdersScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder tile(int id) => find.byWidgetPredicate(
      (Widget widget) => widget is PlatformOrderTile && widget.order.id == id);

  Finder inTile(int id, Finder what) =>
      find.descendant(of: tile(id), matching: what);

  List<int> shownIds(WidgetTester tester) => tester
      .widgetList<PlatformOrderTile>(find.byType(PlatformOrderTile))
      .map((PlatformOrderTile t) => t.order.id)
      .toList();

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  const int processing = 16;
  const int delivered = 14;
  const int canceled = 9;

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpOrders(tester);

      expect(find.text('Choose one market to see its orders.'), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing,
          reason: 'nothing is on the way');
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpOrders(tester);
      await controller.loadOrders(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('orders')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpOrders(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('orders')),
          <String>['orders SA p1 null']);
      expect(shownIds(tester), <int>[processing, delivered]);
    });
  });

  group('one market\'s orders', () {
    setUp(signIn);

    testWidgets('are shown in the order the server gave them, newest first',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');

      expect(shownIds(tester), <int>[processing, delivered]);
    });

    testWidgets(
        'read as the order\'s own number, its status in the viewer\'s words and how many lines it has',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');

      expect(inTile(processing, find.text('Order ID #16')), findsOneWidget);
      expect(inTile(processing, find.text('Packaging')), findsOneWidget,
          reason: "the app's own word for `processing`");
      expect(
          inTile(processing, find.textContaining('Lines: 1')), findsOneWidget);
      expect(inTile(delivered, find.text('Order ID #14')), findsOneWidget);
      expect(inTile(delivered, find.text('Delivered')), findsOneWidget);
      expect(
          inTile(delivered, find.textContaining('Lines: 3')), findsOneWidget);
    });

    testWidgets(
        'carry no customer and no money: only what the server sent is on the screen',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');

      for (final String forbidden in <String>[
        'SAR',
        'ر.س',
        '\$',
        'Customer',
        'Name',
        'Phone',
        'Email',
        'Address'
      ]) {
        expect(
            PlatformAdminHarness.texts(tester)
                .where((String text) => text.contains(forbidden)),
            isEmpty,
            reason: forbidden);
      }
    });

    testWidgets('say which days they cover and when they were worked out',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');

      expect(find.textContaining('30 days'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets('drawing the list asks for nothing: the home asks',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');

      expect(service.calls, isEmpty);
    });

    testWidgets(
        'a market with nothing in the window says so instead of showing an empty page',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'KW');

      expect(find.text('No orders in this market for these days.'),
          findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNothing);
    });

    testWidgets(
        'a status this version of the app has never heard of is written out from its own name',
        (WidgetTester tester) async {
      service.onOrders = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformOrderPage>.success(
              PlatformOrderPage.fromJson(<String, dynamic>{
            ...fixtureData('orders_owner_sa_page_1_of_2'),
            'orders': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 21,
                'status': 'awaiting_pickup',
                'placed_at': null,
                'lines': 2
              },
            ],
          }, fixtureMeta('orders_owner_sa_page_1_of_2')));
      await pumpOrders(tester, market: 'SA');

      expect(inTile(21, find.text('Awaiting Pickup')), findsOneWidget);
      expect(inTile(21, find.textContaining('Lines: 2')), findsOneWidget);
    });

    testWidgets(
        'moving to another market shows nothing of the one before while the next is on the way',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformOrderPage>> gate =
          Gate<PlatformAdminResult<PlatformOrderPage>>();
      service.onOrders =
          (String market, int page, int? windowDays) => gate.future;

      await tester.tap(marketChip('Kuwait'));
      await tester.pump();

      expect(find.byType(PlatformOrderTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.open(PlatformAdminResult<PlatformOrderPage>.success(
          FakePlatformAdminService.ordersOf('KW', 1)));
      await tester.pump();
      expect(find.text('No orders in this market for these days.'),
          findsOneWidget);
    });
  });

  group('more of them', () {
    setUp(signIn);

    testWidgets(
        'are offered when the server says there are more, added under the first, and then not offered',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');
      expect(find.text('Load more'), findsOneWidget);

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(service.calls, <String>['orders SA p2 null']);
      expect(shownIds(tester), <int>[processing, delivered, canceled]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('are not offered when the server says there are none',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'KW');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('show that they are on the way, in the place of the button',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformOrderPage>> gate =
          Gate<PlatformAdminResult<PlatformOrderPage>>();
      service.onOrders =
          (String market, int page, int? windowDays) => gate.future;

      await tester.tap(find.text('Load more'));
      await tester.pump();

      expect(find.text('Load more'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNWidgets(2));
      gate.open(PlatformAdminResult<PlatformOrderPage>.success(
          FakePlatformAdminService.ordersOf('SA', 2)));
      await tester.pump();
      expect(find.byType(PlatformOrderTile), findsNWidgets(3));
    });

    testWidgets(
        'a page that cannot be had says so above the list, keeps the list, and can be asked for again',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');
      service.onOrders = (String market, int page, int? windowDays) async =>
          unreachable<PlatformOrderPage>();

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNWidgets(2));
      expect(find.text('Load more'), findsOneWidget);
    });
  });

  group('when they cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onOrders = (String market, int page, int? windowDays) async =>
          unreachable<PlatformOrderPage>();
      await pumpOrders(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.text('Check your internet connection and try again'),
          findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNothing);

      service.onOrders = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformOrderPage>.success(
              FakePlatformAdminService.ordersOf(market, page));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformOrderTile), findsNWidgets(2));
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onOrders = (String market, int page, int? windowDays) async =>
          refused<PlatformOrderPage>('error_market_not_allowed');
      await pumpOrders(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing,
          reason: 'asking again would be refused again');

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(find.text('Choose one market to see its orders.'), findsOneWidget);
    });

    testWidgets(
        'a failure on top of a list that is already there says so above it, and leaves the list',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA');
      service.onOrders = (String market, int page, int? windowDays) async =>
          unreachable<PlatformOrderPage>();

      await controller.loadOrders(force: true);
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNWidgets(2));
    });

    testWidgets(
        'shows that it is asking, and nothing of an order until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformOrderPage>> gate =
          Gate<PlatformAdminResult<PlatformOrderPage>>();
      service.onOrders =
          (String market, int page, int? windowDays) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadOrders();

      await pumpOrders(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformOrderTile), findsNothing);
      expect(
          find.text('No orders in this market for these days.'), findsNothing,
          reason: 'not yet known to be none');
      gate.open(PlatformAdminResult<PlatformOrderPage>.success(
          FakePlatformAdminService.ordersOf('SA', 1)));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformOrderTile), findsNWidgets(2));
    });

    testWidgets('pulling down asks for the first page again',
        (WidgetTester tester) async {
      await pumpOrders(tester, market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['orders SA p1 null']);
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
      await pumpOrders(tester);

      expect(marketChip('My markets'), findsOneWidget);
      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpOrders(tester);

      controller.selectMarket('SA');
      await controller.loadOrders();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(service.calls.where((String call) => call.startsWith('orders SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpOrders(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminOrdersScreen))),
          TextDirection.rtl);
      expect(
          inTile(processing, find.textContaining('بنود: 1')), findsOneWidget);
      expect(inTile(delivered, find.textContaining('بنود: 3')), findsOneWidget);
      expect(marketChip('السعودية'), findsOneWidget);
      expect(find.text('عرض المزيد'), findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets(
        'the choice it asks for before a market is chosen is in Arabic too',
        (WidgetTester tester) async {
      await pumpOrders(tester, locale: PlatformAdminHarness.arabic);

      expect(find.text('اختر سوقًا واحدًا لعرض طلباته.'), findsOneWidget);
    });

    testWidgets('the tiles start at the right edge',
        (WidgetTester tester) async {
      await pumpOrders(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      final double screenRight =
          tester.getTopRight(find.byType(PlatformAdminOrdersScreen)).dx;
      expect(tester.getTopRight(tile(processing)).dx,
          greaterThan(screenRight - 40));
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
        await pumpOrders(tester,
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
        'and with a failure above the list and a long status the app has never heard of',
        (WidgetTester tester) async {
      service.onOrders = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformOrderPage>.success(
              PlatformOrderPage.fromJson(<String, dynamic>{
            ...fixtureData('orders_owner_sa_page_1_of_2'),
            'orders': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 123456789,
                'status':
                    'a_very_long_status_the_app_has_never_heard_of_before',
                'placed_at': '2026-11-17T15:00:00Z',
                'lines': 9999,
              },
            ],
          }, fixtureMeta('orders_owner_sa_page_1_of_2')));
      await pumpOrders(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));
      service.onOrders = (String market, int page, int? windowDays) async =>
          unreachable<PlatformOrderPage>();
      await controller.loadMoreOrders();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Could not reach the server'), findsOneWidget);
    });
  });
}
