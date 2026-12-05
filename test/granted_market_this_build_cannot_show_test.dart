import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/seller_market_grant.dart';

/// A1-20: a granted market code this build has no constant for is KEPT and reported, not dropped.
///
/// Dropping it made the grant lie about what the server granted: a seller whose account holds a market their app never mentions had no way
/// to know why its orders were missing. The app still cannot switch into such a market -- that needs MarketScope to become a value object,
/// which is an app release -- and this is what lets a screen say so.
void main() {
  test('a code the build knows is a market, and the grant narrows to it', () {
    final SellerMarketGrant grant =
        SellerMarketGrant.fromPrincipal(<String, dynamic>{
      'allowed_markets': <String>['KW', 'SA']
    });

    expect(grant.restricts, isTrue);
    expect(grant.markets,
        <MarketScope>[MarketScope.kuwait, MarketScope.saudiArabia]);
    expect(grant.holdsAMarketThisBuildCannotShow, isFalse,
        reason:
            'every grant of the six markets the app knows must look exactly as it did');
    expect(grant.beyondThisBuild, isEmpty);
  });

  test('a code the build does not carry is kept and reported, not dropped', () {
    final SellerMarketGrant grant =
        SellerMarketGrant.fromPrincipal(<String, dynamic>{
      'allowed_markets': <String>['KW', 'jo', 'JO', '']
    });

    expect(grant.markets, <MarketScope>[MarketScope.kuwait],
        reason:
            'it is still not a market this build can show, so the picker is unchanged');
    expect(grant.beyondThisBuild, <String>['JO'],
        reason:
            'kept once, upper-cased, so a screen can name it; an empty entry is not a market');
    expect(grant.holdsAMarketThisBuildCannotShow, isTrue);
    expect(grant.allows(MarketScope.kuwait), isTrue);
    expect(grant.allows(MarketScope.qatar), isFalse,
        reason:
            'the grant may not widen because of a code the app cannot read');
  });

  test('no grant at all is still no limit', () {
    final SellerMarketGrant grant =
        SellerMarketGrant.fromPrincipal(<String, dynamic>{});

    expect(grant.restricts, isFalse);
    expect(grant.beyondThisBuild, isEmpty);
    expect(grant.narrow(MarketScope.gccMarkets), MarketScope.gccMarkets);
  });
}
