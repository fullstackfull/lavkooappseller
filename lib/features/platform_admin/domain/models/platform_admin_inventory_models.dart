import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// One product of one market whose stock is promised to an order or divided
/// between channels.
///
/// The row is here only because it holds or divides something: a product with
/// nothing reserved against it and no share to work out is not in this list at
/// all, which is why there is no "nothing held" row and no zero to read as one.
///
/// Both halves are the counts' own, and either may be absent. An installation
/// that does not keep stock holds answers [holds] and [reservedUnits] as null,
/// and one that does not keep shared pools answers [pools] and [shortUnits] as
/// null. Null is NOT zero here, and must never be shown as one: "no pool is
/// short" and "this installation divides no stock" are different facts about a
/// market, and a zero would read as the first while meaning the second.
class PlatformInventoryRow {
  /// The product the stock belongs to. The server names no product here, only
  /// its id: this answer is about the counts and not about the catalogue, so a
  /// reader who wants the name goes to the stock list, which carries it.
  final int productId;

  /// How many are on the shelf, before anything is promised out of it.
  final int stock;

  /// Where the promised stock would ship from, read the way the stock list reads
  /// it: `in_house`, a carrier's own code, or `unknown`. Null where the
  /// installation records no source at all, which is not the same as in-house.
  final String? fulfillmentSource;

  /// How many holds are against this product, and how many units they promise.
  /// Null where this installation keeps no holds.
  final int? holds;
  final int? reservedUnits;

  /// How many pools divide this product's stock between channels, and how many
  /// units those pools could not give. Null where this installation keeps no
  /// pools.
  final int? pools;
  final int? shortUnits;

  const PlatformInventoryRow({
    required this.productId,
    required this.stock,
    this.fulfillmentSource,
    this.holds,
    this.reservedUnits,
    this.pools,
    this.shortUnits,
  });

  /// A pool here could not give every channel its share. False where pools are
  /// not kept at all, because an unkept half is not a shortfall.
  bool get isShort => (shortUnits ?? 0) > 0;

  factory PlatformInventoryRow.fromJson(Map<String, dynamic> json) =>
      PlatformInventoryRow(
        productId: PlatformJson.count(json['product_id']),
        stock: PlatformJson.integer(json['stock']) ?? 0,
        fulfillmentSource: PlatformJson.string(json['fulfillment_source']),
        // `integer` and not `count`: an absent half must stay null, and a zero
        // put here in its place would be a claim this answer does not make.
        holds: PlatformJson.integer(json['holds']),
        reservedUnits: PlatformJson.integer(json['reserved_units']),
        pools: PlatformJson.integer(json['pools']),
        shortUnits: PlatformJson.integer(json['short_units']),
      );
}

/// A page of what one market's stock is promised to, and which halves of that
/// question the installation answers at all.
///
/// It carries no window, for the reason the stock list carries none: what is
/// held now is the state of the shelf now and not something that happened
/// between two dates.
///
/// [holdsRecorded] and [poolsRecorded] are the server's `recorded` member, and
/// they are what a screen says a missing figure by. With neither kept the list
/// is empty and [reason] is the server's word for why, so that an installation
/// which records nothing is told apart from a market that holds nothing.
class PlatformInventoryPage {
  final List<PlatformInventoryRow> rows;

  /// The ONE market this page is of. The server refuses `all` with a 422, as it
  /// does for the orders, the returns and the stock.
  final String market;
  final DateTime? generatedAt;

  /// Whether this installation keeps stock holds at all.
  final bool holdsRecorded;

  /// Whether this installation keeps shared stock pools at all.
  final bool poolsRecorded;

  /// Why the list is empty, in the server's own word for it, or null where it is
  /// empty for an ordinary reason -- nothing in this market is promised out.
  final String? reason;

  final int page;
  final int perPage;
  final bool hasMore;

  const PlatformInventoryPage({
    required this.rows,
    required this.market,
    required this.holdsRecorded,
    required this.poolsRecorded,
    required this.page,
    required this.perPage,
    required this.hasMore,
    this.reason,
    this.generatedAt,
  });

  factory PlatformInventoryPage.fromJson(
      Map<String, dynamic> data, Map<String, dynamic> meta) {
    final Map<String, dynamic> recorded = PlatformJson.map(data['recorded']);

    return PlatformInventoryPage(
      rows: PlatformJson.maps(data['products'])
          .map(PlatformInventoryRow.fromJson)
          .toList(),
      market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
      generatedAt: PlatformJson.moment(data['generated_at']),
      // An answer with no `recorded` member comes from a server that does not
      // say, and nothing is claimed kept on its behalf: the screen then names
      // both halves as unrecorded rather than drawing figures it has not got.
      holdsRecorded: PlatformJson.flag(recorded['holds']),
      poolsRecorded: PlatformJson.flag(recorded['pools']),
      reason: PlatformJson.string(data['reason']),
      page: PlatformJson.integer(meta['page']) ?? 1,
      perPage: PlatformJson.count(meta['per_page']),
      hasMore: PlatformJson.flag(meta['has_more']),
    );
  }
}
