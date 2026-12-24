import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One line of a market's operational log: what an operator wrote down for the
/// next operator (GCC-20 level 2, L2-4).
///
/// **Nothing is derived from it.** No figure, no gate, no notification, and the
/// storefront of the market it names cannot see it. It is a handover note, and
/// the app shows it as one.
class PlatformMarketNoteModel {
  final int id;
  final String market;
  final int writtenBy;
  final DateTime? writtenAt;
  final String note;

  const PlatformMarketNoteModel({
    required this.id,
    required this.market,
    required this.writtenBy,
    required this.note,
    this.writtenAt,
  });

  factory PlatformMarketNoteModel.fromJson(Map<String, dynamic> json) =>
      PlatformMarketNoteModel(
        id: PlatformJson.integer(json['id']) ?? 0,
        market: PlatformJson.string(json['market']) ?? '',
        writtenBy: PlatformJson.integer(json['written_by']) ?? 0,
        writtenAt: PlatformJson.moment(json['written_at']),
        note: PlatformJson.string(json['note']) ?? '',
      );
}

/// A page of one market's notes, newest first.
class PlatformMarketNotePage {
  final List<PlatformMarketNoteModel> notes;

  /// The ONE market this page is of; the server refuses `all` with a 422.
  final String market;

  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PlatformMarketNotePage({
    required this.notes,
    required this.market,
    this.generatedAt,
    this.page = 1,
    this.perPage = 0,
    this.total = 0,
    this.hasMore = false,
  });

  factory PlatformMarketNotePage.fromJson(
          List<Map<String, dynamic>> data, Map<String, dynamic> meta) =>
      PlatformMarketNotePage(
        notes: data.map(PlatformMarketNoteModel.fromJson).toList(),
        market: PlatformJson.string(meta['market']) ?? '',
        generatedAt: PlatformJson.moment(meta['generated_at']),
        page: PlatformJson.count(meta['page']),
        perPage: PlatformJson.count(meta['per_page']),
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
