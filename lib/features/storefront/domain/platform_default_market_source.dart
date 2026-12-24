import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/platform_default_market.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// Asks the server which market the platform serves whoever has chosen none (A1-03).
///
/// The default market is a decision an administrator records on the server, not a constant in a build: moving it must move a seller who
/// has chosen no market of their own, without shipping a new app. `GET api/v1/storefronts` answers it in `default_country`, needs no
/// token, and is the same answer the customer app reads.
///
/// It never throws and never guesses. A request that fails, a route the server does not know and a body that is not an object answer
/// [PlatformDefaultMarket.noAnswer], and the app keeps the market it had; an object whose `default_country` is missing or is
/// not a country code answers a market of null, which forgets a default the server has withdrawn. A market this build has never heard of
/// is an answer like any other.
class PlatformDefaultMarketSource {
  const PlatformDefaultMarketSource(this._client);

  final DioClient _client;

  static final RegExp _countryCode = RegExp(r'^[A-Z]{2}$');

  Future<PlatformDefaultMarket> defaultMarket() async {
    try {
      final Response<dynamic> response = await _client.get(AppConstants.storefrontsUri);
      final dynamic body = response.data;
      if (body is! Map<String, dynamic>) {
        return const PlatformDefaultMarket.noAnswer();
      }

      final Object? named = body['default_country'];

      final String code = named is String ? named.trim().toUpperCase() : '';

      return PlatformDefaultMarket.answered(_countryCode.hasMatch(code) ? code : null);
    } catch (_) {
      return const PlatformDefaultMarket.noAnswer();
    }
  }
}
