import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_returns_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_return_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// One market's refund requests, as the platform owner and a country manager
/// meet them.
///
/// This answer is of ONE market, as a market's orders are, so the screen's first
/// state is a choice and not a list. What a return says is narrower than what an
/// order says: no customer, nothing the customer wrote, and no amount at all.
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

  /// The returns screen, with what it asks for already answered.
  Future<void> pumpReturns(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadReturns();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminReturnsScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder tile(int id) => find.byWidgetPredicate((Widget widget) =>
      widget is PlatformReturnTile && widget.request.id == id);

  Finder inTile(int id, Finder what) =>
      find.descendant(of: tile(id), matching: what);

  List<int> shownIds(WidgetTester tester) => tester
      .widgetList<PlatformReturnTile>(find.byType(PlatformReturnTile))
      .map((PlatformReturnTile t) => t.request.id)
      .toList();

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  const int waiting = 3;
  const int paidBack = 2;
  const int turnedDown = 1;

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpReturns(tester);

      expect(
          find.text('Choose one market to see its returns.'), findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing,
          reason: 'nothing is on the way');
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpReturns(tester);
      await controller.loadReturns(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('returns')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpReturns(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('returns')),
          <String>['returns SA p1 null']);
      expect(shownIds(tester), <int>[waiting, paidBack]);
    });
  });

  group('one market\'s returns', () {
    setUp(signIn);

    testWidgets('are shown in the order the server gave them, newest first',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');

      expect(shownIds(tester), <int>[waiting, paidBack]);
    });

    testWidgets(
        'read as the request\'s own number, where it stands, and the order and product it is against',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');

      expect(inTile(waiting, find.text('Return #3')), findsOneWidget);
      expect(inTile(waiting, find.text('Pending')), findsOneWidget);
      expect(
          inTile(waiting, find.textContaining('Order ID #12')), findsOneWidget);
      expect(
          inTile(waiting, find.textContaining('Product #1')), findsOneWidget);
      expect(inTile(paidBack, find.text('Return #2')), findsOneWidget);
      expect(inTile(paidBack, find.text('Refunded')), findsOneWidget);
      expect(
          inTile(paidBack, find.textContaining('Order ID #9')), findsOneWidget);
    });

    testWidgets('carry no customer, nothing the customer wrote, and no amount',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');

      for (final String forbidden in <String>[
        'SAR',
        'ر.س',
        '\$',
        'Customer',
        'Name',
        'Phone',
        'Email',
        'Address',
        'Reason',
        'Note',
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
      await pumpReturns(tester, market: 'SA');

      expect(find.textContaining('30 days'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets('drawing the list asks for nothing: the home asks',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');

      expect(service.calls, isEmpty);
    });

    testWidgets(
        'a market with nothing in the window says so instead of showing an empty page',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'KW');

      expect(find.text('No returns in this market for these days.'),
          findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNothing);
    });

    testWidgets(
        'a return whose order or product is gone names neither, rather than naming one that is not there',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(inTile(turnedDown, find.text('Return #1')), findsOneWidget);
      expect(inTile(turnedDown, find.textContaining('Order ID')), findsNothing);
      expect(inTile(turnedDown, find.textContaining('Product')), findsNothing);
    });

    testWidgets(
        'a status this version of the app has never heard of is written out from its own name',
        (WidgetTester tester) async {
      service.onReturns = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformReturnPage>.success(
              PlatformReturnPage.fromJson(<String, dynamic>{
            ...fixtureData('returns_owner_sa_page_1_of_2'),
            'returns': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 31,
                'status': 'awaiting_collection',
                'requested_at': null,
                'order_id': 7,
                'product_id': 8,
              },
            ],
          }, fixtureMeta('returns_owner_sa_page_1_of_2')));
      await pumpReturns(tester, market: 'SA');

      expect(inTile(31, find.text('Awaiting Collection')), findsOneWidget);
      expect(inTile(31, find.textContaining('Order ID #7')), findsOneWidget);
    });

    testWidgets(
        'moving to another market shows nothing of the one before while the next is on the way',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformReturnPage>> gate =
          Gate<PlatformAdminResult<PlatformReturnPage>>();
      service.onReturns =
          (String market, int page, int? windowDays) => gate.future;

      await tester.tap(marketChip('Kuwait'));
      await tester.pump();

      expect(find.byType(PlatformReturnTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.open(PlatformAdminResult<PlatformReturnPage>.success(
          FakePlatformAdminService.returnsOf('KW', 1)));
      await tester.pump();
      expect(find.text('No returns in this market for these days.'),
          findsOneWidget);
    });

    testWidgets(
        'one market\'s returns are not shown as another\'s: the two lists are kept apart',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');
      expect(shownIds(tester), <int>[waiting, paidBack]);

      controller.selectMarket('KW');
      await controller.loadReturns();
      await tester.pump();
      expect(shownIds(tester), isEmpty);

      controller.selectMarket('SA');
      await controller.loadReturns();
      await tester.pump();
      expect(shownIds(tester), <int>[waiting, paidBack]);
    });
  });

  group('more of them', () {
    setUp(signIn);

    testWidgets(
        'are offered when the server says there are more, added under the first, and then not offered',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');
      expect(find.text('Load more'), findsOneWidget);

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(service.calls, <String>['returns SA p2 null']);
      expect(shownIds(tester), <int>[waiting, paidBack, turnedDown]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('are not offered when the server says there are none',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'KW');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('show that they are on the way, in the place of the button',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformReturnPage>> gate =
          Gate<PlatformAdminResult<PlatformReturnPage>>();
      service.onReturns =
          (String market, int page, int? windowDays) => gate.future;

      await tester.tap(find.text('Load more'));
      await tester.pump();

      expect(find.text('Load more'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNWidgets(2));
      gate.open(PlatformAdminResult<PlatformReturnPage>.success(
          FakePlatformAdminService.returnsOf('SA', 2)));
      await tester.pump();
      expect(find.byType(PlatformReturnTile), findsNWidgets(3));
    });

    testWidgets(
        'a page that cannot be had says so above the list, keeps the list, and can be asked for again',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA');
      service.onReturns = (String market, int page, int? windowDays) async =>
          unreachable<PlatformReturnPage>();

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNWidgets(2));
      expect(find.text('Load more'), findsOneWidget);
    });
  });

  group('when they cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onReturns = (String market, int page, int? windowDays) async =>
          unreachable<PlatformReturnPage>();
      await pumpReturns(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNothing);

      service.onReturns = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformReturnPage>.success(
              FakePlatformAdminService.returnsOf(market, page));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformReturnTile), findsNWidgets(2));
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onReturns = (String market, int page, int? windowDays) async =>
          refused<PlatformReturnPage>('error_market_not_allowed');
      await pumpReturns(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing,
          reason: 'asking again would be refused again');

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(
          find.text('Choose one market to see its returns.'), findsOneWidget);
    });

    testWidgets(
        'a grant that does not include the returns at all says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onReturns = (String market, int page, int? windowDays) async =>
          refused<PlatformReturnPage>('error_capability_not_allowed');
      await pumpReturns(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformReturnTile), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a return until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformReturnPage>> gate =
          Gate<PlatformAdminResult<PlatformReturnPage>>();
      service.onReturns =
          (String market, int page, int? windowDays) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadReturns();

      await pumpReturns(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformReturnTile), findsNothing);
      expect(
          find.text('No returns in this market for these days.'), findsNothing,
          reason: 'not yet known to be none');
      gate.open(PlatformAdminResult<PlatformReturnPage>.success(
          FakePlatformAdminService.returnsOf('SA', 1)));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformReturnTile), findsNWidgets(2));
    });

    testWidgets('pulling down asks for the first page again',
        (WidgetTester tester) async {
      await pumpReturns(tester, market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['returns SA p1 null']);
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
      await pumpReturns(tester);

      expect(marketChip('My markets'), findsOneWidget);
      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpReturns(tester);

      controller.selectMarket('SA');
      await controller.loadReturns();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('returns SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpReturns(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminReturnsScreen))),
          TextDirection.rtl);
      expect(inTile(waiting, find.text('مرتجع #3')), findsOneWidget);
      expect(inTile(waiting, find.textContaining('المنتج #1')), findsOneWidget);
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
      await pumpReturns(tester, locale: PlatformAdminHarness.arabic);

      expect(find.text('اختر سوقًا واحدًا لعرض مرتجعاته.'), findsOneWidget);
    });

    testWidgets('the tiles start at the right edge',
        (WidgetTester tester) async {
      await pumpReturns(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      final double screenRight =
          tester.getTopRight(find.byType(PlatformAdminReturnsScreen)).dx;
      expect(
          tester.getTopRight(tile(waiting)).dx, greaterThan(screenRight - 40));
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
        await pumpReturns(tester,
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
      service.onReturns = (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformReturnPage>.success(
              PlatformReturnPage.fromJson(<String, dynamic>{
            ...fixtureData('returns_owner_sa_page_1_of_2'),
            'returns': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 123456789,
                'status':
                    'a_very_long_status_the_app_has_never_heard_of_before',
                'requested_at': '2026-11-16T07:00:00Z',
                'order_id': 987654321,
                'product_id': 123456,
              },
            ],
          }, fixtureMeta('returns_owner_sa_page_1_of_2')));
      await pumpReturns(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));
      service.onReturns = (String market, int page, int? windowDays) async =>
          unreachable<PlatformReturnPage>();
      await controller.loadMoreReturns();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Could not reach the server'), findsOneWidget);
    });
  });
}
