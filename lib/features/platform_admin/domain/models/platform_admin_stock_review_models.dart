import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One ask the platform has made of a seller: review the stock of this product
/// (GCC-20 level 2, L2-2).
///
/// **It says nothing about the stock itself.** What the shelf holds is the
/// seller's answer and is read through `inventory` and `products`, each behind
/// its own capability, so there is no quantity here for a screen to show and
/// none for a reader to mistake for a correction the platform made.
class PlatformStockReviewModel {
  final int id;
  final int productId;
  final int sellerId;

  /// The market the product was in WHEN THE ASK WAS MADE. The server copies it
  /// onto the row rather than joining it at read time, because a product may be
  /// moved to another market afterwards.
  final String market;

  /// The company selling it, where this installation records one.
  final int? legalEntityId;

  final int requestedBy;
  final DateTime? requestedAt;

  /// What the operator wrote, if anything. Nothing acts on it.
  final String? note;

  /// Whether the ask still stands. One OPEN ask per product is as many as the
  /// server allows, whoever asks, so this is also what says whether asking again
  /// would be refused.
  final bool open;

  final DateTime? closedAt;

  const PlatformStockReviewModel({
    required this.id,
    required this.productId,
    required this.sellerId,
    required this.market,
    required this.requestedBy,
    required this.open,
    this.legalEntityId,
    this.requestedAt,
    this.note,
    this.closedAt,
  });

  factory PlatformStockReviewModel.fromJson(Map<String, dynamic> json) =>
      PlatformStockReviewModel(
        id: PlatformJson.count(json['id']),
        productId: PlatformJson.count(json['product_id']),
        sellerId: PlatformJson.count(json['seller_id']),
        market: PlatformJson.string(json['market']) ?? '',
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
        requestedBy: PlatformJson.count(json['requested_by']),
        requestedAt: PlatformJson.moment(json['requested_at']),
        note: PlatformJson.string(json['note']),
        open: PlatformJson.flag(json['open']),
        closedAt: PlatformJson.moment(json['closed_at']),
      );
}

/// A page of one market's stock reviews, open asks first.
class PlatformStockReviewPage {
  final List<PlatformStockReviewModel> reviews;

  /// The ONE market this page is of; the server refuses `all` with a 422.
  final String market;

  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PlatformStockReviewPage({
    required this.reviews,
    required this.market,
    this.generatedAt,
    this.page = 1,
    this.perPage = 0,
    this.total = 0,
    this.hasMore = false,
  });

  factory PlatformStockReviewPage.fromJson(
          List<Map<String, dynamic>> data, Map<String, dynamic> meta) =>
      PlatformStockReviewPage(
        reviews: data.map(PlatformStockReviewModel.fromJson).toList(),
        market: PlatformJson.string(meta['market']) ?? '',
        generatedAt: PlatformJson.moment(meta['generated_at']),
        page: PlatformJson.count(meta['page']),
        perPage: PlatformJson.count(meta['per_page']),
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}

/// What an ask opened: the row, the product, the seller it was asked of, and the
/// market and company it was asked in.
class PlatformStockReviewAsked {
  final int id;
  final int productId;
  final int sellerId;
  final String market;
  final int? legalEntityId;

  const PlatformStockReviewAsked({
    required this.id,
    required this.productId,
    required this.sellerId,
    required this.market,
    this.legalEntityId,
  });

  factory PlatformStockReviewAsked.fromJson(Map<String, dynamic> json) =>
      PlatformStockReviewAsked(
        id: PlatformJson.count(json['id']),
        productId: PlatformJson.count(json['product_id']),
        sellerId: PlatformJson.count(json['seller_id']),
        market: PlatformJson.string(json['market']) ?? '',
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
      );
}
