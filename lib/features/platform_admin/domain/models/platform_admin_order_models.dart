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

  /// The company that SOLD this order, by the id the registry gives it, or null
  /// where this installation's orders record none.
  ///
  /// It is the order's own company and not the market's: the registry holds one
  /// company for each country, so a market shows a second one only through an
  /// order sold by another country's company, which is what a cross-border sale
  /// is. Null is not "the platform": it is "this server does not say", and a
  /// screen has to read it as the absence of the fact.
  final int? legalEntityId;

  const PlatformOrderModel({
    required this.id,
    required this.status,
    required this.lines,
    this.placedAt,
    this.legalEntityId,
  });

  factory PlatformOrderModel.fromJson(Map<String, dynamic> json) =>
      PlatformOrderModel(
        id: PlatformJson.count(json['id']),
        status: PlatformJson.string(json['status']) ?? '',
        lines: PlatformJson.count(json['lines']),
        placedAt: PlatformJson.moment(json['placed_at']),
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
      );
}

/// Which company a page of orders was divided by, and whether it could be.
///
/// `recorded` is the installation and not the page: false means the orders of
/// this server carry no company at all, so [id] is null on every row and asking
/// for one is refused (`order_legal_entity_not_recorded`). A screen reads it to
/// decide whether to OFFER the division, rather than offering it and being
/// refused.
class PlatformOrderCompany {
  /// The company the page was narrowed to, or null for a page of every
  /// company's orders.
  final int? id;

  /// The company's name, as the registry records it. Null when no company was
  /// asked for, and when the server knows no name for the one that was.
  final String? name;

  /// Whether the orders of this installation record a selling company at all.
  final bool recorded;

  const PlatformOrderCompany({required this.recorded, this.id, this.name});

  factory PlatformOrderCompany.fromJson(Map<String, dynamic> json) =>
      PlatformOrderCompany(
        id: PlatformJson.integer(json['id']),
        name: PlatformJson.string(json['name']),
        recorded: PlatformJson.flag(json['recorded']),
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

  /// The company this page was divided by, when the server says anything about
  /// one. An older server sends no such block, and the member is then null --
  /// which reads as "this server does not divide orders by company", the same
  /// thing a `recorded: false` block says and the shape the app had before.
  final PlatformOrderCompany? legalEntity;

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
    this.legalEntity,
  });

  factory PlatformOrderPage.fromJson(
          Map<String, dynamic> data, Map<String, dynamic> meta) =>
      PlatformOrderPage(
        orders: PlatformJson.maps(data['orders'])
            .map(PlatformOrderModel.fromJson)
            .toList(),
        market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
        generatedAt: PlatformJson.moment(data['generated_at']),
        window: data['window'] is Map
            ? PlatformWindowModel.fromJson(PlatformJson.map(data['window']))
            : null,
        legalEntity: data['legal_entity'] is Map
            ? PlatformOrderCompany.fromJson(
                PlatformJson.map(data['legal_entity']))
            : null,
        page: PlatformJson.integer(meta['page']) ?? 1,
        perPage: PlatformJson.count(meta['per_page']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
