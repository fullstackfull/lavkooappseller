import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One decision the platform took about one DELEGATED task of one shop (GCC-20 level 2, L2-6).
///
/// **A decision grants nothing.** The task is already a key of the shop's own
/// permission catalogue; an approval only lets a permission the shop's OWNER
/// delegated go on applying, and withholding one only narrows. The app says so on
/// the screen, because "approve a task" could otherwise be read as handing one out.
///
/// [means] is the server's own sentence about what the task is, so a scope that
/// changes on the server changes on the screen with it.
class PlatformSellerTaskApprovalModel {
  final int id;
  final String market;
  final int sellerId;
  final String task;
  final String means;
  final String decision;
  final int decidedBy;
  final DateTime? decidedAt;
  final String? note;

  const PlatformSellerTaskApprovalModel({
    required this.id,
    required this.market,
    required this.sellerId,
    required this.task,
    required this.means,
    required this.decision,
    required this.decidedBy,
    this.decidedAt,
    this.note,
  });

  factory PlatformSellerTaskApprovalModel.fromJson(Map<String, dynamic> json) =>
      PlatformSellerTaskApprovalModel(
        id: PlatformJson.integer(json['id']) ?? 0,
        market: PlatformJson.string(json['market']) ?? '',
        sellerId: PlatformJson.integer(json['seller_id']) ?? 0,
        task: PlatformJson.string(json['task']) ?? '',
        means: PlatformJson.string(json['means']) ?? '',
        decision: PlatformJson.string(json['decision']) ?? '',
        decidedBy: PlatformJson.integer(json['decided_by']) ?? 0,
        decidedAt: PlatformJson.moment(json['decided_at']),
        note: PlatformJson.string(json['note']),
      );

  /// Whether this row approves the task, as against withholding it.
  bool get isApproved => decision == PlatformSellerTaskDecision.approved;
}

/// The two decisions a row may hold, and there is no third.
abstract final class PlatformSellerTaskDecision {
  static const String approved = 'approved';
  static const String withheld = 'withheld';
}

/// A page of one market's decisions, newest first, with the scope the server declares.
///
/// It is the WHOLE log and not only what is in force, because a decision that was
/// reversed is what a reader most wants to see.
///
/// [tasksInScope] is the server's own list of task to sentence, [notInScope] what
/// this action deliberately cannot decide about and why, and [enforced] whether a
/// decision bites today at all -- the platform ships with the enforcement OFF, and
/// a screen that did not say so would be promising something it does not do.
class PlatformSellerTaskApprovalPage {
  final List<PlatformSellerTaskApprovalModel> approvals;

  /// The ONE market this page is of; the server refuses `all` with a 422.
  final String market;

  final Map<String, String> tasksInScope;
  final List<String> decisions;
  final Map<String, String> notInScope;
  final bool enforced;
  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PlatformSellerTaskApprovalPage({
    required this.approvals,
    required this.market,
    required this.tasksInScope,
    required this.decisions,
    required this.notInScope,
    required this.enforced,
    this.generatedAt,
    this.page = 1,
    this.perPage = 0,
    this.total = 0,
    this.hasMore = false,
  });

  factory PlatformSellerTaskApprovalPage.fromJson(
          List<Map<String, dynamic>> data, Map<String, dynamic> meta) =>
      PlatformSellerTaskApprovalPage(
        approvals: data.map(PlatformSellerTaskApprovalModel.fromJson).toList(),
        market: PlatformJson.string(meta['market']) ?? '',
        tasksInScope: _sentences(meta['tasks_in_scope']),
        decisions: meta['decisions'] is List
            ? (meta['decisions'] as List<dynamic>)
                .map((dynamic one) => PlatformJson.string(one) ?? '')
                .where((String one) => one.isNotEmpty)
                .toList()
            : const <String>[],
        notInScope: _sentences(meta['not_in_scope']),
        enforced: PlatformJson.flag(meta['enforced']),
        generatedAt: PlatformJson.moment(meta['generated_at']),
        page: PlatformJson.count(meta['page']),
        perPage: PlatformJson.count(meta['per_page']),
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );

  static Map<String, String> _sentences(dynamic given) => given is Map
      ? PlatformJson.map(given).map<String, String>((String key,
              dynamic sentence) =>
          MapEntry<String, String>(key, PlatformJson.string(sentence) ?? ''))
      : const <String, String>{};
}

/// The answer to taking one: what the decision was and what it became.
class PlatformSellerTaskDecided {
  final int id;
  final String market;
  final int sellerId;
  final String task;
  final String? from;
  final String to;

  const PlatformSellerTaskDecided({
    required this.id,
    required this.market,
    required this.sellerId,
    required this.task,
    required this.to,
    this.from,
  });

  factory PlatformSellerTaskDecided.fromJson(Map<String, dynamic> json) =>
      PlatformSellerTaskDecided(
        id: PlatformJson.integer(json['id']) ?? 0,
        market: PlatformJson.string(json['market']) ?? '',
        sellerId: PlatformJson.integer(json['seller_id']) ?? 0,
        task: PlatformJson.string(json['task']) ?? '',
        from: PlatformJson.string(json['from']),
        to: PlatformJson.string(json['to']) ?? '',
      );
}
