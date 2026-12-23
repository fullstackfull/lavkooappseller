import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/storefront_pause.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/paused_market_notice.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import 'market_selector/support/harness.dart';
import 'market_selector/support/market_support.dart';

/// K-V4: a paused market, and the seller being told WHICH market it is.
///
/// The platform has had one maintenance switch since it had one market, and the maintenance screen of this app had no market in it at all. A
/// seller who works in Kuwait and in Saudi Arabia saw the same screen whichever of them had been stopped, and could not tell which.
///
/// The first tests are the ones that protect what exists: an answer with no per-market block, and a platform whose markets are all selling,
/// read as no markets stopped, and the notice draws nothing -- so the screen a single-market platform shows is byte for byte what it was.
void main() {
  Map<String, dynamic> pauseOf(String country, {String? message, String? mode = 'maintenance', String state = 'paused'}) => <String, dynamic>{
        'country': country,
        'state': state,
        'mode': mode,
        'message': message,
        'until': null,
      };

  group('reading what the server sent', () {
    test('an answer with no block at all is no markets stopped', () {
      expect(StorefrontPause.mapFromJson(null), isEmpty);
      expect(StorefrontPause.mapFromJson(<String, dynamic>{}), isEmpty);
    });

    test('an answer this build cannot read is no markets stopped, and never an exception', () {
      expect(StorefrontPause.mapFromJson('paused'), isEmpty);
      expect(StorefrontPause.mapFromJson(<String, dynamic>{'KW': 'paused'}), isEmpty);
      expect(StorefrontPause.mapFromJson(<String, dynamic>{'KW': <String, dynamic>{'state': 'paused'}}), isEmpty, reason: 'an entry with no country names no market');
    });

    test('a stopped market is read with its mode, its message and its country in one case', () {
      final Map<String, StorefrontPause> stopped = StorefrontPause.mapFromJson(<String, dynamic>{
        'kw': pauseOf(' kw ', message: 'Back on Sunday'),
      });

      expect(stopped.keys, <String>['KW']);
      expect(stopped['KW']!.state, 'paused');
      expect(stopped['KW']!.mode, 'maintenance');
      expect(stopped['KW']!.message, 'Back on Sunday');
      expect(stopped['KW']!.until, isNull);
    });

    test('a message the operator did not write is null and not an empty line', () {
      expect(StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW', message: '   ')})['KW']!.message, isNull);
      expect(StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW', mode: null)})['KW']!.mode, isNull);
    });
  });

  group('the market the seller is working in', () {
    final Map<String, StorefrontPause> stopped = StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW')});

    test('is found when it is the one that stopped', () {
      expect(stopped.ofMarket(MarketScope.kuwait)?.country, 'KW');
    });

    test('is not found when that market is selling', () {
      expect(stopped.ofMarket(MarketScope.saudiArabia), isNull);
    });

    test('All Markets is no one market, so it can never be the one that stopped', () {
      expect(stopped.ofMarket(MarketScope.allMarkets), isNull);
      expect(stopped.ofMarket(null), isNull);
    });
  });

  group('what the seller is shown', () {
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      preferences = await SharedPreferences.getInstance();
    });

    Future<void> show(WidgetTester tester, {required Map<String, StorefrontPause> stopped, required MarketScope market}) async {
      final SellerMarketController controller = controllerOn(preferences);
      await controller.choose(market);

      await tester.pumpWidget(await MarketHarness.app(
        tester,
        home: Scaffold(body: Center(child: PausedMarketNotice(marketController: controller, pauses: stopped))),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('nothing at all when no market is stopped', (WidgetTester tester) async {
      await show(tester, stopped: const <String, StorefrontPause>{}, market: MarketScope.kuwait);

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('nothing when the market the seller works in is selling', (WidgetTester tester) async {
      await show(tester, stopped: StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW')}), market: MarketScope.saudiArabia);

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('the market by name when it is the one that stopped', (WidgetTester tester) async {
      await show(tester, stopped: StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW')}), market: MarketScope.kuwait);

      expect(find.textContaining('Kuwait'), findsOneWidget);
    });

    testWidgets('and the operator\'s own words about it, when they wrote any', (WidgetTester tester) async {
      await show(
        tester,
        stopped: StorefrontPause.mapFromJson(<String, dynamic>{'KW': pauseOf('KW', message: 'Back on Sunday')}),
        market: MarketScope.kuwait,
      );

      expect(find.text('Back on Sunday'), findsOneWidget);
    });

    testWidgets('a market this build was not made for is said by its code when it is the one that stopped', (WidgetTester tester) async {
      const MarketScope jordan = MarketScope(countryCode: 'JO', currencyCode: 'JOD', decimals: 3);
      await preferences.setString(
          AppConstants.storefrontServerMarkets, '[{"country":"JO","currency":"JOD","currency_decimals":3}]');
      await show(tester, stopped: StorefrontPause.mapFromJson(<String, dynamic>{'JO': pauseOf('JO')}), market: jordan);

      expect(find.textContaining('JO'), findsOneWidget);
    });

    testWidgets('and nothing is said of it to a seller who works in another', (WidgetTester tester) async {
      await show(tester, stopped: StorefrontPause.mapFromJson(<String, dynamic>{'JO': pauseOf('JO')}), market: MarketScope.kuwait);

      expect(find.byType(Text), findsNothing);
    });
  });

  /// K-V4 again, and the half the cases above could not see: WHERE the notice is, and whether a pause can get to it.
  ///
  /// Everything above pumps the notice on its own with the answer handed in, which measures what it DRAWS. It says nothing about whether a
  /// seller ever arrives at a screen that draws it, and until 2026-12-04 they did not: the only placement was `MaintenanceScreen`, and that
  /// screen is pushed by `SplashController` and by the push handler on the PLATFORM-wide `maintenanceStatus`, which one paused market does
  /// not set. The notice was correct and unreachable.
  ///
  /// Two things changed and both are read here. It now sits first in the home screen's own column, which is where a working seller is; and
  /// because that screen STAYS MOUNTED while they work, the notice follows the config instead of reading it once, so a market paused while
  /// the seller is looking at the screen appears without them navigating anywhere. That second half is the one the maintenance push needs:
  /// the handler calls `initConfig()`, which re-asks the server and notifies, and nothing else in the app was listening for this.
  group('a pause the seller can actually be reached by', () {
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      preferences = await SharedPreferences.getInstance();
    });

    tearDown(GetIt.instance.reset);

    Map<String, dynamic> configNaming(Map<String, dynamic> pauses) => <String, dynamic>{'storefront_pause': pauses};

    Future<_ServerAnswer> showNotice(WidgetTester tester, {SellerMarketController? market}) async {
      final _ServerAnswer server = _ServerAnswer();

      await tester.pumpWidget(await MarketHarness.app(
        tester,
        providers: <ChangeNotifierProvider<SplashController>>[
          ChangeNotifierProvider<SplashController>.value(value: server),
        ],
        home: Scaffold(body: Center(child: PausedMarketNotice(marketController: market))),
      ));
      await tester.pumpAndSettle();

      return server;
    }

    testWidgets('appears while the seller is looking at the screen, without them going anywhere', (WidgetTester tester) async {
      final SellerMarketController market = controllerOn(preferences);
      await market.choose(MarketScope.kuwait);

      final _ServerAnswer server = await showNotice(tester, market: market);

      expect(find.byType(Text), findsNothing, reason: 'the market is selling, so the screen is what it was');

      server.serve(configNaming(<String, dynamic>{'KW': pauseOf('KW', message: 'Back on Sunday')}));
      await tester.pumpAndSettle();

      expect(find.textContaining('Kuwait'), findsOneWidget, reason: 'the push re-asked the server, and nobody had to navigate for this');
      expect(find.text('Back on Sunday'), findsOneWidget);
    });

    testWidgets('and goes again when that market is selling again', (WidgetTester tester) async {
      final SellerMarketController market = controllerOn(preferences);
      await market.choose(MarketScope.kuwait);

      final _ServerAnswer server = await showNotice(tester, market: market);
      server.serve(configNaming(<String, dynamic>{'KW': pauseOf('KW')}));
      await tester.pumpAndSettle();
      expect(find.textContaining('Kuwait'), findsOneWidget);

      server.serve(configNaming(<String, dynamic>{}));
      await tester.pumpAndSettle();

      expect(find.byType(Text), findsNothing, reason: 'the market is open again and the seller is told nothing');
    });

    testWidgets('says nothing on a build with storefronts off, whatever the server sends', (WidgetTester tester) async {
      final _ServerAnswer server = await showNotice(tester);

      server.serve(configNaming(<String, dynamic>{'KW': pauseOf('KW')}));
      await tester.pumpAndSettle();

      expect(
        find.byType(Text),
        findsNothing,
        reason: 'the container registers no SellerMarketController while storefronts are off, so no market is the sellers and nothing is said',
      );
    });

    /// The placement itself, and this one READS TEXT, which is its limit and is stated rather than waved away.
    ///
    /// No test in this repository pumps `HomePageScreen`: it reads ten controllers and fires the shop, catalogue, cart, wallet and
    /// analytics requests from `initState`, and standing all of that up would measure the harness more than the screen. So this asserts
    /// that the screen's source puts the notice in the column it builds, and nothing about how it renders -- the cases above do that. A
    /// placement that was moved or deleted would fail here, which is the regression that would make every case above vacuous again.
    test('the home screen is where the notice is placed, first in its column', () {
      final String home = File('lib/features/home/screens/home_page_screen.dart').readAsStringSync();

      expect(home, contains("import 'package:syriacosmeticsmanger/features/storefront/widgets/paused_market_notice.dart';"));

      final RegExp firstInTheColumn = RegExp(
        r'children: \[\s*(//[^\n]*\n\s*)*const Padding\(\s*padding: EdgeInsets\.symmetric\(horizontal: Dimensions\.paddingSizeSmall\),\s*child: PausedMarketNotice\(\),\s*\),',
      );

      expect(
        firstInTheColumn.hasMatch(home),
        isTrue,
        reason: 'the notice must be the first child of the home screen column: a stopped market outranks everything else on that screen',
      );
    });
  });
}


/// A [SplashController] whose config is whatever the test last served, notifying as the real one does when `initConfig()` answers.
///
/// `initConfig()` itself goes to the network, so the controller is driven at the seam the push actually moves: a new `ConfigModel` and a
/// `notifyListeners()`. Everything else about the controller is the real class.
class _ServerAnswer extends SplashController {
  _ServerAnswer() : super(serviceInterface: _UnusedSplashService());

  ConfigModel? _answer;

  @override
  ConfigModel? get configModel => _answer;

  void serve(Map<String, dynamic> json) {
    _answer = ConfigModel()..storefrontPause = StorefrontPause.mapFromJson(json['storefront_pause']);
    notifyListeners();
  }
}

class _UnusedSplashService extends Fake implements SplashServiceInterface {}
