import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// One live product of one market and the state of its shelf, NAMED rather than
/// counted.
///
/// The product is named and nothing else about it is: there is no shop here, so
/// who sells it is not said, and there is no price, because what a thing costs is
/// a different question from whether the market has run out of it. What the row
/// carries is the shelf: how many there are, the limit that applies to THIS
/// product, and the two readings of those two figures the server has already
/// made.
///
/// [low] and [oversold] are the server's own answers and are not worked out
/// again here. The server counts a market's "low stock" and "oversold" figures
/// by these same two readings, so a list that recomputed them could disagree
/// with the counts it drills into.
class PlatformProductModel {
  final int id;
  final String name;

  /// How many are on the shelf. Negative where more have been sold than were
  /// there, which is what [oversold] says.
  final int stock;

  /// The limit that applies to this product: its own, where it has one, and the
  /// platform's otherwise. It is here so that [low] can be read beside the
  /// figure it was read from.
  final int stockLimit;

  /// At or under the limit, with some left. The server's reading.
  final bool low;

  /// Below zero: more sold than were there. The server's reading.
  final bool oversold;

  /// Where the product would ship from: `in_house`, a carrier's own code, or
  /// `unknown` for a carrier this installation has forgotten while products
  /// still name it.
  ///
  /// `null` where the installation records no source at all, which is not the
  /// same as in-house: an installation that has never tracked the source says
  /// nothing rather than claiming the whole market ships itself.
  final String? fulfillmentSource;

  const PlatformProductModel({
    required this.id,
    required this.name,
    required this.stock,
    required this.stockLimit,
    required this.low,
    required this.oversold,
    this.fulfillmentSource,
  });

  factory PlatformProductModel.fromJson(Map<String, dynamic> json) =>
      PlatformProductModel(
        id: PlatformJson.count(json['id']),
        name: PlatformJson.string(json['name']) ?? '',
        stock: PlatformJson.integer(json['stock']) ?? 0,
        stockLimit: PlatformJson.count(json['stock_limit']),
        low: PlatformJson.flag(json['low']),
        oversold: PlatformJson.flag(json['oversold']),
        fulfillmentSource: PlatformJson.string(json['fulfillment_source']),
      );
}

/// A page of one market's live products, shortest stock first, and how it was
/// asked for.
///
/// It carries NO window, and that is the one way it differs from the orders and
/// the returns: stock is the state of the shelf now and not something that
/// happened between two dates, so there are no days to name and nothing for the
/// drill-down to say about them.
///
/// No total either, for the reason the other two lists have none: the server says
/// whether there is more and never counts the rows behind it.
class PlatformProductPage {
  final List<PlatformProductModel> products;

  /// The ONE market this page is of. The server refuses `all` with a 422, as it
  /// does for the orders and the returns.
  final String market;
  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final bool hasMore;

  const PlatformProductPage({
    required this.products,
    required this.market,
    required this.page,
    required this.perPage,
    required this.hasMore,
    this.generatedAt,
  });

  factory PlatformProductPage.fromJson(
          Map<String, dynamic> data, Map<String, dynamic> meta) =>
      PlatformProductPage(
        products: PlatformJson.maps(data['products'])
            .map(PlatformProductModel.fromJson)
            .toList(),
        market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
        generatedAt: PlatformJson.moment(data['generated_at']),
        page: PlatformJson.integer(meta['page']) ?? 1,
        perPage: PlatformJson.count(meta['per_page']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
