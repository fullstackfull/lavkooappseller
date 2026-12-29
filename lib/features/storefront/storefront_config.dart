import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';

/// Whether the app has markets at all: a seller works in one of them, and every request names it in `X-Storefront`.
///
/// The shop decides, with one switch in its panel, and says so in the settings the app opens with (`sells_in_several_countries`). A shop
/// that does not say goes by the build: off, unless it was made with `--dart-define=GCC_STOREFRONTS_ENABLED=true`.
class StorefrontConfig {
  const StorefrontConfig._();

  static const bool isBuiltIn = bool.fromEnvironment('GCC_STOREFRONTS_ENABLED');

  static bool? _saidByTheShop;

  static bool get enabled => _saidByTheShop ?? isBuiltIn;

  /// Takes what the shop says as the app opens, before its first page is drawn; null for a shop that does not say. It is not asked again
  /// while the app is in use, where a page drawn for one market would go on under none.
  static void openWith({required bool? sellsInSeveralCountries}) =>
      _saidByTheShop = sellsInSeveralCountries;

  /// The storefront header value for the seller's stored market choice.
  ///
  /// A missing, unknown or All Markets choice falls back to the default market,
  /// because a request always targets exactly one storefront.
  static String resolveHeaderValue(String? storedCountryCode) {
    final MarketScope scope = MarketScope.fromCountryCode(storedCountryCode) ??
        MarketScope.defaultScope;
    return scope.countryCode!;
  }

  /// For the questions that tell which markets may be named at all: asked in a market the account does not work in, they would be
  /// refused, and the app could never learn the markets it may leave for.
  static Options underNoMarket() =>
      Options(headers: <String, dynamic>{AppConstants.storefrontHeader: null});
}
