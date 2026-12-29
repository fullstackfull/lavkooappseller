import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/platform_default_market_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/seller_markets_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/seller_principal_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_scoped_state.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';

/// Takes what the shop says of its countries as the app opens: [StorefrontConfig.openWith].
void openWithTheMarketsOfTheShop(GetIt locator,
    {required bool? sellsInSeveralCountries}) {
  StorefrontConfig.openWith(sellsInSeveralCountries: sellsInSeveralCountries);
  if (StorefrontConfig.enabled) {
    registerStorefrontDependencies(locator);
  } else if (locator.isRegistered<SellerMarketController>()) {
    locator.unregister<SellerMarketController>();
  }
}

/// Registers the market the seller works in, and nothing at all while storefronts are off, so that an app of one country has no market
/// controller, screen or listener to speak of. It is called as the app is built and again once the shop has said whether it has several
/// countries, and registers once.
///
/// The controller is one for the app, because the tile that changes the market and the labels that show it must read the same one.
void registerStorefrontDependencies(GetIt locator, {bool? enabled}) {
  if (!(enabled ?? StorefrontConfig.enabled) ||
      locator.isRegistered<SellerMarketController>()) {
    return;
  }

  locator.registerLazySingleton<SellerMarketController>(
    () => SellerMarketController(
      marketChoice:
          SellerMarketChoice(locator<SharedPreferences>(), enabled: enabled),
      onMarketSwitched: reloadMarketScopedState,
      // The markets the token carries come from the server and nowhere else, so the picker offers what the seller was granted
      // rather than every market the build knows (K-09). A container with no client has no source, and the controller then holds
      // no grant at all, which is the app as it was before markets existed.
      principalSource: locator.isRegistered<DioClient>()
          ? SellerPrincipalSource(locator<DioClient>())
          : null,
      // The market the platform serves whoever has chosen none comes from the server too, so an administrator can move it without a
      // new build (A1-03). The same container rule: no client, no source, and the app keeps the market it has.
      defaultMarketSource: locator.isRegistered<DioClient>()
          ? PlatformDefaultMarketSource(locator<DioClient>())
          : null,
      // And which markets THIS seller may work in, each with its currency and scale, so that a market the shop opens after this
      // release can be offered, named and priced without a new build (A1-429). The same container rule: no client, no source, and
      // the picker offers the six this build carries, which is the app as it was.
      marketsSource: locator.isRegistered<DioClient>()
          ? SellerMarketsSource(locator<DioClient>())
          : null,
      storedMarkets: StoredServerMarkets(locator<SharedPreferences>()),
    ),
  );
}
