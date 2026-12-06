import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/seller_market_grant.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';

/// A1-429: **the apps learn their markets FROM the backend, not from a list inside themselves** -- the seller half.
///
/// The app offered `MarketScope.gccMarkets`, a Dart enum of six compiled into the build, so opening a seventh market meant a release in
/// both app stores however promptly the server listed it. Three things stood in the way and each is closed now: a market the build has no
/// constant for could not be PRICED (the currency and its scale lived in the enum), could not be NAMED (the names were a switch over the
/// six constants), and could not be OFFERED at all (`MarketScope` was an enum).
///
/// What this suite drives is the third: the controller offers the markets the SERVER listed, each made out of that answer's own country,
/// currency and scale, narrowed by the grant on the seller's own account -- with the six as the floor for a device that has never been
/// online, which is what they are for.
Future<SellerMarketController> _controller({
  required Map<String, Object> preferences,
  SellerMarketGrant grant = const SellerMarketGrant.unrestricted(),
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  final SharedPreferences stored = await SharedPreferences.getInstance();

  final SellerMarketController controller = SellerMarketController(
    marketChoice: SellerMarketChoice(stored, enabled: true),
    onMarketSwitched: () async {},
    storedMarkets: StoredServerMarkets(stored),
  );
  await controller.applyGrant(grant);

  return controller;
}

List<String?> _codesOf(List<MarketScope> markets) =>
    markets.map((MarketScope market) => market.countryCode).toList();

const String _theServersList = '['
    '{"country":"SA","currency":"SAR","currency_decimals":2,"active":true,"is_default":true},'
    '{"country":"KW","currency":"KWD","currency_decimals":3,"active":true,"is_default":false},'
    '{"country":"EG","currency":"EGP","currency_decimals":2,"active":true,"is_default":false}'
    ']';

void main() {
  test(
      'with no answer yet the picker offers the markets this build was released with',
      () async {
    final SellerMarketController controller =
        await _controller(preferences: <String, Object>{});

    expect(_codesOf(controller.markets), _codesOf(MarketScope.gccMarkets),
        reason:
            'the six are the floor for a device that has never been online');
  });

  test(
      'once the server has answered, the picker offers what it listed and not the build\'s six',
      () async {
    final SellerMarketController controller =
        await _controller(preferences: <String, Object>{
      'storefront_server_markets': _theServersList,
    });

    expect(_codesOf(controller.markets), <String>['SA', 'KW', 'EG'],
        reason:
            'a market the shop opened after this release is offered, and a market it closed is not');
  });

  test('a market only the server knows carries the money the server gave it',
      () async {
    final SellerMarketController controller =
        await _controller(preferences: <String, Object>{
      'storefront_server_markets': _theServersList,
    });

    final MarketScope egypt = controller.markets
        .firstWhere((MarketScope market) => market.countryCode == 'EG');

    expect(egypt.currencyCode, 'EGP');
    expect(egypt.decimals, 2);
    expect(egypt.isCompiledIntoThisBuild, isFalse,
        reason:
            'and the app knows it is reading an answer rather than a constant');
  });

  test(
      'a market the build DOES carry answers its own constant, even when the answer differs',
      () async {
    final SellerMarketController controller =
        await _controller(preferences: <String, Object>{
      // The server contradicting the build about one of the six: the build wins, because it is what an offline device has.
      'storefront_server_markets':
          '[{"country":"KW","currency":"WRONG","currency_decimals":1,"active":true,"is_default":false}]',
    });

    final MarketScope kuwait = controller.markets.single;

    expect(kuwait.currencyCode, MarketScope.kuwait.currencyCode);
    expect(kuwait.decimals, MarketScope.kuwait.decimals);
    expect(kuwait.isCompiledIntoThisBuild, isTrue);
  });

  test(
      'the grant narrows the server\'s list, including a market granted under a code this build has no constant for',
      () async {
    final SellerMarketController controller = await _controller(
      preferences: <String, Object>{
        'storefront_server_markets': _theServersList
      },
      grant: SellerMarketGrant.fromPrincipal(<String, dynamic>{
        'allowed_markets': <String>['EG', 'KW'],
      }),
    );

    expect(_codesOf(controller.markets), <String>['KW', 'EG'],
        reason:
            'Saudi Arabia is listed by the server and not granted to this seller, so it is not offered');
  });

  test(
      'a market the grant names and the server does not list is not offered, and is still reported as missing',
      () async {
    final SellerMarketGrant grant =
        SellerMarketGrant.fromPrincipal(<String, dynamic>{
      'allowed_markets': <String>['KW', 'JO'],
    });
    final SellerMarketController controller = await _controller(
      preferences: <String, Object>{
        'storefront_server_markets': _theServersList
      },
      grant: grant,
    );

    expect(_codesOf(controller.markets), <String>['KW'],
        reason:
            'the app offers a market the server lists; a grant is not a list of markets');
    expect(grant.holdsAMarketThisBuildCannotShow, isTrue,
        reason: 'and a screen can still say a granted market is missing');
  });

  test(
      'a seller may be moved into a market only the server knows, and the choice is kept',
      () async {
    final SellerMarketController controller =
        await _controller(preferences: <String, Object>{
      'storefront_server_markets': _theServersList,
    });
    final MarketScope egypt = controller.markets
        .firstWhere((MarketScope market) => market.countryCode == 'EG');

    expect(await controller.choose(egypt), isTrue,
        reason: 'before A1-429 this market could not be entered at all');
    expect(controller.market.countryCode, 'EG');
    expect(controller.market.currencyCode, 'EGP',
        reason: 'and the market it reads back carries its own money');
  });

  test('a market the server listed and the grant refuses cannot be chosen',
      () async {
    final SellerMarketController controller = await _controller(
      preferences: <String, Object>{
        'storefront_server_markets': _theServersList
      },
      grant: SellerMarketGrant.fromPrincipal(<String, dynamic>{
        'allowed_markets': <String>['KW'],
      }),
    );

    expect(
      await controller.choose(MarketScope.ofOfferedMarket(
          country: 'EG', currency: 'EGP', decimals: 2)),
      isFalse,
      reason:
          'the server refuses every request for it anyway, and storing it would leave the app working where every screen answers 403',
    );
  });

  test('a build with no source asks for nothing and offers the six', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences stored = await SharedPreferences.getInstance();
    final SellerMarketController controller = SellerMarketController(
      marketChoice: SellerMarketChoice(stored, enabled: true),
      onMarketSwitched: () async {},
    );

    await controller.refreshMarkets();

    expect(_codesOf(controller.markets), _codesOf(MarketScope.gccMarkets),
        reason: 'which is the app as it was before markets existed');
  });

  test('an empty answer does not take away the list the device had', () async {
    SharedPreferences.setMockInitialValues(
        <String, Object>{'storefront_server_markets': _theServersList});
    final SharedPreferences stored = await SharedPreferences.getInstance();
    final StoredServerMarkets markets = StoredServerMarkets(stored);

    expect(await markets.remember(const <OfferedMarket>[]), isFalse);

    final SellerMarketController controller = SellerMarketController(
      marketChoice: SellerMarketChoice(stored, enabled: true),
      onMarketSwitched: () async {},
      storedMarkets: markets,
    );

    expect(_codesOf(controller.markets), <String>['SA', 'KW', 'EG'],
        reason: 'a request that failed must not empty the picker');
  });
}
