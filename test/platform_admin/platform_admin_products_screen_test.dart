import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_products_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_product_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// One market's live products and their stock, as the platform owner and a
/// country manager meet them.
///
/// This answer is of ONE market, as a market's orders are, so the screen's first
/// state is a choice and not a list. It differs from the other two drill-downs in
/// one way, and these tests are mostly about that way: there is NO window. Stock
/// is the state of the shelf now, so the screen names no days and changing the
/// window changes nothing about what is asked for or shown.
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

  /// The products screen, with what it asks for already answered.
  Future<void> pumpProducts(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadProducts();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminProductsScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder tile(int id) => find.byWidgetPredicate((Widget widget) =>
      widget is PlatformProductTile && widget.product.id == id);

  Finder inTile(int id, Finder what) =>
      find.descendant(of: tile(id), matching: what);

  List<int> shownIds(WidgetTester tester) => tester
      .widgetList<PlatformProductTile>(find.byType(PlatformProductTile))
      .map((PlatformProductTile t) => t.product.id)
      .toList();

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  /// The four products of the Saudi pages, worst shelf first, as the server orders them.
  const int emptyShelf = 7;
  const int oversold = 4;
  const int nearlyOut = 9;
  const int wellStocked = 11;

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpProducts(tester);

      expect(find.text('Choose one market to see its stock.'), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing,
          reason: 'nothing is on the way');
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpProducts(tester);
      await controller.loadProducts(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('products')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpProducts(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('products')),
          <String>['products SA p1']);
      expect(shownIds(tester), <int>[emptyShelf, oversold]);
    });
  });

  group('one market\'s products', () {
    setUp(signIn);

    testWidgets(
        'are shown in the order the server gave them, shortest stock first',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      expect(shownIds(tester), <int>[emptyShelf, oversold]);
    });

    testWidgets(
        'read as the product\'s name, its stock, the limit it was read against, and where it ships from',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      expect(
          inTile(emptyShelf, find.text('Shelf Empty Serum')), findsOneWidget);
      expect(
          inTile(emptyShelf, find.textContaining('Stock: 0')), findsOneWidget);
      expect(
          inTile(emptyShelf, find.textContaining('Limit 5')), findsOneWidget);
      expect(
          inTile(emptyShelf, find.textContaining('In house')), findsOneWidget);
      expect(inTile(oversold, find.text('Oversold Cleanser')), findsOneWidget);
      expect(
          inTile(oversold, find.textContaining('Stock: -3')), findsOneWidget);
      expect(inTile(oversold, find.textContaining('aramex')), findsOneWidget,
          reason:
              'a carrier is shown by its own code, which is what the platform calls it');
    });

    testWidgets(
        'carry no price and no shop, because the answer they are made from has neither',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      for (final String forbidden in <String>[
        'SAR',
        'ر.س',
        '\$',
        'Price',
        'Seller',
        'Shop',
        'Vendor',
        'Store'
      ]) {
        expect(
            PlatformAdminHarness.texts(tester)
                .where((String text) => text.contains(forbidden)),
            isEmpty,
            reason: forbidden);
      }
    });

    testWidgets(
        'say when the stock was read and NAME NO DAYS: there is no window over a shelf',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      expect(find.textContaining('Updated'), findsOneWidget);
      expect(find.textContaining('days'), findsNothing);
      expect(find.textContaining('30'), findsNothing,
          reason: 'the window the overview is showing says nothing here');
    });

    testWidgets(
        'are asked for the same way whatever window the overview is showing',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      controller.selectWindow(7);
      await controller.loadProducts();
      await tester.pump();

      // Nothing was asked for a second time: the stock already held is the stock
      // of this market, and the days have no part in its key.
      expect(service.calls.where((String call) => call.startsWith('products')),
          isEmpty);
      expect(shownIds(tester), <int>[emptyShelf, oversold]);
    });

    testWidgets(
        'a market with nothing on its shelves says so instead of showing an empty page',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'KW');

      expect(find.text('No products on sale in this market.'), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNothing);
    });

    testWidgets(
        'one market\'s products are not shown as another\'s: the two lists are kept apart',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');
      expect(shownIds(tester), <int>[emptyShelf, oversold]);

      controller.selectMarket('KW');
      await controller.loadProducts();
      await tester.pump();
      expect(shownIds(tester), isEmpty);

      controller.selectMarket('SA');
      await controller.loadProducts();
      await tester.pump();
      expect(shownIds(tester), <int>[emptyShelf, oversold]);
    });

    testWidgets(
        'moving to another market shows nothing of the one before while the next is on the way',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformProductPage>> gate =
          Gate<PlatformAdminResult<PlatformProductPage>>();
      service.onProducts = (String market, int page) => gate.future;

      await tester.tap(marketChip('Kuwait'));
      await tester.pump();

      expect(find.byType(PlatformProductTile), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.open(PlatformAdminResult<PlatformProductPage>.success(
          FakePlatformAdminService.productsOf('KW', 1)));
      await tester.pump();
      expect(find.text('No products on sale in this market.'), findsOneWidget);
    });
  });

  group('what a shelf says', () {
    setUp(signIn);

    testWidgets(
        'a shelf at zero is out of stock, and one below zero is sold beyond stock',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      expect(inTile(emptyShelf, find.text('Out of Stock')), findsOneWidget);
      expect(inTile(oversold, find.text('Sold beyond stock')), findsOneWidget);
    });

    testWidgets(
        'a shelf the server called low says so, and one with enough says nothing at all',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(inTile(nearlyOut, find.text('Low stock')), findsOneWidget);
      for (final String word in <String>[
        'Low stock',
        'Out of Stock',
        'Sold beyond stock'
      ]) {
        expect(inTile(wellStocked, find.text(word)), findsNothing,
            reason: word);
      }
      expect(inTile(wellStocked, find.textContaining('Stock: 40')),
          findsOneWidget);
    });

    testWidgets(
        'a product whose source the installation does not record says nothing about a source',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      // `fulfillment_source` is null on this row, which is not the same as in
      // house: an installation that never tracked it says nothing rather than
      // claiming the whole market ships itself.
      expect(
          inTile(wellStocked, find.textContaining('In house')), findsNothing);
      expect(inTile(wellStocked, find.textContaining('Unknown carrier')),
          findsNothing);
      expect(inTile(nearlyOut, find.textContaining('Unknown carrier')),
          findsOneWidget);
    });

    testWidgets('the server\'s own reading is used and not worked out again',
        (WidgetTester tester) async {
      // A row the app would read as fine, which the server called low: the tag is
      // the server's answer, because the counts this list drills into were made
      // from it.
      service.onProducts = (String market, int page) async =>
          PlatformAdminResult<PlatformProductPage>.success(
              PlatformProductPage.fromJson(<String, dynamic>{
            ...fixtureData('products_owner_sa_page_1_of_2'),
            'products': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 51,
                'name': 'Server Says Low',
                'stock': 900,
                'stock_limit': 5,
                'low': true,
                'oversold': false,
                'fulfillment_source': 'in_house',
              },
            ],
          }, fixtureMeta('products_owner_sa_page_1_of_2')));
      await pumpProducts(tester, market: 'SA');

      expect(inTile(51, find.text('Low stock')), findsOneWidget);
      expect(inTile(51, find.textContaining('Stock: 900')), findsOneWidget);
    });
  });

  group('more of them', () {
    setUp(signIn);

    testWidgets(
        'are offered when the server says there are more, added under the first, and then not offered',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');
      expect(find.text('Load more'), findsOneWidget);

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(service.calls, <String>['products SA p2']);
      expect(shownIds(tester),
          <int>[emptyShelf, oversold, nearlyOut, wellStocked]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('are not offered when the server says there are none',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'KW');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('show that they are on the way, in the place of the button',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');
      final Gate<PlatformAdminResult<PlatformProductPage>> gate =
          Gate<PlatformAdminResult<PlatformProductPage>>();
      service.onProducts = (String market, int page) => gate.future;

      await tester.tap(find.text('Load more'));
      await tester.pump();

      expect(find.text('Load more'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNWidgets(2));
      gate.open(PlatformAdminResult<PlatformProductPage>.success(
          FakePlatformAdminService.productsOf('SA', 2)));
      await tester.pump();
      expect(find.byType(PlatformProductTile), findsNWidgets(4));
    });

    testWidgets(
        'a page that cannot be had says so above the list, keeps the list, and can be asked for again',
        (WidgetTester tester) async {
      await pumpProducts(tester, market: 'SA');
      service.onProducts =
          (String market, int page) async => unreachable<PlatformProductPage>();

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNWidgets(2));
      expect(find.text('Load more'), findsOneWidget);
    });
  });

  group('when they cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onProducts =
          (String market, int page) async => unreachable<PlatformProductPage>();
      await pumpProducts(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNothing);

      service.onProducts = (String market, int page) async =>
          PlatformAdminResult<PlatformProductPage>.success(
              FakePlatformAdminService.productsOf(market, page));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformProductTile), findsNWidgets(2));
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onProducts = (String market, int page) async =>
          refused<PlatformProductPage>('error_market_not_allowed');
      await pumpProducts(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing,
          reason: 'asking again would be refused again');

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(find.text('Choose one market to see its stock.'), findsOneWidget);
    });

    testWidgets(
        'a grant that does not include the products at all says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onProducts = (String market, int page) async =>
          refused<PlatformProductPage>('error_capability_not_allowed');
      await pumpProducts(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformProductTile), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a product until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformProductPage>> gate =
          Gate<PlatformAdminResult<PlatformProductPage>>();
      service.onProducts = (String market, int page) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadProducts();

      await pumpProducts(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformProductTile), findsNothing);
      expect(find.text('No products on sale in this market.'), findsNothing,
          reason: 'not yet known to be none');
      gate.open(PlatformAdminResult<PlatformProductPage>.success(
          FakePlatformAdminService.productsOf('SA', 1)));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformProductTile), findsNWidgets(2));
    });

    testWidgets('pulling down asks for the first page again',
        (WidgetTester tester) async {
      await pumpProducts(tester,
          market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['products SA p1']);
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
      await pumpProducts(tester);

      expect(marketChip('My markets'), findsOneWidget);
      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpProducts(tester);

      controller.selectMarket('SA');
      await controller.loadProducts();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('products SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpProducts(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminProductsScreen))),
          TextDirection.rtl);
      expect(
          inTile(emptyShelf, find.textContaining('مخزون: 0')), findsOneWidget);
      expect(
          inTile(oversold, find.text('مبيع أكثر من المتاح')), findsOneWidget);
      expect(inTile(emptyShelf, find.textContaining('تنفيذ داخلي')),
          findsOneWidget);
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
      await pumpProducts(tester, locale: PlatformAdminHarness.arabic);

      expect(find.text('اختر سوقًا واحدًا لعرض مخزونه.'), findsOneWidget);
    });

    testWidgets('the tiles start at the right edge',
        (WidgetTester tester) async {
      await pumpProducts(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      final double screenRight =
          tester.getTopRight(find.byType(PlatformAdminProductsScreen)).dx;
      expect(tester.getTopRight(tile(emptyShelf)).dx,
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
        await pumpProducts(tester,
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
        'and with a failure above the list, a very long product name and a carrier nobody has heard of',
        (WidgetTester tester) async {
      service.onProducts = (String market, int page) async =>
          PlatformAdminResult<PlatformProductPage>.success(
              PlatformProductPage.fromJson(<String, dynamic>{
            ...fixtureData('products_owner_sa_page_1_of_2'),
            'products': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 123456789,
                'name':
                    'A product whose name goes on and on and on past the end of any phone ever made',
                'stock': -123456,
                'stock_limit': 987654,
                'low': false,
                'oversold': true,
                'fulfillment_source':
                    'a_carrier_code_nobody_has_ever_heard_of_before',
              },
            ],
          }, fixtureMeta('products_owner_sa_page_1_of_2')));
      await pumpProducts(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));
      service.onProducts =
          (String market, int page) async => unreachable<PlatformProductPage>();
      await controller.loadMoreProducts();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Could not reach the server'), findsOneWidget);
    });
  });
}
