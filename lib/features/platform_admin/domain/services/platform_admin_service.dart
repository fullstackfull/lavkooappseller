import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service_interface.dart';

class PlatformAdminService implements PlatformAdminServiceInterface {
  /// The most the API gives a page of alerts.
  static const int alertsPerPage = 50;

  /// The most the API gives a page of one market's operational notes.
  static const int marketNotesPerPage = 50;

  /// The most the API gives a page of one market's decisions about delegated tasks.
  static const int sellerTaskApprovalsPerPage = 50;

  /// The most the API gives a page of one market's orders.
  static const int ordersPerPage = 50;

  /// The most the API gives a page of one market's returns.
  static const int returnsPerPage = 50;

  /// The most the API gives a page of one market's products.
  static const int productsPerPage = 50;

  /// The most the API gives a page of what one market's stock is promised to.
  static const int inventoryPerPage = 50;

  /// The most the API gives a page of one market's shops.
  static const int sellersPerPage = 50;

  /// What the API gives a page of the audit log when it is not told.
  static const int auditLinesPerPage = 25;

  /// How many support issues one page holds, which is the server's ceiling for that
  /// list (GCC-20 level 2, L2-1).
  static const int supportIssuesPerPage = 50;

  /// How many stock reviews one page holds, which is the server's ceiling for that list (GCC-20 level 2, L2-2).
  static const int stockReviewsPerPage = 50;

  final PlatformAdminRepositoryInterface platformAdminRepoInterface;
  final DateTime Function() _now;

