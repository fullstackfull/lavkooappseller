import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sellers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_staff_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_seller_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// One market's shops, as the platform owner and a country manager meet them.
///
/// Three things here are this screen's own, and most of these tests are about
/// them. The shop is NAMED and the person behind it is not, so a test that found
/// a personal name on the screen would be finding a leak. Some of the answer is
/// the market's rather than a shop's -- the platform's own catalogue and the
/// counts of who may work here -- and none of that may read as one more shop.
/// And each of those counts says whether it is kept and enforced before it shows
/// a figure, because "nobody holds Kuwait" and "scopes are off, so everybody
/// holds Kuwait" are opposite facts that look identical in a number.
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

  /// The shops screen, with what it asks for already answered.
  Future<void> pumpSellers(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadSellers();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminSellersScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder tile(int sellerId) => find.byWidgetPredicate((Widget widget) =>
      widget is PlatformSellerTile && widget.seller.sellerId == sellerId);

  Finder inTile(int sellerId, Finder what) =>
      find.descendant(of: tile(sellerId), matching: what);

  List<int> shownIds(WidgetTester tester) => tester
      .widgetList<PlatformSellerTile>(find.byType(PlatformSellerTile))
      .map((PlatformSellerTile t) => t.seller.sellerId)
      .toList();

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  /// An answer of one market, with the two scopes and the rows a test asks for.
  PlatformSellerPage answer({
    String market = 'SA',
    required Map<String, dynamic> employees,
    required Map<String, dynamic> shopPrincipals,
    int inHouseProducts = 4,
    List<Map<String, dynamic>> rows = const <Map<String, dynamic>>[],
  }) =>
      PlatformSellerPage.fromJson(<String, dynamic>{
        ...fixtureData('sellers_owner_sa_page_1_of_2'),
        'market': market,
        'in_house_products': inHouseProducts,
        'allowed_staff': <String, dynamic>{
          'admin': employees,
          'seller': shopPrincipals,
        },
        'sellers': rows,
      }, <String, dynamic>{
        ...fixtureMeta('sellers_owner_sa_page_1_of_2'),
        'has_more': false,
      });

  /// Both scopes kept and enforced, which is the world the Saudi fixture is in.
  const Map<String, dynamic> keptAndEnforced = <String, dynamic>{
    'recorded': true,
    'enforced': true,
    'scoped_to_this_market': 1,
    'without_a_scope': 2,
    'shops_granted_this_market': 3,
    'staff_granted_this_market': 6,
    'reason': null,
  };

  const Map<String, dynamic> notRecorded = <String, dynamic>{
    'recorded': false,
    'enforced': false,
    'reason': 'not_recorded',
  };

  /// The Saudi shops, largest holding first.
  const int biggestShop = 10;
  const int waitingShop = 7;
  const int secondPage = 3;

  /// The one shop of the market whose shops' own scope is not kept.
  const int unnamedShop = 12;

  const String scopesOff =
      'Market scopes are switched off here, so every principal reaches every market.';
  const String scopesUnrecorded =
      'This platform does not record who may reach a market, so every principal reaches every one.';

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because this answer is of one market',
        (WidgetTester tester) async {
      await pumpSellers(tester);

      expect(find.text('Choose one market to see its shops.'), findsOneWidget);
      expect(find.byType(PlatformSellerTile), findsNothing);
    });

    testWidgets(
        'asks the server for nothing at all: a request for every market would be refused',
        (WidgetTester tester) async {
      await pumpSellers(tester);
      await controller.loadSellers(force: true);
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('sellers')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpSellers(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('sellers')),
          <String>['sellers SA p1']);
    });

    testWidgets('says nothing about who may work here until it has been told',
        (WidgetTester tester) async {
      await pumpSellers(tester);

      // Unknown is not unkept, and a count of people is not a thing to guess:
      // neither the figures nor the sentences that explain them away are shown
      // before an answer is held.
      expect(find.byType(PlatformMarketStaffPanel), findsNothing);
      for (final String sentence in <String>[scopesOff, scopesUnrecorded]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });
  });

  group('one market\'s shops', () {
    setUp(signIn);

    testWidgets('are shown largest holding first, as the server gave them',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      expect(shownIds(tester), <int>[biggestShop, waitingShop]);
    });

    testWidgets(
        'read as the trading name, where its approval stands, and how much of this market it holds',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      expect(inTile(biggestShop, find.text('Approved shop')), findsOneWidget);
      expect(inTile(biggestShop, find.text('Approved')), findsOneWidget);
      expect(inTile(biggestShop, find.textContaining('Vendor #10')),
          findsOneWidget);
      expect(inTile(biggestShop, find.textContaining('Shop Name #2')),
          findsOneWidget);
      expect(inTile(biggestShop, find.textContaining('Products: 9')),
          findsOneWidget);
      expect(inTile(waitingShop, find.text('Pending')), findsOneWidget);
    });

    testWidgets('name the shop and NOTHING of the person behind it',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      // The trading name is what the storefront publishes to every shopper. The
      // account holder's own name, e-mail and telephone number are not in this
      // answer at all, so anything of the sort on the screen would have been
      // invented here.
      for (final String forbidden in <String>[
        '@',
        'Owner',
        'Phone',
        'E-mail',
        'Email',
        '+9665'
      ]) {
        expect(
            PlatformAdminHarness.texts(tester)
                .where((String text) => text.contains(forbidden)),
            isEmpty,
            reason: forbidden);
      }
    });

    testWidgets(
        'say when the list was read and NAME NO DAYS: which shops sell here is a state',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      expect(find.textContaining('Updated'), findsOneWidget);
      expect(find.textContaining('days'), findsNothing);
      expect(find.textContaining('30'), findsNothing,
          reason: 'the window the overview is showing says nothing here');
    });

    testWidgets('are asked for the same way whatever window the overview shows',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      controller.selectWindow(7);
      await controller.loadSellers();
      await tester.pump();

      expect(service.calls.where((String call) => call.startsWith('sellers')),
          isEmpty);
      expect(shownIds(tester), <int>[biggestShop, waitingShop]);
    });

    testWidgets(
        'one market\'s shops are not shown as another\'s: the two lists are kept apart',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');
      expect(shownIds(tester), <int>[biggestShop, waitingShop]);

      controller.selectMarket('AE');
      await controller.loadSellers();
      await tester.pump();
      expect(shownIds(tester), <int>[unnamedShop]);

      controller.selectMarket('SA');
      await controller.loadSellers();
      await tester.pump();
      expect(shownIds(tester), <int>[biggestShop, waitingShop]);
    });

    testWidgets('a shop with no trading name says that, and is not named by id',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'AE');

      expect(inTile(unnamedShop, find.text('No trading name recorded')),
          findsOneWidget);
      // No shop row, so no shop id in the line and no word about its approval:
      // an account with no shop is not a shop whose approval is nothing.
      expect(inTile(unnamedShop, find.textContaining('Shop Name #')),
          findsNothing);
      expect(inTile(unnamedShop, find.textContaining('Vendor #12')),
          findsOneWidget);
    });
  });

  group('what belongs to the market and not to a shop', () {
    setUp(signIn);

    testWidgets(
        'the platform\'s own catalogue is shown apart, and never as one more shop',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      expect(find.text("The platform's own products"), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(PlatformMarketStaffPanel),
              matching: find.text('4')),
          findsOneWidget);
      // Two shops answered, two tiles: the platform is not a third row, and a
      // seller id of nothing is not an id.
      expect(find.byType(PlatformSellerTile), findsNWidgets(2));
      expect(shownIds(tester).where((int id) => id == 0), isEmpty);
    });

    testWidgets('who may work here is counted, in both its halves',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      expect(find.text('Who may work in this market'), findsOneWidget);
      expect(find.text('Employees who hold this market'), findsOneWidget);
      expect(find.text('Employees who reach every market'), findsOneWidget);
      expect(find.text('Shops granted this market'), findsOneWidget);
      expect(find.text('Shop staff granted this market'), findsOneWidget);
    });

    testWidgets('counts people and never names one',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      // `allowed_staff` carries counts and nothing else, so the panel can only
      // show counts: no name, no e-mail, no id of a person.
      expect(
          find.descendant(
              of: find.byType(PlatformMarketStaffPanel),
              matching: find.textContaining('#')),
          findsNothing);
    });

    testWidgets(
        'is still said for a market where no shop sells, because it is not about shops',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'KW');

      expect(find.text('No shop sells in this market.'), findsOneWidget);
      expect(find.byType(PlatformSellerTile), findsNothing);
      expect(find.text("The platform's own products"), findsOneWidget);
      expect(find.text('Who may work in this market'), findsOneWidget);
    });
  });

  group(
      'a scope this installation does not keep, or keeps and does not enforce',
      () {
    setUp(signIn);

    testWidgets(
        'a half that is kept but not enforced shows its figures AND says they bind nobody',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'AE');

      expect(find.text('Employees who hold this market'), findsOneWidget);
      expect(find.text(scopesOff), findsOneWidget);
    });

    testWidgets('a half that is not kept at all shows NO figure for itself',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'AE');

      // And not a nought in its place: nought shops granted this market is a
      // count that was made, which is a different answer from one nobody keeps.
      expect(find.text('Shops granted this market'), findsNothing);
      expect(find.text('Shop staff granted this market'), findsNothing);
      expect(find.text(scopesUnrecorded), findsOneWidget);
    });

    testWidgets('neither is said where the platform keeps and enforces both',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      for (final String sentence in <String>[scopesOff, scopesUnrecorded]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });

    testWidgets(
        'two halves that say the same thing say it ONCE, not twice over',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'KW');

      // Both halves of the Kuwaiti answer are unrecorded for the one reason. Two
      // copies of one sentence would read as two separate findings about the
      // platform.
      expect(find.text(scopesUnrecorded), findsOneWidget);
    });

    testWidgets(
        'a reason this app has never heard of is shown as the server said it',
        (WidgetTester tester) async {
      service.onSellers = (String market, int page) async =>
          PlatformAdminResult<PlatformSellerPage>.success(answer(
            employees: <String, dynamic>{
              ...notRecorded,
              'reason': 'scopes_are_being_rebuilt',
            },
            shopPrincipals: keptAndEnforced,
          ));
      await pumpSellers(tester, market: 'SA');

      expect(find.text('scopes_are_being_rebuilt'), findsOneWidget);
      expect(find.text(scopesUnrecorded), findsNothing,
          reason: 'the server gave a reason, and it is not this one');
    });

    testWidgets(
        'a half kept, enforced and explaining nothing shows its figures and no sentence',
        (WidgetTester tester) async {
      service.onSellers = (String market, int page) async =>
          PlatformAdminResult<PlatformSellerPage>.success(answer(
            employees: keptAndEnforced,
            shopPrincipals: keptAndEnforced,
            inHouseProducts: 0,
          ));
      await pumpSellers(tester, market: 'SA');

      expect(find.text('Shops granted this market'), findsOneWidget);
      expect(find.byType(PlatformSellerTile), findsNothing);
      expect(find.text('No shop sells in this market.'), findsOneWidget);
    });
  });

  group('more of them', () {
    setUp(signIn);

    testWidgets(
        'are offered when the server says there are more, added under the first, and then not offered',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');
      expect(find.text('Load more'), findsOneWidget);

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(service.calls, <String>['sellers SA p2']);
      expect(shownIds(tester), <int>[biggestShop, waitingShop, secondPage]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('are not offered when the server says there are none',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'AE');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets(
        'a page that cannot be had says so above the list, keeps the list, and can be asked for again',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');
      service.onSellers =
          (String market, int page) async => unreachable<PlatformSellerPage>();

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformSellerTile), findsNWidgets(2));
      expect(find.text('Load more'), findsOneWidget);
    });

    testWidgets(
        'the market\'s own figures stay the first page\'s, because the second page repeats them',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA');

      await tester.tap(find.text('Load more'));
      await tester.pump();
      await tester.pump();

      expect(find.text("The platform's own products"), findsOneWidget);
      expect(find.byType(PlatformMarketStaffPanel), findsOneWidget);
    });
  });

  group('when they cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onSellers =
          (String market, int page) async => unreachable<PlatformSellerPage>();
      await pumpSellers(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformSellerTile), findsNothing);

      service.onSellers = (String market, int page) async =>
          PlatformAdminResult<PlatformSellerPage>.success(
              FakePlatformAdminService.sellersOf(market, page));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformSellerTile), findsNWidgets(2));
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onSellers = (String market, int page) async =>
          refused<PlatformSellerPage>('error_market_not_allowed');
      await pumpSellers(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(find.text('Choose one market to see its shops.'), findsOneWidget);
    });

    testWidgets(
        'a grant that does not include the shops says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onSellers = (String market, int page) async =>
          refused<PlatformSellerPage>('error_capability_not_allowed');
      await pumpSellers(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformSellerTile), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a count until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformSellerPage>> gate =
          Gate<PlatformAdminResult<PlatformSellerPage>>();
      service.onSellers = (String market, int page) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadSellers();

      await pumpSellers(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformMarketStaffPanel), findsNothing);
      gate.open(PlatformAdminResult<PlatformSellerPage>.success(
          FakePlatformAdminService.sellersOf('SA', 1)));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformSellerTile), findsNWidgets(2));
    });

    testWidgets('pulling down asks for the first page again',
        (WidgetTester tester) async {
      await pumpSellers(tester, market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['sellers SA p1']);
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
      await pumpSellers(tester);

      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpSellers(tester);

      controller.selectMarket('SA');
      await controller.loadSellers();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls.where((String call) => call.startsWith('sellers SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpSellers(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminSellersScreen))),
          TextDirection.rtl);
      expect(inTile(biggestShop, find.text('موافقة')), findsOneWidget);
      expect(
          inTile(biggestShop, find.textContaining('بائع #10')), findsOneWidget);
      expect(find.text('منتجات المنصة نفسها'), findsOneWidget);
      expect(find.text('من يحق له العمل في هذا السوق'), findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets('says a scope that is switched off in Arabic too',
        (WidgetTester tester) async {
      await pumpSellers(tester,
          market: 'AE', locale: PlatformAdminHarness.arabic);

      expect(
          find.text(
              'نطاقات الأسواق موقوفة هنا، فكل مستخدم يصل إلى كل الأسواق.'),
          findsOneWidget);
      expect(find.text('لا يوجد اسم تجاري مسجّل'), findsOneWidget);
    });

    testWidgets('says a scope that is not recorded at all in Arabic too',
        (WidgetTester tester) async {
      await pumpSellers(tester,
          market: 'KW', locale: PlatformAdminHarness.arabic);

      expect(
          find.text(
              'هذه المنصة لا تسجّل من يحق له الوصول إلى سوق، فكل مستخدم يصل إلى كل الأسواق.'),
          findsOneWidget);
      expect(find.text('لا يبيع أي متجر في هذا السوق.'), findsOneWidget);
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
        await pumpSellers(tester,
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
        'and with a very long trading name, a status nobody has heard of, and very large counts',
        (WidgetTester tester) async {
      service.onSellers = (String market, int page) async =>
          PlatformAdminResult<PlatformSellerPage>.success(answer(
            employees: <String, dynamic>{
              'recorded': true,
              'enforced': false,
              'scoped_to_this_market': 123456789,
              'without_a_scope': 987654321,
              'reason':
                  'scopes_are_not_enforced_so_every_principal_reaches_every_market',
            },
            shopPrincipals: notRecorded,
            inHouseProducts: 123456789,
            rows: <Map<String, dynamic>>[
              <String, dynamic>{
                'seller_id': 99,
                'shop_id': 123456789,
                'shop_name':
                    'A trading name so long that no phone was ever going to show it on one line, and it is still going',
                'status': 'a_status_this_version_has_never_heard_of',
                'live_products': 987654321,
              },
            ],
          ));
      await pumpSellers(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 3000));

      expect(tester.takeException(), isNull);
      expect(find.text(scopesOff), findsOneWidget);
      // A word this version does not know is shown as the server said it, with
      // no colour claiming it means approved or turned down.
      expect(inTile(99, find.text('a_status_this_version_has_never_heard_of')),
          findsOneWidget);
    });
  });
}
