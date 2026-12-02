import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The names of the markets in the language the seller reads.
abstract final class MarketNames {
  /// The name of each market this app has a string for, by country code. A code that is not here has no translated name in this build,
  /// which is the state every market the shop opens after this release is in.
  static const Map<String, String> _keys = <String, String>{
    'SA': 'market_saudi_arabia',
    'AE': 'market_united_arab_emirates',
    'KW': 'market_kuwait',
    'QA': 'market_qatar',
    'BH': 'market_bahrain',
    'OM': 'market_oman',
  };

  /// All Markets has no name to show: it is a way of looking, not a market to work in.
  static String? of(MarketScope scope, BuildContext context) =>
      scope.countryCode == null ? null : ofCode(scope.countryCode, context);

  /// The name of the market [country] names, and the CODE ITSELF when this build has no string for it.
  ///
  /// A market the shop opens after this release is listed by the server and has no translated name here, and the two honest answers are
  /// the code or nothing. The code is chosen: a seller who sees `EG` can tell their markets apart and ask what it is, and a seller shown
  /// a blank row cannot. The same choice the customer app made in `OrderCountryName.ofCode`.
  static String? ofCode(String? country, BuildContext context) {
    final String code = (country ?? '').trim().toUpperCase();
    if (code.isEmpty) {
      return null;
    }

    final String? key = _keys[code];

    return key == null ? code : getTranslated(key, context);
  }
}
