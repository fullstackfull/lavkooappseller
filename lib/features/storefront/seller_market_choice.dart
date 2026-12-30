import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The GCC market a seller works in. While storefronts are off there is no market to choose: every read answers All Markets and
/// nothing is written. While they are on, a seller works in one market at a time, because a request always targets one storefront.
class SellerMarketChoice {
  const SellerMarketChoice(
    this._preferences, {
    bool? enabled,
  }) : _enabled = enabled;

  final SharedPreferences _preferences;
  final bool? _enabled;

  bool get enabled => _enabled ?? StorefrontConfig.enabled;

  MarketScope current() {
    if (!enabled) {
      return MarketScope.allMarkets;
    }

    return marketNamed(_storedCountryCode()) ??
        marketNamed(_storedDefaultCountryCode()) ??
        MarketScope.defaultScope;
  }

  /// The market [code] names, as the server listed it or, for a device it has not told, as this build carries it (A1-429). It is what
  /// makes a market the shop opens after this release enterable at all: without it the code was stored and then silently resolved to
  /// the default on the next read.
  MarketScope? marketNamed(String? code) =>
      StoredServerMarkets(_preferences).marketNamed(code);

  /// Remembers the market the server says the platform serves whoever has chosen none, so that moving the default moves a seller who
  /// has chosen nothing (A1-03). An answer that names no market forgets what was remembered rather than keeping an answer the server has
  /// withdrawn. Nothing is written while storefronts are off.
  ///
  /// The code is kept as the server gave it, whether or not this device can make a market of it yet: the list of markets is a request of
  /// its own, and a default that arrives first is worked in the moment the list names it.
  Future<bool> rememberPlatformDefault(String? countryCode) {
    if (!enabled) {
      return Future<bool>.value(false);
    }

    return countryCode == null
        ? _preferences.remove(AppConstants.storefrontDefaultCountry)
        : _preferences.setString(
            AppConstants.storefrontDefaultCountry, countryCode);
  }

  /// The headers that name the storefront a request is for, read when they are asked for: the market the seller works in now, and
  /// none while storefronts are off.
  ///
  /// It names what [current] answers, so a request can never target a different market from the one the screens are showing — which it
  /// would the moment the market a seller works in comes from the server's default rather than from their own choice (A1-03).
  Map<String, String> requestHeaders() => <String, String>{
        if (enabled)
          AppConstants.storefrontHeader: current().countryCode ??
              StorefrontConfig.resolveHeaderValue(_storedCountryCode()),
      };

  /// The storefront a request sent now names, which is also the market a sale queued now was taken in; none while storefronts are off.
  String? storefrontCode() => requestHeaders()[AppConstants.storefrontHeader];

  /// Saves [scope] as the market to work in. All Markets is not a market a request can target, so it is refused.
  Future<bool> choose(MarketScope scope) {
    final String? countryCode = scope.countryCode;
    if (!enabled || countryCode == null) {
      return Future<bool>.value(false);
    }

    return _preferences.setString(AppConstants.storefrontCountry, countryCode);
  }

  String? _storedCountryCode() {
    final Object? stored = _preferences.get(AppConstants.storefrontCountry);
    return stored is String ? stored : null;
  }

  String? _storedDefaultCountryCode() {
    final Object? stored =
        _preferences.get(AppConstants.storefrontDefaultCountry);
    return stored is String ? stored : null;
  }
}
