import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';

/// One order of one market, NAMED rather than counted.
///
/// The overview says how many orders a market has in each status, which is a
/// shape; this is the row an operator then goes looking for. There is no
/// customer in it -- no name, no address, no telephone number, no e-mail -- and
/// no money either: the server sends an id, a status, when it was placed and how
/// many lines it has, and nothing more. A screen made from it can therefore be
/// read by an operator the platform has not trusted with a customer's details.
///
/// `status` is the platform's own word for it, which
/// `PlatformAdminTexts.orderStatus` already says in the reader's language, and a
/// status this version of the app has never heard of is shown as the word the
/// server sent.
class PlatformOrderModel {
  final int id;
  final String status;
  final DateTime? placedAt;

  /// How many lines the order has. Never a money figure: the list says how big an order is, not what it was worth.
  final int lines;

  const PlatformOrderModel({
    required this.id,
    required this.status,
    required this.lines,
    this.placedAt,
  });

  factory PlatformOrderModel.fromJson(Map<String, dynamic> json) => PlatformOrderModel(
        id: PlatformJson.count(json['id']),
        status: PlatformJson.string(json['status']) ?? '',
        lines: PlatformJson.count(json['lines']),
        placedAt: PlatformJson.moment(json['placed_at']),
      );
}

/// A page of one market's orders, newest first, and how it was asked for.
///
/// Unlike a page of alerts this carries no total: the server answers `has_more`
/// and never counts the rows behind it, so a screen can offer another page and
/// must not claim to know how many there are. The market, the moment the answer
/// was worked out and the window it covers come from `data` and not from `meta`,
/// which for this answer holds only the paging.
class PlatformOrderPage {
  final List<PlatformOrderModel> orders;

  /// The ONE market this page is of. This answer is never of every market: the
  /// server refuses `all` with a 422, so the app asks for a market by name.
  final String market;
  final DateTime? generatedAt;
  final PlatformWindowModel? window;
  final int page;
  final int perPage;
  final bool hasMore;

  const PlatformOrderPage({
    required this.orders,
    required this.market,
    required this.page,
    required this.perPage,
    required this.hasMore,
    this.generatedAt,
    this.window,
  });

  factory PlatformOrderPage.fromJson(Map<String, dynamic> data, Map<String, dynamic> meta) => PlatformOrderPage(
        orders: PlatformJson.maps(data['orders']).map(PlatformOrderModel.fromJson).toList(),
        market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
        generatedAt: PlatformJson.moment(data['generated_at']),
        window: data['window'] is Map ? PlatformWindowModel.fromJson(PlatformJson.map(data['window'])) : null,
        page: PlatformJson.integer(meta['page']) ?? 1,
        perPage: PlatformJson.count(meta['per_page']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
