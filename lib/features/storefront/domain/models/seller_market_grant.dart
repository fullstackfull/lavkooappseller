import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';

/// The markets the signed-in token carries, exactly as the server answers them (K-09).
///
/// The grant belongs to the seller or staff record on the server and is read from `allowed_markets` of
/// `GET api/v3/seller/seller-center/security/me`. The app does not decide it and cannot widen it: narrowing the picker to these
/// markets is a courtesy to the person using it, never the security boundary. The boundary is the server, which checks every
/// request against the same rows and answers 403 with no data for a market it does not hold — so an app build that offered a
/// market it was not granted would be refused rather than served.
///
/// `markets` is null when no grant exists, which is every seller while market scopes are off. Null is "no limit", and is never the
/// same thing as an empty list: a grant that names nothing reaches nothing.
class SellerMarketGrant {
  const SellerMarketGrant(this.markets,
      {this.beyondThisBuild = const <String>[]});

  /// No grant: the seller works in every market the app offers, which is what the app has always done.
  const SellerMarketGrant.unrestricted()
      : markets = null,
        beyondThisBuild = const <String>[];

  /// Reads the grant out of the `me` answer. Anything that is not a list of market codes is read as no grant, because a malformed
  /// answer must not quietly narrow a seller to nothing; a code the app does not know is dropped.
  factory SellerMarketGrant.fromPrincipal(Map<String, dynamic>? principal) {
    final Object? allowed = principal?['allowed_markets'];
    if (allowed is! List) {
      return const SellerMarketGrant.unrestricted();
    }

    final List<MarketScope> granted = <MarketScope>[];
    final List<String> beyondThisBuild = <String>[];
    for (final Object? code in allowed) {
      final String text = (code is String ? code : '').trim().toUpperCase();
      if (text.isEmpty) {
        continue;
      }

      final MarketScope? scope = MarketScope.fromCountryCode(text);
      if (scope != null) {
        if (!granted.contains(scope)) {
          granted.add(scope);
        }
        continue;
      }

      // A1-20: a code this BUILD does not carry is kept rather than dropped. The app cannot switch into a market it has no constant for
      // -- that needs `MarketScope` to become a value object, which is an app release -- but dropping the code made the grant LIE about
      // what the server granted, and a seller whose account holds a market their app never mentions has no way to know why their orders
      // are missing. Kept, reported, and never treated as a market this build can show.
      if (!beyondThisBuild.contains(text)) {
        beyondThisBuild.add(text);
      }
    }

    return SellerMarketGrant(granted, beyondThisBuild: beyondThisBuild);
  }

  final List<MarketScope>? markets;

  /// Market codes the server granted that this build has no constant for, in the order the server gave them. Empty for every grant of the
  /// six markets the app knows, which is every grant today.
  final List<String> beyondThisBuild;

  /// Whether the server granted a market under a code this BUILD has no constant for, so a screen can say so instead of leaving the
  /// seller to wonder why a market of theirs is missing.
  ///
  /// Since A1-429 such a market can still be offered -- the app makes it out of the markets answer, which carries its currency and the
  /// decimals that currency is written with -- so this is no longer "cannot show" in every case: it is true whenever the grant names a
  /// code this build has no constant for, and what decides whether the picker offers it is whether the server LISTS it.
  bool get holdsAMarketThisBuildCannotShow => beyondThisBuild.isNotEmpty;

  bool get restricts => markets != null;

  bool allows(MarketScope scope) =>
      markets == null ||
      markets!.contains(scope) ||
      _grantedBeyondThisBuild(scope);

  /// Whether this scope is a market the server GRANTED under a code this build has no constant for.
  ///
  /// Those codes were kept rather than dropped by A1-20 so that a screen could say a market was missing; since A1-429 the app can make
  /// a market out of the server's own answer, so a granted code that the server also LISTS is a market the picker may offer. The grant
  /// is not widened by this: a code is still only allowed because the server granted it.
  bool _grantedBeyondThisBuild(MarketScope scope) {
    final String? code = scope.countryCode;

    return code != null && beyondThisBuild.contains(code);
  }

  /// The markets of [offered] this grant holds, in the order they were offered. Everything while no grant exists.
  List<MarketScope> narrow(List<MarketScope> offered) =>
      markets == null ? offered : offered.where(allows).toList();
}
