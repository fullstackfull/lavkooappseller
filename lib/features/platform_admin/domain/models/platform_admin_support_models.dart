import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One support issue of one market, as the platform admin API answers it (GCC-20
/// level 2, L2-1).
///
/// **There is nothing a customer wrote in it, and no customer either**: not their
/// name, not their telephone number, not the message they sent and not the reply.
/// An operator deciding who takes an issue reads its kind and how long it has
/// waited; what personal data a phone may show is the owner's decision and has not
/// been taken, so the server does not send it and this model has nowhere to put it.
class PlatformSupportIssueModel {
  final int id;

  /// The market the issue was raised in. An issue that recorded none is the
  /// default market's, and the server has already answered which that is.
  final String market;

  final String? subject;
  final String? type;
  final String? priority;
  final String? status;

  /// The employee the issue is assigned to, or null while nobody has taken it.
  final int? assignedTo;

  /// The operator who assigned it, and when. Both null while nobody has.
  final int? assignedBy;
  final DateTime? assignedAt;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PlatformSupportIssueModel({
    required this.id,
    required this.market,
    this.subject,
    this.type,
    this.priority,
    this.status,
    this.assignedTo,
    this.assignedBy,
    this.assignedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory PlatformSupportIssueModel.fromJson(Map<String, dynamic> json) =>
      PlatformSupportIssueModel(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        subject: PlatformJson.string(json['subject']),
        type: PlatformJson.string(json['type']),
        priority: PlatformJson.string(json['priority']),
        status: PlatformJson.string(json['status']),
        assignedTo: PlatformJson.integer(json['assigned_to']),
        assignedBy: PlatformJson.integer(json['assigned_by']),
        assignedAt: PlatformJson.moment(json['assigned_at']),
        createdAt: PlatformJson.moment(json['created_at']),
        updatedAt: PlatformJson.moment(json['updated_at']),
      );

  /// Whether somebody has taken this issue. The screen says who rather than
  /// deciding anything from it.
  bool get isAssigned => assignedTo != null;
}

/// A page of one market's support issues, newest first, and how it was asked for.
///
/// This one DOES carry a total, unlike the pages of orders and returns: the server
/// counts the issues of a market because the count is small and an operator
/// choosing what to pick up is entitled to know how many are waiting.
class PlatformSupportIssuePage {
  final List<PlatformSupportIssueModel> issues;

  /// The ONE market this page is of. `all` is refused by the server with a 422,
  /// so the app asks for a market by name.
  final String market;

  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PlatformSupportIssuePage({
    required this.issues,
    required this.market,
    this.generatedAt,
    this.page = 1,
    this.perPage = 0,
    this.total = 0,
    this.hasMore = false,
  });

  factory PlatformSupportIssuePage.fromJson(
          List<Map<String, dynamic>> data, Map<String, dynamic> meta) =>
      PlatformSupportIssuePage(
        issues: data.map(PlatformSupportIssueModel.fromJson).toList(),
        market: PlatformJson.string(meta['market']) ?? '',
        generatedAt: PlatformJson.moment(meta['generated_at']),
        page: PlatformJson.count(meta['page']),
        perPage: PlatformJson.count(meta['per_page']),
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );

  /// The page with another one's rows after its own, for a screen that asks for more.
  PlatformSupportIssuePage followedBy(PlatformSupportIssuePage next) =>
      PlatformSupportIssuePage(
        issues: <PlatformSupportIssueModel>[...issues, ...next.issues],
        market: next.market,
        generatedAt: next.generatedAt,
        page: next.page,
        perPage: next.perPage,
        total: next.total,
        hasMore: next.hasMore,
      );
}

/// What an assignment moved: the issue, its market, and who it went from and to.
class PlatformSupportAssignment {
  final int id;
  final String market;
  final int? from;
  final int to;

  const PlatformSupportAssignment(
      {required this.id, required this.market, required this.to, this.from});

  factory PlatformSupportAssignment.fromJson(Map<String, dynamic> json) =>
      PlatformSupportAssignment(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        from: PlatformJson.integer(json['from']),
        to: PlatformJson.count(json['to']),
      );
}
