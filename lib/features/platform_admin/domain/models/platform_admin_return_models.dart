import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';

/// One refund request of one market, NAMED rather than counted.
///
/// There is no customer in it and nothing the customer wrote: not their name,
/// not the reason they gave, not the images they attached, not the payment
/// details and not either side's notes. There is no amount either -- what a
/// return is worth is in the report and in the export, each behind a capability
/// of its own -- so this row answers "which returns are waiting" and nothing
/// about money or about a person.
///
/// [orderId] and [productId] are what an operator follows a return back through,
/// and each is absent when the row it pointed at is gone.
class PlatformReturnModel {
  final int id;
  final String status;
  final DateTime? requestedAt;

  /// The order the return is against, absent when that order is no longer there.
  final int? orderId;

  /// The product the return is for, absent when that product is no longer there.
  final int? productId;

  const PlatformReturnModel({
    required this.id,
    required this.status,
    this.requestedAt,
    this.orderId,
    this.productId,
  });

  factory PlatformReturnModel.fromJson(Map<String, dynamic> json) =>
      PlatformReturnModel(
        id: PlatformJson.count(json['id']),
        status: PlatformJson.string(json['status']) ?? '',
        requestedAt: PlatformJson.moment(json['requested_at']),
        orderId: PlatformJson.integer(json['order_id']),
        productId: PlatformJson.integer(json['product_id']),
      );
}

/// A page of one market's returns, newest first, and how it was asked for.
///
/// It carries no total, for the reason a page of orders carries none: the server
/// answers whether there is more and never counts the rows behind it, so a screen
/// may offer another page and must not claim to know how many there are.
class PlatformReturnPage {
  final List<PlatformReturnModel> returns;

  /// The ONE market this page is of. The server refuses `all` with a 422, so the
  /// app asks for a market by name.
  final String market;
  final DateTime? generatedAt;
  final PlatformWindowModel? window;
  final int page;
  final int perPage;
  final bool hasMore;

  const PlatformReturnPage({
    required this.returns,
    required this.market,
    required this.page,
    required this.perPage,
    required this.hasMore,
    this.generatedAt,
    this.window,
  });

  factory PlatformReturnPage.fromJson(
          Map<String, dynamic> data, Map<String, dynamic> meta) =>
      PlatformReturnPage(
        returns: PlatformJson.maps(data['returns'])
            .map(PlatformReturnModel.fromJson)
            .toList(),
        market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
        generatedAt: PlatformJson.moment(data['generated_at']),
        window: data['window'] is Map
            ? PlatformWindowModel.fromJson(PlatformJson.map(data['window']))
            : null,
        page: PlatformJson.integer(meta['page']) ?? 1,
        perPage: PlatformJson.count(meta['per_page']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
