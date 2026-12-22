import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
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

abstract class PlatformAdminServiceInterface {
  /// A session, or the second step of the sign-in where the server wants one.
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  });

  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  });

  /// Proves the second factor again on the session in hand. No new token and no
  /// new session: a refusal leaves the admin signed in and only the export
  /// refused.
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  });

  /// A success with no profile means there was no session to pick up; a failure
  /// of kind unauthenticated means there was one, and it is over.
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore();

  Future<PlatformAdminResult<PlatformAdminProfile>> profile();

  Future<void> signOut();

  Future<PlatformAdminResult<PlatformMarketDirectory>> markets();

  /// [windowDays] is how many days, ending today, to count; with none the server
  /// counts its own default window.
  Future<PlatformAdminResult<PlatformOverviewModel>> overview({required String market, int? windowDays});

  /// Operational health per market. [windowDays] is how many days back to look;
  /// with none, the server chooses its own window.
  Future<PlatformAdminResult<PlatformHealthModel>> health({required String market, int? windowDays});

  Future<PlatformAdminResult<PlatformReportState>> reports({required String market, int? windowDays});

  Future<PlatformAdminResult<PlatformAlertPage>> alerts({required String market, required int page, String? severity});

  /// The things behind one alert, as far as this grant may open them: which one it is about, or that there are
  /// several. The market is the alert's own and is not sent.
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities({required String alertId});

  /// Records that this operator has SEEN one alert. It silences nothing (L2-3).
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({required String alertId, String? note});

  /// ONE market's operational log, newest first (L2-4).
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({required String market, required int page});

  /// Writes one note on one market's log. It changes nothing anybody acts on.
  Future<PlatformAdminResult<PlatformMarketNoteModel>> writeMarketNote({required String market, required String note});

  /// ONE market's operational settings, with the scope the server declares (L2-5).
  Future<PlatformAdminResult<PlatformMarketSettingsPage>> marketSettings({required String market});

  /// Changes one operational setting of one market. A null [value] CLEARS it.
  Future<PlatformAdminResult<PlatformMarketSettingChanged>> writeMarketSetting({
    required String market,
    required String setting,
    required String? value,
  });

  /// ONE market's decisions about its shops' delegated tasks, newest first (L2-6).
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
  });

  /// Records the platform's decision about one delegated task of one shop. It grants nothing.
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  });

  /// One market's orders, newest first. ONE market by name: this answer is never
  /// of every market, and the app does not ask for one it knows will be refused.
  ///
  /// With a [narrowing] it is the orders an alert counted, and so for each of the
  /// lists below. The condition of one brings the days it was counted over, so no
  /// window is asked for beside it.
  Future<PlatformAdminResult<PlatformOrderPage>> orders({
    required String market,
    required int page,
    int? windowDays,
    PlatformListNarrowing? narrowing,
  });

  /// One market's refund requests, newest first. ONE market by name, for the
  /// reason the orders list takes one.
  Future<PlatformAdminResult<PlatformReturnPage>> returns({
    required String market,
    required int page,
    int? windowDays,
    PlatformListNarrowing? narrowing,
  });

  /// One market's live products, shortest stock first. ONE market by name, for
  /// the reason the orders list takes one. No window: there are no days to ask
  /// for.
  Future<PlatformAdminResult<PlatformProductPage>> products({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  });

  /// What ONE market's stock is promised to: held for orders, or divided between
  /// channels. ONE market by name, and no window, for the reason the products
  /// list takes neither.
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  });

  /// ONE market's shops and how many people may work in it. ONE market by name,
  /// and no window, for the reason the products list takes neither.
  Future<PlatformAdminResult<PlatformSellerPage>> sellers({
    required String market,
    required int page,
    PlatformListNarrowing? narrowing,
  });

  /// Whether ONE market can get a parcel to a customer, and what its products
  /// would ship with. No page: this answer is a state, not a list.
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market});

  /// What ONE market is configured to be: its settings, campaigns, policies,
  /// theme, support and integrations. No page: this answer is a state too.
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market});

  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions();

  Future<PlatformAdminResult<int>> endSession(int id);

  /// Succeeds with how many sessions were ended.
  Future<PlatformAdminResult<int>> endOtherSessions();

  /// The phones of THIS session that alerts are pushed to. No page and no
  /// window: a session has as many as it registered, which is normally one.
  Future<PlatformAdminResult<PlatformDeviceList>> devices();

  /// Registers this phone for alerts and succeeds with the topics the server
  /// subscribed it to. The token is the caller's to read; this layer only
  /// carries it.
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  });

  /// Stops sending alerts to one phone of this session; succeeds with its id.
  Future<PlatformAdminResult<int>> forgetDevice(int id);

  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs({required int page});

  /// ONE market's support issues, newest first, a page at a time (GCC-20 level 2).
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({required String market, required int page});

  /// Assigns one support issue to one employee (GCC-20 level 2). The market is
  /// the issue's own and is not sent.
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  });

  /// ONE market's stock reviews, a page at a time (GCC-20 level 2, L2-2).
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({required String market, required int page});

  /// Asks the seller of one product to review its stock. The market is the
  /// product's own and is not sent.
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({required int productId, String? note});

  /// ONE market's orders of a window of [windowDays] ending today, as the file
  /// the server streams. Both ends of the window are worked out here, from one
  /// reading of the clock, so a window cannot straddle midnight between them.
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required int windowDays,
  });
}
