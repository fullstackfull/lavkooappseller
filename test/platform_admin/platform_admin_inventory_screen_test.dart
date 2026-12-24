import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inventory_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// What one market's stock is promised to, as the platform owner and a country
/// manager meet it.
///
/// This answer is of ONE market and carries no window, as a market's stock does,
/// and those two go the same way here as they do there. What is its own is the
/// third thing: either half of the question may be one this installation does not
/// keep, and an unkept half has to be SAID and never drawn as a zero. Most of
/// these tests are about that, because it is the only place in the shell where
/// "nothing" and "not recorded" are different answers a reader would act on
/// differently.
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

  /// The promised-stock screen, with what it asks for already answered.
  Future<void> pumpInventory(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadInventory();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminInventoryScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder tile(int productId) => find.byWidgetPredicate((Widget widget) =>
      widget is PlatformInventoryTile && widget.row.productId == productId);

  Finder inTile(int productId, Finder what) =>
      find.descendant(of: tile(productId), matching: what);

  List<int> shownIds(WidgetTester tester) => tester
      .widgetList<PlatformInventoryTile>(find.byType(PlatformInventoryTile))
      .map((PlatformInventoryTile t) => t.row.productId)
      .toList();

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  /// An answer of one market, with the halves and the rows a test asks for.
  PlatformInventoryPage answer({
    String market = 'SA',
    required bool holds,
    required bool pools,
    String? reason,
    List<Map<String, dynamic>> rows = const <Map<String, dynamic>>[],
  }) =>
      PlatformInventoryPage.fromJson(<String, dynamic>{
        ...fixtureData('inventory_owner_sa_page_1_of_2'),
        'market': market,
        'recorded': <String, dynamic>{'holds': holds, 'pools': pools},
        'reason': reason,
        'products': rows,
      }, <String, dynamic>{
        ...fixtureMeta('inventory_owner_sa_page_1_of_2'),
        'has_more': false,
      });

  /// The Saudi rows, in the order the server gave them.
  const int shortPool = 4;
  const int heldAndWhole = 7;
  const int secondPage = 9;

  /// The one row of the market that keeps the holds and not the pools.
  const int holdsOnly = 11;

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpInventory(tester);

      expect(
          find.text('Choose one market to see what its stock is promised to.'),
          findsOneWidget);
      expect(find.byType(PlatformInventoryTile), findsNothing);
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpInventory(tester);
      await controller.loadInventory(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('inventory')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpInventory(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('inventory')),
          <String>['inventory SA p1']);
    });

    testWidgets(
        'says nothing about a half being unrecorded before the server has said so',
        (WidgetTester tester) async {
      await pumpInventory(tester);

      // Unknown is not unkept. Until an answer is held, neither sentence is
      // true, and a screen that guessed would be telling the viewer a fact about
      // the platform it has not been told.
      for (final String sentence in <String>[
        'Stock holds are not recorded here, so no row names units held for orders.',
        "Shared pools are not recorded here, so no row names a channel's share.",
        'This platform records neither stock holds nor shared pools, so there is nothing to list.',
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });
  });

  group('one market\'s promised stock', () {
    setUp(signIn);

    testWidgets('is shown in the order the server gave it, by product id',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      expect(shownIds(tester), <int>[heldAndWhole, shortPool]);
    });

    testWidgets(
        'reads as the product id, what is on the shelf, what is held for orders, and how it is divided',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      expect(inTile(heldAndWhole, find.textContaining('Product #7')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('Stock: 12')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('Holds: 2')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('Reserved: 9')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('Pools: 1')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('In house')),
          findsOneWidget);
    });

    testWidgets(
        'names the product by its id and never by a name: this answer carries none',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      // The stock list is the one made from the catalogue and it names the
      // product; this one is made from the counts. A name here would have been
      // invented.
      for (final String forbidden in <String>[
        'Shelf Empty Serum',
        'Oversold Cleanser',
        'SAR',
        'Price',
        'Seller',
        'Shop'
      ]) {
        expect(
            PlatformAdminHarness.texts(tester)
                .where((String text) => text.contains(forbidden)),
            isEmpty,
            reason: forbidden);
      }
    });

    testWidgets(
        'says when the counts were read and NAMES NO DAYS: there is no window over what is held now',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      expect(find.textContaining('Updated'), findsOneWidget);
      expect(find.textContaining('days'), findsNothing);
      expect(find.textContaining('30'), findsNothing,
          reason: 'the window the overview is showing says nothing here');
    });

    testWidgets('is asked for the same way whatever window the overview shows',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      controller.selectWindow(7);
      await controller.loadInventory();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('inventory')),
          isEmpty);
      expect(shownIds(tester), <int>[heldAndWhole, shortPool]);
    });

    testWidgets(
        'one market\'s counts are not shown as another\'s: the two lists are kept apart',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');
      expect(shownIds(tester), <int>[heldAndWhole, shortPool]);

      controller.selectMarket('AE');
      await controller.loadInventory();
      await tester.pump();
      expect(shownIds(tester), <int>[holdsOnly]);

      controller.selectMarket('SA');
      await controller.loadInventory();
      await tester.pump();
      expect(shownIds(tester), <int>[heldAndWhole, shortPool]);
    });
  });

  group('a half this installation does not keep', () {
    setUp(signIn);

    testWidgets('is said above the list, and no row shows a figure for it',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'AE');

      expect(
          find.text(
              "Shared pools are not recorded here, so no row names a channel's share."),
          findsOneWidget);
      expect(
          inTile(holdsOnly, find.textContaining('Holds: 1')), findsOneWidget);
      expect(inTile(holdsOnly, find.textContaining('Reserved: 6')),
          findsOneWidget);
      // And NOT a zero in the pools' place: a pool count of nought is a count
      // that was made, which is a different answer from one nobody keeps.
      expect(inTile(holdsOnly, find.textContaining('Pools')), findsNothing);
      expect(inTile(holdsOnly, find.textContaining('Short')), findsNothing);
    });

    testWidgets('is the other half when it is the holds that are not kept',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(answer(
            holds: false,
            pools: true,
            rows: <Map<String, dynamic>>[
              <String, dynamic>{
                'product_id': 3,
                'stock': 5,
                'fulfillment_source': 'in_house',
                'holds': null,
                'reserved_units': null,
                'pools': 2,
                'short_units': 0,
              },
            ],
          ));
      await pumpInventory(tester, market: 'SA');

      expect(
          find.text(
              'Stock holds are not recorded here, so no row names units held for orders.'),
          findsOneWidget);
      expect(inTile(3, find.textContaining('Pools: 2')), findsOneWidget);
      expect(inTile(3, find.textContaining('Holds')), findsNothing);
      expect(inTile(3, find.textContaining('Reserved')), findsNothing);
    });

    testWidgets('is said about neither half when the platform keeps both',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      for (final String sentence in <String>[
        'Stock holds are not recorded here, so no row names units held for orders.',
        "Shared pools are not recorded here, so no row names a channel's share.",
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });

    testWidgets(
        'with NEITHER half kept, the empty list says that and not that the market holds nothing',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'KW');

      expect(
          find.text(
              'This platform records neither stock holds nor shared pools, so there is nothing to list.'),
          findsOneWidget);
      expect(
          find.text(
              'Nothing in this market is held for an order or divided between channels.'),
          findsNothing,
          reason:
              'that sentence would be a claim about the market, where the fact is about the platform');
      expect(find.byType(PlatformInventoryTile), findsNothing);
    });

    testWidgets(
        'a market that keeps both halves and holds nothing says THAT instead',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(
              answer(holds: true, pools: true));
      await pumpInventory(tester, market: 'SA');

      expect(
          find.text(
              'Nothing in this market is held for an order or divided between channels.'),
          findsOneWidget);
      expect(
          find.text(
              'This platform records neither stock holds nor shared pools, so there is nothing to list.'),
          findsNothing);
    });

    testWidgets(
        'a reason this app has never heard of is shown as the server said it',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(answer(
              holds: false, pools: false, reason: 'inventory_paused_here'));
      await pumpInventory(tester, market: 'SA');

      expect(find.text('inventory_paused_here'), findsOneWidget);
      expect(
          find.text(
              'Nothing in this market is held for an order or divided between channels.'),
          findsNothing,
          reason: 'the server gave a reason, and it is not this one');
    });
  });

  group('a pool that could not give every share', () {
    setUp(signIn);

    testWidgets('is marked, and one that gave them all is not',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      expect(inTile(shortPool, find.text('Short')), findsOneWidget);
      expect(
          inTile(shortPool, find.textContaining('Short: 5')), findsOneWidget);
      expect(inTile(heldAndWhole, find.text('Short')), findsNothing,
          reason: 'this row is short of nothing');
    });

    testWidgets(
        'shows its shortfall at nought where pools ARE kept, because that is an answer',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');

      // "No pool here is short" is a fact worth stating; it is only the half
      // nobody keeps that must be left out.
      expect(inTile(heldAndWhole, find.textContaining('Short: 0')),
          findsOneWidget);
    });

    testWidgets('is not marked on a market whose pools are not kept at all',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'AE');

      expect(inTile(holdsOnly, find.text('Short')), findsNothing);
    });
  });

  group('more of them', () {
    setUp(signIn);

    testWidgets(
        'are offered when the server says there are more, added under the first, and then not offered',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');
      expect(find.text('Load more'), findsOneWidget);

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(service.calls, <String>['inventory SA p2']);
      expect(shownIds(tester), <int>[heldAndWhole, shortPool, secondPage]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('are not offered when the server says there are none',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'AE');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets(
        'a page that cannot be had says so above the list, keeps the list, and can be asked for again',
        (WidgetTester tester) async {
      await pumpInventory(tester, market: 'SA');
      service.onInventory = (String market, int page) async =>
          unreachable<PlatformInventoryPage>();

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformInventoryTile), findsNWidgets(2));
      expect(find.text('Load more'), findsOneWidget);
    });
  });

  group('when they cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          unreachable<PlatformInventoryPage>();
      await pumpInventory(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformInventoryTile), findsNothing);

      service.onInventory = (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(
              FakePlatformAdminService.inventoryOf(market, page));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformInventoryTile), findsNWidgets(2));
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          refused<PlatformInventoryPage>('error_market_not_allowed');
      await pumpInventory(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(
          find.text('Choose one market to see what its stock is promised to.'),
          findsOneWidget);
    });

    testWidgets(
        'a grant that does not include these counts says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          refused<PlatformInventoryPage>('error_capability_not_allowed');
      await pumpInventory(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformInventoryTile), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a count until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformInventoryPage>> gate =
          Gate<PlatformAdminResult<PlatformInventoryPage>>();
      service.onInventory = (String market, int page) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadInventory();

      await pumpInventory(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformInventoryTile), findsNothing);
      gate.open(PlatformAdminResult<PlatformInventoryPage>.success(
          FakePlatformAdminService.inventoryOf('SA', 1)));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformInventoryTile), findsNWidgets(2));
    });

    testWidgets('pulling down asks for the first page again',
        (WidgetTester tester) async {
      await pumpInventory(tester,
          market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['inventory SA p1']);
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
      await pumpInventory(tester);

      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpInventory(tester);

      controller.selectMarket('SA');
      await controller.loadInventory();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('inventory SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpInventory(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminInventoryScreen))),
          TextDirection.rtl);
      expect(inTile(heldAndWhole, find.textContaining('المنتج #7')),
          findsOneWidget);
      expect(inTile(heldAndWhole, find.textContaining('حجوزات: 2')),
          findsOneWidget);
      expect(inTile(shortPool, find.text('ناقص')), findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets('says an unkept half in Arabic too',
        (WidgetTester tester) async {
      await pumpInventory(tester,
          market: 'AE', locale: PlatformAdminHarness.arabic);

      expect(
          find.text(
              'المجموعات المشتركة غير مسجّلة هنا، فلا يذكر أي صف نصيب قناة.'),
          findsOneWidget);
    });

    testWidgets('says a platform that keeps neither half in Arabic too',
        (WidgetTester tester) async {
      await pumpInventory(tester,
          market: 'KW', locale: PlatformAdminHarness.arabic);

      expect(
          find.text(
              'هذه المنصة لا تسجّل حجوزات المخزون ولا المجموعات المشتركة، فلا شيء لعرضه.'),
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
        await pumpInventory(tester,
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
        'and with an unkept half said above very large figures and a carrier nobody has heard of',
        (WidgetTester tester) async {
      service.onInventory = (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(answer(
            holds: true,
            pools: false,
            rows: <Map<String, dynamic>>[
              <String, dynamic>{
                'product_id': 123456789,
                'stock': 987654321,
                'fulfillment_source':
                    'a_carrier_code_nobody_has_ever_heard_of_before',
                'holds': 456789,
                'reserved_units': 123456789,
                'pools': null,
                'short_units': null,
              },
            ],
          ));
      await pumpInventory(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));

      expect(tester.takeException(), isNull);
      expect(
          find.text(
              "Shared pools are not recorded here, so no row names a channel's share."),
          findsOneWidget);
    });
  });
}
