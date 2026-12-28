import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/platform_default_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/seller_market_grant.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/platform_default_market_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/seller_markets_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/seller_principal_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/localization/served_market_name.dart';

/// What happens once the seller works in another market: what belonged to the market left is dropped, and what belongs to the
/// market entered is loaded.
typedef MarketSwitchHandler = Future<void> Function();

/// The market the seller works in, and the one way to change it.
class SellerMarketController extends ChangeNotifier {
  SellerMarketController({
    required SellerMarketChoice marketChoice,
    required MarketSwitchHandler onMarketSwitched,
    SellerPrincipalSource? principalSource,
    PlatformDefaultMarketSource? defaultMarketSource,
    SellerMarketsSource? marketsSource,
    StoredServerMarkets? storedMarkets,
  })  : _marketChoice = marketChoice,
        _onMarketSwitched = onMarketSwitched,
        _principalSource = principalSource,
        _defaultMarketSource = defaultMarketSource,
        _marketsSource = marketsSource,
        _storedMarkets = storedMarkets;

  final SellerMarketChoice _marketChoice;
  final MarketSwitchHandler _onMarketSwitched;
  final SellerPrincipalSource? _principalSource;
  final PlatformDefaultMarketSource? _defaultMarketSource;
  final SellerMarketsSource? _marketsSource;
  final StoredServerMarkets? _storedMarkets;
  Future<void>? _lastHandled;
  SellerMarketGrant _grant = const SellerMarketGrant.unrestricted();

  /// The market the seller works in, which is the choice the device holds and nothing else. There is one controller for the whole app
  /// and it outlives a sign-out, while the choice does not: holding the market apart from the device would label the screens with the
  /// market of the seller who signed out, and the requests of those screens name the stored choice.
  MarketScope get market => _marketChoice.current();

  SellerMarketGrant get grant => _grant;

  /// The market [code] names, out of the markets the server listed and then of those this build carries; null for a code neither knows.
  MarketScope? marketNamed(String? code) => _marketChoice.marketNamed(code);

  /// The markets to offer: the markets the token carries, out of the markets the SERVER lists, and every GCC market this build
  /// carries while the server has listed none — which is what the app has always offered. Narrowing by the grant keeps a seller
  /// from picking a market the server would refuse; it is not what stops them reaching it.
  ///
  /// The server's list comes FIRST once there is one (A1-429), which is the whole point: a market the shop opens after this release
  /// is in that answer and in no constant of this build, and the app can now offer it because `MarketScope.ofOfferedMarket()` makes
  /// a market out of the answer's own country, currency and scale. The six stay the floor for a device that has never been online,
  /// and every market is offered as the answer describes it, one of the six included.
  List<MarketScope> get markets => _grant.narrow(_offered());

  /// How the server calls the market of [code], or null when it has not listed it.
  ServedMarketName? servedNameOf(String code) =>
      _storedMarkets?.of(code)?.servedName;

  /// Every market the app may offer, before the grant narrows it.
  List<MarketScope> _offered() {
    final List<OfferedMarket> listed =
        _storedMarkets?.read() ?? const <OfferedMarket>[];

    if (listed.isEmpty) {
      return MarketScope.gccMarkets;
    }

    return listed
        .map((OfferedMarket market) => MarketScope.ofOfferedMarket(
              country: market.country,
              currency: market.currency,
              decimals: market.decimals,
            ))
        .toList(growable: false);
  }

  /// Asks the server which markets this seller may work in and remembers the answer, so that opening a market needs no app release
  /// (A1-429). A build with no source never asks and offers the six, which is the app as it was. An EMPTY answer changes nothing:
  /// a request that failed, or a grant that holds nothing the platform serves, must not take away the list the device had.
  Future<void> refreshMarkets() async {
    final SellerMarketsSource? source = _marketsSource;
    final StoredServerMarkets? stored = _storedMarkets;
    if (source == null || stored == null) {
      return;
    }

    final List<OfferedMarket> answered = await source.markets();
    if (answered.isEmpty) {
      return;
    }

    final List<MarketScope> before = markets;
    await stored.remember(answered);

    // The grant may have been answered first, and hold only markets that were not listed yet: a seller it could not be led
    // anywhere for then is led there now.
    if (!_sameMarkets(before, markets)) {
      await applyGrant(_grant);
    }
  }

  static bool _sameMarkets(List<MarketScope> before, List<MarketScope> after) {
    if (before.length != after.length) {
      return false;
    }

    for (int index = 0; index < before.length; index++) {
      if (before[index] != after[index]) {
        return false;
      }
    }

    return true;
  }

  /// Asks the server for the markets this token carries, and takes the answer. A build with no source never asks and stays
  /// unrestricted, which is the app as it was before markets existed.
  Future<void> refreshGrant() async {
    final SellerPrincipalSource? source = _principalSource;
    if (source == null) {
      return;
    }

    await applyGrant(await source.grant());
  }

  /// Asks the server which market the platform serves whoever has chosen none, and remembers the answer, so that moving the default on
  /// the server moves a seller who has chosen no market (A1-03). A seller who has chosen one is not moved and nothing notifies: their
  /// choice outranks the default and always did. A build with no source never asks.
  Future<void> refreshPlatformDefault() async {
    final PlatformDefaultMarketSource? source = _defaultMarketSource;
    if (source == null) {
      return;
    }

    final PlatformDefaultMarket answer = await source.defaultMarket();
    if (!answer.answered) {
      return;
    }

    final MarketScope marketBefore = market;
    await _marketChoice.rememberPlatformDefault(answer.countryCode);

    if (market != marketBefore) {
      notifyListeners();
    }
  }

  /// Takes the grant the server answered. A seller working in a market the grant does not hold is moved to the first market it
  /// does, and the screens are reloaded for it, because leaving them on a market every request will be refused in would show a
  /// seller an empty app with no reason given. A grant that holds nothing moves nobody: there is nowhere to move to.
  Future<void> applyGrant(SellerMarketGrant grant) async {
    _grant = grant;

    if (grant.allows(market)) {
      notifyListeners();
      return;
    }

    final List<MarketScope> granted = markets;
    if (granted.isEmpty) {
      notifyListeners();
      return;
    }

    await choose(granted.first);
    notifyListeners();
  }

  /// Saves [scope] as the market to work in. Moving to another market tells the screens and then hands over to the switch handler,
  /// which starts only once the handler of the switch before it has finished; choosing the market already worked in changes nothing
  /// but the saved choice. False when the market could not be saved.
  Future<bool> choose(MarketScope scope) async {
    // A market the token does not carry is not saved: the server refuses every request for it anyway, and saving it would leave
    // the app working in a market whose every screen answers 403.
    if (!_grant.allows(scope)) {
      return false;
    }

    final MarketScope marketLeft = market;
    if (!await _marketChoice.choose(scope)) {
      return false;
    }
    if (scope == marketLeft) {
      return true;
    }

    notifyListeners();
    await _handleSwitch();
    return true;
  }

  /// One switch is handled at a time, in the order the markets were chosen, so that what the handler of an older market loads can never
  /// land after, and over, what the handler of the newer market loaded. A handler that fails does not stop the ones behind it.
  Future<void> _handleSwitch() {
    final Future<void>? previous = _lastHandled;
    final Future<void> handled = previous == null
        ? _onMarketSwitched()
        : previous.then((_) => _onMarketSwitched());
    _lastHandled = handled.then((_) {}, onError: (Object _) {});
    return handled;
  }
}
