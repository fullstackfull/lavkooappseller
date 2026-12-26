import 'dart:convert';

import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/localization/served_market_name.dart';

/// One market the SERVER says this seller may work in, exactly as it answered it.
///
/// The app compiles the six GCC markets into [MarketScope] with their currencies and their decimals, which is why a seventh market the
/// shop opens is unusable to it even once the server lists it: the code is stored, and then nothing can name a price in it. This model is
/// the server's own answer instead -- the country, the currency and **how many decimals that currency is written with** -- so a market the
/// build has never heard of can still be written in.
///
/// `currency_decimals` is the key the backend added for this (`SellerMarketListing`), and it is a fact about the CURRENCY: three for the
/// dinars and the rial of Kuwait, Bahrain and Oman, two for the rest. It is deliberately not the platform's own `decimal_point_settings`,
/// which `GET market-config` serves for the market being worked in and which answers a different question.
class OfferedMarket {
  const OfferedMarket({
    required this.country,
    required this.currency,
    required this.decimals,
    required this.active,
    required this.isDefault,
    this.servedName = const ServedMarketName(),
  });

  /// The market as the server listed it, or null when the entry carries no country or no currency: a market with neither cannot be
  /// worked in, and inventing a currency for it would be the app guessing at money.
  static OfferedMarket? fromJson(Object? entry) {
    if (entry is! Map) {
      return null;
    }

    final String country = _text(entry['country']).toUpperCase();
    final String currency = _text(entry['currency']).toUpperCase();
    if (country.isEmpty || currency.isEmpty) {
      return null;
    }

    return OfferedMarket(
      country: country,
      currency: currency,
      // A server too old to send the scale is read, not refused: a dinar keeps the three decimals this build knows it by.
      decimals: entry['currency_decimals'] == null
          ? MarketScope.decimalsOfCurrency(currency)
          : decimalsFrom(entry['currency_decimals']),
      active: entry['active'] == true,
      isDefault: entry['is_default'] == true,
      servedName: ServedMarketName.fromJson(entry),
    );
  }

  final String country;
  final String currency;
  final int decimals;

  /// Whether the market is serving visitors. A seller prepares a catalogue before a storefront opens, so a market that is not yet
  /// active is still offered and said to be inactive.
  final bool active;

  final bool isDefault;

  /// How the shop calls the market, where its answer says it.
  final ServedMarketName servedName;

  /// @return the markets of an answer, in the order the server listed them, with any entry it could not read left out
  static List<OfferedMarket> listFromJson(Object? markets) {
    if (markets is! List) {
      return const <OfferedMarket>[];
    }

    return markets
        .map(OfferedMarket.fromJson)
        .whereType<OfferedMarket>()
        .toList(growable: false);
  }

  /// The list as a string a device can keep, and [listFromStored] reads back. The shape is the server's own, so a stored copy and a
  /// fresh answer are read by the same code.
  static String stored(List<OfferedMarket> markets) => jsonEncode(
        markets
            .map((OfferedMarket market) => <String, Object?>{
                  'country': market.country,
                  'currency': market.currency,
                  'currency_decimals': market.decimals,
                  'active': market.active,
                  'is_default': market.isDefault,
                  ...market.servedName.toJson(),
                })
            .toList(growable: false),
      );

  /// What [stored] kept, or an empty list for anything that is not a list of markets -- a cleared key, a half-written string, a value
  /// from an older build.
  static List<OfferedMarket> listFromStored(Object? value) {
    if (value is! String || value.isEmpty) {
      return const <OfferedMarket>[];
    }

    try {
      return listFromJson(jsonDecode(value));
    } on FormatException {
      return const <OfferedMarket>[];
    }
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  /// How many decimals a currency is written with, as an answer gives it.
  static int decimalsFrom(Object? value) {
    if (value is int) {
      return value < 0 ? 2 : value;
    }
    if (value is String) {
      final int? parsed = int.tryParse(value.trim());
      if (parsed != null && parsed >= 0) {
        return parsed;
      }
    }

    return 2;
  }

  @override
  bool operator ==(Object other) =>
      other is OfferedMarket &&
      other.country == country &&
      other.currency == currency &&
      other.decimals == decimals &&
      other.active == active &&
      other.isDefault == isDefault;

  @override
  int get hashCode =>
      Object.hash(country, currency, decimals, active, isDefault);

  @override
  String toString() => 'OfferedMarket($country, $currency, $decimals)';
}
