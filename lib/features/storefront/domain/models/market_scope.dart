/// The market a seller is working in.
///
/// Each GCC market trades in its own currency, so amounts from different
/// markets are never added together. [allMarkets] is a viewing scope only: it
/// has no country code and no currency, and never selects a storefront.
///
/// **It was an `enum` of seven and is a value object of the same seven plus
/// whatever the server lists** (A1-429). The enum could not be extended, so a
/// seventh market the shop opens was listed by the server, offered, chosen,
/// stored -- and then not a screen could name it, price it or switch into it,
/// because every one of those reads went through a constant compiled months
/// earlier. The six constants are still here and still the floor for a device
/// that has never been online; [ofOfferedMarket] is the door for a market this
/// build was released without.
///
/// Equality is by COUNTRY CODE, so the market of the server's answer and the
/// market of a constant are the same market when they name the same country.
/// That is what lets `==`, `contains`, a `Set` and a `Map` key go on working
/// across the two sources, which is how the enum behaved and what every caller
/// was written against. All Markets equals only All Markets.
class MarketScope {
  const MarketScope({
    required this.countryCode,
    required this.currencyCode,
    required this.decimals,
  });

  /// A market the SERVER listed, which this build may have no constant for. The
  /// currency and its scale come from the answer, so the market can be named,
  /// priced and worked in without a release.
  ///
  /// A market the build DOES know answers its own constant, so a server that
  /// contradicts the build about one of the six changes nothing: the constants
  /// are what an offline device has.
  static MarketScope ofOfferedMarket({
    required String country,
    required String currency,
    required int decimals,
  }) {
    final String code = country.trim().toUpperCase();

    return fromCountryCode(code) ??
        MarketScope(
          countryCode: code,
          currencyCode: currency.trim().toUpperCase(),
          decimals: decimals,
        );
  }

  final String? countryCode;
  final String? currencyCode;

  /// The digits after the decimal point that [currencyCode] is written with:
  /// three for the dinars and the rial of Kuwait, Bahrain and Oman, two for the
  /// others. Like the currency, it is null for All Markets.
  final int? decimals;

  static const MarketScope allMarkets =
      MarketScope(countryCode: null, currencyCode: null, decimals: null);
  static const MarketScope saudiArabia =
      MarketScope(countryCode: 'SA', currencyCode: 'SAR', decimals: 2);
  static const MarketScope unitedArabEmirates =
      MarketScope(countryCode: 'AE', currencyCode: 'AED', decimals: 2);
  static const MarketScope kuwait =
      MarketScope(countryCode: 'KW', currencyCode: 'KWD', decimals: 3);
  static const MarketScope qatar =
      MarketScope(countryCode: 'QA', currencyCode: 'QAR', decimals: 2);
  static const MarketScope bahrain =
      MarketScope(countryCode: 'BH', currencyCode: 'BHD', decimals: 3);
  static const MarketScope oman =
      MarketScope(countryCode: 'OM', currencyCode: 'OMR', decimals: 3);

  static const MarketScope defaultScope = MarketScope.saudiArabia;

  /// The scopes compiled into this build, in the order they were released: All
  /// Markets and the six. A market the server opens later is not here, and
  /// [ofOfferedMarket] is how it is reached.
  static const List<MarketScope> values = <MarketScope>[
    allMarkets,
    saudiArabia,
    unitedArabEmirates,
    kuwait,
    qatar,
    bahrain,
    oman,
  ];

  static List<MarketScope> get gccMarkets =>
      values.where((MarketScope scope) => scope.countryCode != null).toList();

  /// The GCC market for [code] that this BUILD carries, or null when [code] is
  /// missing or names none of them. A market only the server knows answers
  /// null here on purpose: a caller that wants it has the server's answer and
  /// uses [ofOfferedMarket].
  static MarketScope? fromCountryCode(String? code) {
    final String normalized = (code ?? '').trim().toUpperCase();
    for (final MarketScope scope in gccMarkets) {
      if (scope.countryCode == normalized) {
        return scope;
      }
    }
    return null;
  }

  /// Whether this market is one of the six this build was released with, which
  /// is what a screen asks when it needs a compiled string or an asset.
  bool get isCompiledIntoThisBuild =>
      countryCode == null || fromCountryCode(countryCode) != null;

  @override
  bool operator ==(Object other) =>
      other is MarketScope && other.countryCode == countryCode;

  @override
  int get hashCode => countryCode.hashCode;

  @override
  String toString() => 'MarketScope(${countryCode ?? 'all markets'})';
}
