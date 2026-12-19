import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// Whether a customer of ONE market could be quoted a delivery charge at all,
/// and why.
///
/// [canQuoteADeliveryCharge] is the selling gate's own verdict and NOT a count of
/// rows, which is why [reason] is beside it rather than worked out here. Two
/// markets that deliver perfectly well would be read as broken by a count: a
/// platform that charges delivery per product quotes nothing out of the method
/// table, and a platform before the shipping migration reads the one set of
/// methods it has always had. The gate says which case a market is in, in a word
/// of its own, and the app shows that word's sentence rather than inventing one.
class PlatformDeliveryState {
  /// Whether this installation keeps shipping methods per market at all.
  final bool methodsKeptPerMarket;

  /// Whether rows NAMING this market exist. Null while the table carries no
  /// market: local shipping rules belong to a storefront and are never
  /// inherited, so "no methods of its own" is a real answer only once the table
  /// can hold one.
  final bool? hasMethodsOfItsOwn;

  final bool canQuoteADeliveryCharge;

  /// The gate's own word for the state this market is in.
  final String? reason;

  /// Whether delivery is asked of a market before it may sell. It ships off, so
  /// a market that is ready here may be ready because nobody is asking.
  final bool askedBeforeAMarketMaySell;

  const PlatformDeliveryState({
    required this.methodsKeptPerMarket,
    required this.canQuoteADeliveryCharge,
    required this.askedBeforeAMarketMaySell,
    this.hasMethodsOfItsOwn,
    this.reason,
  });

  factory PlatformDeliveryState.fromJson(Map<String, dynamic> json) =>
      PlatformDeliveryState(
        methodsKeptPerMarket:
            PlatformJson.flag(json['methods_kept_per_market']),
        // `flag` would read a missing answer as false, which here would claim
        // this market has no methods of its own where the server said nothing.
        hasMethodsOfItsOwn: json['has_methods_of_its_own'] is bool
            ? json['has_methods_of_its_own'] as bool
            : null,
        canQuoteADeliveryCharge:
            PlatformJson.flag(json['can_quote_a_delivery_charge']),
        reason: PlatformJson.string(json['reason']),
        askedBeforeAMarketMaySell:
            PlatformJson.flag(json['asked_before_a_market_may_sell']),
      );
}

/// Whether ONE market can get a parcel to a customer, and what it would ship
/// with.
///
/// A STATE and not a list: it carries no page and no window, because whether a
/// market can deliver is not something that happened between two dates.
///
/// [fulfillmentSources] divides the market's live products between the sources
/// they would ship from, in the order the server gave them -- the platform's own
/// first, then the busiest carrier. `unknown` is a carrier this installation has
/// forgotten while products still name it, which is exactly the state an
/// operator should see; reading it as in-house would hide it. Null where no
/// source is recorded at all, which is not the same as every product shipping in
/// house.
class PlatformLogisticsState {
  final String market;
  final DateTime? generatedAt;
  final PlatformDeliveryState delivery;
  final Map<String, int>? fulfillmentSources;

  const PlatformLogisticsState({
    required this.market,
    required this.delivery,
    this.generatedAt,
    this.fulfillmentSources,
  });

  factory PlatformLogisticsState.fromJson(Map<String, dynamic> data) {
    final Object? sources = data['fulfillment_sources'];

    return PlatformLogisticsState(
      market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
      generatedAt: PlatformJson.moment(data['generated_at']),
      delivery:
          PlatformDeliveryState.fromJson(PlatformJson.map(data['delivery'])),
      fulfillmentSources: sources is Map<String, dynamic>
          ? <String, int>{
              for (final MapEntry<String, dynamic> entry in sources.entries)
                if (PlatformJson.integer(entry.value) != null)
                  entry.key: PlatformJson.integer(entry.value)!,
            }
          : null,
    );
  }
}