  PlatformAdminService({required this.platformAdminRepoInterface, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  @override
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) =>
      platformAdminRepoInterface.signIn(email: email, password: password, deviceName: deviceName);

  @override
  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  }) =>
      platformAdminRepoInterface.signInWithSecondFactor(challenge: challenge, method: method, code: code);

  @override
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  }) =>
      platformAdminRepoInterface.stepUp(method: method, code: code);

  @override
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore() => platformAdminRepoInterface.restore();

  @override
  Future<PlatformAdminResult<PlatformAdminProfile>> profile() => platformAdminRepoInterface.profile();

  @override
  Future<void> signOut() => platformAdminRepoInterface.signOut();

  @override
  Future<PlatformAdminResult<PlatformMarketDirectory>> markets() => platformAdminRepoInterface.markets();

  @override
  Future<PlatformAdminResult<PlatformOverviewModel>> overview({required String market, int? windowDays}) =>
      platformAdminRepoInterface.overview(
        market: market,
        from: windowDays == null ? null : PlatformWindows.firstDay(days: windowDays, today: _now()),
      );

  @override
  Future<PlatformAdminResult<PlatformHealthModel>> health({required String market, int? windowDays}) =>
      platformAdminRepoInterface.health(
        market: market,
        from: windowDays == null ? null : PlatformWindows.firstDay(days: windowDays, today: _now()),
      );

  @override
  Future<PlatformAdminResult<PlatformReportState>> reports({required String market, int? windowDays}) =>
      platformAdminRepoInterface.reports(
        market: market,
        from: windowDays == null ? null : PlatformWindows.firstDay(days: windowDays, today: _now()),
      );

  @override
  Future<PlatformAdminResult<PlatformAlertPage>> alerts(
          {required String market, required int page, String? severity}) =>
      platformAdminRepoInterface.alerts(market: market, page: page, perPage: alertsPerPage, severity: severity);

  @override
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities({required String alertId}) =>
      platformAdminRepoInterface.alertEntities(alertId: alertId);

  @override
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({required String alertId, String? note}) =>
      platformAdminRepoInterface.acknowledgeAlert(alertId: alertId, note: note);

  @override
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({required String market, required int page}) =>
      platformAdminRepoInterface.marketNotes(market: market, page: page, perPage: marketNotesPerPage);

  @override
  Future<PlatformAdminResult<PlatformMarketNoteModel>> writeMarketNote({required String market, required String note}) =>
      platformAdminRepoInterface.writeMarketNote(market: market, note: note);

  @override
  Future<PlatformAdminResult<PlatformMarketSettingsPage>> marketSettings({required String market}) =>
      platformAdminRepoInterface.marketSettings(market: market);

  @override
  Future<PlatformAdminResult<PlatformMarketSettingChanged>> writeMarketSetting({
    required String market,
    required String setting,
    required String? value,
  }) =>
      platformAdminRepoInterface.writeMarketSetting(market: market, setting: setting, value: value);

  @override
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
  }) =>
      platformAdminRepoInterface.sellerTaskApprovals(
        market: market,
        page: page,
        perPage: sellerTaskApprovalsPerPage,
      );

  @override
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  }) =>
      platformAdminRepoInterface.decideSellerTask(
        market: market,
        sellerId: sellerId,
        task: task,
        decision: decision,
        note: note,
      );

  @override
  Future<PlatformAdminResult<PlatformOrderPage>> orders({
    required String market,
    required int page,
    int? windowDays,
    PlatformListNarrowing? narrowing,
  }) =>
      platformAdminRepoInterface.orders(
        market: market,
        page: page,
        perPage: ordersPerPage,
        from: windowDays == null ? null : PlatformWindows.firstDay(days: windowDays, today: _now()),
        narrowing: narrowing,
      );

  @override
  Future<PlatformAdminResult<PlatformReturnPage>> returns({
    required String market,
    required int page,
    int? windowDays,
    PlatformListNarrowing? narrowing,
  }) =>
      platformAdminRepoInterface.returns(
        market: market,
        page: page,
        perPage: returnsPerPage,
        from: windowDays == null ? null : PlatformWindows.firstDay(days: windowDays, today: _now()),
        narrowing: narrowing,
      );

  @override
  Future<PlatformAdminResult<PlatformProductPage>> products({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  }) =>
      platformAdminRepoInterface.products(market: market, page: page, perPage: productsPerPage, narrowing: narrowing);

  @override
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  }) =>
      platformAdminRepoInterface.inventory(market: market, page: page, perPage: inventoryPerPage, narrowing: narrowing);

  @override
  Future<PlatformAdminResult<PlatformSellerPage>> sellers({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  }) =>
      platformAdminRepoInterface.sellers(market: market, page: page, perPage: sellersPerPage, narrowing: narrowing);

  @override
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market}) =>
      platformAdminRepoInterface.logistics(market: market);

  @override
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market}) =>
      platformAdminRepoInterface.configuration(market: market);

  @override
  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions() => platformAdminRepoInterface.sessions();

  @override
  Future<PlatformAdminResult<int>> endSession(int id) => platformAdminRepoInterface.endSession(id);

  @override
  Future<PlatformAdminResult<int>> endOtherSessions() => platformAdminRepoInterface.endOtherSessions();

  @override
  Future<PlatformAdminResult<PlatformDeviceList>> devices() => platformAdminRepoInterface.devices();

  @override
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  }) =>
      platformAdminRepoInterface.registerDevice(platform: platform, pushToken: pushToken);

  @override
  Future<PlatformAdminResult<int>> forgetDevice(int id) => platformAdminRepoInterface.forgetDevice(id);

  @override
  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs({required int page}) =>
      platformAdminRepoInterface.auditLogs(page: page, perPage: auditLinesPerPage);

  @override
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({required String market, required int page}) =>
      platformAdminRepoInterface.supportIssues(market: market, page: page, perPage: supportIssuesPerPage);

  @override
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  }) =>
      platformAdminRepoInterface.assignSupportIssue(issueId: issueId, assigneeId: assigneeId);

  @override
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({required String market, required int page}) =>
      platformAdminRepoInterface.stockReviews(market: market, page: page, perPage: stockReviewsPerPage);

  @override
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({required int productId, String? note}) =>
      platformAdminRepoInterface.askStockReview(productId: productId, note: note);

  @override
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required int windowDays,
  }) {
    // The clock is read ONCE: a `from` worked out just before midnight and a
    // `to` worked out just after would ask for a window a day longer than the
    // one the operator chose.
    final DateTime today = _now();

    return platformAdminRepoInterface.exportOrders(
      market: market,
      from: PlatformWindows.firstDay(days: windowDays, today: today),
      to: PlatformWindows.day(today),
    );
  }
}
