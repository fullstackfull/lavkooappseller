import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_market_name.dart';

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
    'IQ': 'market_iraq',
    'SY': 'market_syria',
    'IT': 'market_italy',
    'FR': 'market_france',
  };

  /// What people call the two markets whose full names are long; the others have no shorter one.
  static const Map<String, String> _short = <String, String>{
    'SA': 'market_saudi_arabia_short',
    'AE': 'market_united_arab_emirates_short',
  };

  /// The everyday name of a market, where there is little room for the full one.
  static String? shortOf(MarketScope scope, BuildContext context) {
    final String? key = _short[scope.countryCode];

    return key == null ? of(scope, context) : getTranslated(key, context);
  }

  /// All Markets has no name to show: it is a way of looking, not a market to work in.
  static String? of(MarketScope scope, BuildContext context) =>
      scope.countryCode == null ? null : ofCode(scope.countryCode, context);

  /// The name of the market [country] names: as the server calls it, then as this build does, and the CODE ITSELF when neither names it.
  ///
  /// A market the shop opens after this release has no translated name here, and an older server lists it without one. The two honest
  /// answers are then the code or nothing. The code is chosen: a seller who sees `EG` can tell their markets apart and ask what it is, and a seller shown
  /// a blank row cannot. The same choice the customer app made in `OrderCountryName.ofCode`.
  static String? ofCode(String? country, BuildContext context) {
    final String code = (country ?? '').trim().toUpperCase();
    if (code.isEmpty) {
      return null;
    }

    final String? key = _keys[code];

    final String? own = key == null ? null : getTranslated(key, context);
    final ServedMarketName? served =
        Provider.of<SellerMarketController?>(context, listen: false)
            ?.servedNameOf(code);

    return (served == null
            ? own
            : served.inLanguage(
                Localizations.maybeLocaleOf(context)?.languageCode,
                orOwn: own)) ??
        code;
  }
}
