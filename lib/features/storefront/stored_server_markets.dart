import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The markets the server last listed, kept on the device.
///
/// A market's money is written by [MarketMoney], which is read from the stored choice at the moment an amount is printed -- in a widget,
/// with no await and no controller in reach. So the server's answer has to be WHERE that reader can see it, which on this device means the
/// preferences, beside the chosen market itself.
///
/// It is a cache of an answer and never a source of truth: it is written only when the server answers, read only for a market the build
/// has no constant of its own for, and an unreadable or absent value is an empty list rather than an error. The six compiled markets stay
/// the floor for a device that has never been online, which is what they are for.
class StoredServerMarkets {
  const StoredServerMarkets(this._preferences);

  final SharedPreferences _preferences;

  /// Keeps [markets] as the server's last answer. An EMPTY list is not written: an answer that listed nothing is a seller with no grant
  /// or a request that failed, and forgetting what the device already knew would leave a market it is working in unwritable.
  Future<bool> remember(List<OfferedMarket> markets) async {
    if (markets.isEmpty) {
      return false;
    }

    return _preferences.setString(
      AppConstants.storefrontServerMarkets,
      OfferedMarket.stored(markets),
    );
  }

  List<OfferedMarket> read() => OfferedMarket.listFromStored(
        _preferences.get(AppConstants.storefrontServerMarkets),
      );

  /// The market the server listed for [country], or null when it listed none -- which is every market before the first answer.
  OfferedMarket? of(String? country) {
    final String code = (country ?? '').trim().toUpperCase();
    if (code.isEmpty) {
      return null;
    }

    for (final OfferedMarket market in read()) {
      if (market.country == code) {
        return market;
      }
    }

    return null;
  }
}
