import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// Asks the server which markets this seller may work in, with the currency and the scale of each (B-09, A1-429).
///
/// The app compiled the six GCC markets, so opening a seventh needed a release: the list, the names and the money all came from
/// constants. `GET api/v3/seller/seller-center/markets` answers the grant the seller's own account carries, each market with its
/// `country`, `currency` and `currency_decimals`, which is everything a screen needs to offer a market and print a price in it.
///
/// It never throws and never guesses. A request that fails, a route the server does not know and a body that is not an object answer an
/// EMPTY list, and the caller keeps what it had -- the markets of the last answer, and the six this build was released with. An entry
/// with no country or no currency is left out by {@link OfferedMarket}, because a market whose money is unknown is a market an amount
/// cannot be written in.
class SellerMarketsSource {
  const SellerMarketsSource(this._client);

  final DioClient _client;

  Future<List<OfferedMarket>> markets() async {
    try {
      final Response<dynamic> response =
          await _client.get(AppConstants.sellerMarketsUri,
              options: StorefrontConfig.underNoMarket());
      final dynamic body = response.data;

      return body is Map<String, dynamic>
          ? OfferedMarket.listFromJson(body['markets'])
          : const <OfferedMarket>[];
    } catch (_) {
      return const <OfferedMarket>[];
    }
  }
}
