import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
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

/// Everything the app asks of the platform admin API, and the one place its
/// session lives.
abstract class PlatformAdminRepositoryInterface {
  /// Signs in with the admin's own e-mail and password. Where the server wants no second
  /// factor the answer is a session, and its token is kept, here and in the platform's own
  /// secure storage. Where it does, the answer is a challenge and nothing is kept: there is
  /// no session until the second step gives one.
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  });

  /// The second step of a sign-in: the code the admin typed, for the challenge the password
  /// step gave. On success the session is kept as [signIn] keeps one. A refusal says nothing
  /// of why, and leaves nothing behind.
  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  });

  /// Proves the second factor again on the session already in hand, for the one
  /// route that asks for a recent proof. It is the second step of a sign-in
  /// without the challenge: the session says who is asking.
  ///
  /// There is no new token, so a refusal here does NOT end the session: the
  /// admin is still signed in, and only the export is still refused. Where the
  /// server asks for no second factor at all the answer says so in its reason
  /// and no code was read.
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  });

  /// Picks up the session a previous launch left behind and asks the server who
  /// it belongs to. A success with no profile means there was no session; a
  /// failure of kind unauthenticated means there was one, and it is over.
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore();

  Future<PlatformAdminResult<PlatformAdminProfile>> profile();

  /// Ends the session on this phone, whatever the server says, and then asks the
  /// server to end it there too.
  Future<void> signOut();

  Future<PlatformAdminResult<PlatformMarketDirectory>> markets();

  /// [from] is the first day of the window, `YYYY-MM-DD`; the window ends today.
  /// With none, the server chooses its own.
  Future<PlatformAdminResult<PlatformOverviewModel>> overview({required String market, String? from});

  /// Operational health per market: payment attempts that never came back, and
  /// integrations that have stopped syncing. [from] is the first day of the
  /// window, `YYYY-MM-DD`; with none, the server chooses its own.
  Future<PlatformAdminResult<PlatformHealthModel>> health({required String market, String? from});

  Future<PlatformAdminResult<PlatformReportState>> reports({required String market, String? from});

  Future<PlatformAdminResult<PlatformAlertPage>> alerts({
    required String market,
    required int page,
    required int perPage,
    String? severity,
  });

  /// The things behind one alert, by the id `alerts` gave: kind, id, market and
  /// the way to each, and no name.
  ///
  /// It sends NO MARKET, for the reason [acknowledgeAlert] sends none. The first
  /// page is all the app asks for: one thing is opened by itself and several by
  /// the list that shows them all. A kind the grant may not list is held back and
  /// said in the answer, and an alert that is over is not found.
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities({required String alertId});

  /// Records that this operator has SEEN one alert, by the id `alerts` gave.
  ///
  /// It SILENCES NOTHING -- the alert stays in the list at its severity -- and it
  /// sends NO MARKET: the alert's market is the alert's own, resolved on the
  /// server from the live list for this grant (L2-3).
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({required String alertId, String? note});

  /// ONE market's operational log, newest first. The server refuses `all` with a
  /// 422, as every drill-down of this API does (L2-4).
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({
    required String market,
    required int page,
    required int perPage,
  });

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

  /// ONE market's decisions about its shops' delegated tasks, newest first. The
  /// server refuses `all` with a 422, as every drill-down of this API does (L2-6).
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
    required int perPage,
  });

  /// Records the platform's decision about one delegated task of one shop.
  ///
  /// **It grants nothing**: an approval lets a permission the shop's owner already
  /// delegated go on applying, and withholding one only narrows.
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  });

  /// One market's orders as a LIST and not as a count: the drill-down under a
  /// market card. ONE market and never every one -- the server refuses `all`
  /// with a 422, because a list across markets would put the orders of a market
  /// the viewer may not see next to the ones they may. [from] is the first day
  /// of the window, `YYYY-MM-DD`; with none, the server chooses its own.
  ///
  /// [legalEntity] narrows the page to the orders ONE company sold, by the id
  /// the rows and `legal_entity.id` carry. It is the order's own company and not
  /// the market's -- the registry holds one company for each country -- so the
  /// ids this takes are the ids of the orders on the page. One the server does
  /// not recognise is refused with the ids that would have been taken, and an
  /// installation whose orders record no company refuses the narrowing outright
  /// (`PlatformAdminFailureKind.orderLegalEntityNotRecorded`), which is why a
  /// screen reads `legal_entity.recorded` before offering it.
  ///
  /// [narrowing] leaves the rows an alert counted, and so in each of the lists
  /// below. The condition of one settles the days and the companies the alert was
  /// counted over: the server refuses [from] and [legalEntity] beside it.
  Future<PlatformAdminResult<PlatformOrderPage>> orders({
    required String market,
    required int page,
    required int perPage,
    String? from,
    int? legalEntity,
    PlatformListNarrowing? narrowing,
  });

  /// One market's refund requests as a LIST and not as a count: the returns
  /// drill-down under a market card, in the shape the orders list has. ONE market
  /// and never every one -- the server refuses `all` with a 422. [from] is the
  /// first day of the window, `YYYY-MM-DD`; with none, the server chooses its own.
  Future<PlatformAdminResult<PlatformReturnPage>> returns({
    required String market,
    required int page,
    required int perPage,
    String? from,
    PlatformListNarrowing? narrowing,
  });

  /// One market's live products and their stock as a LIST and not as a count:
  /// the stock drill-down under a market card, in the shape the orders and the
  /// returns lists have. ONE market and never every one -- the server refuses
  /// `all` with a 422. There is NO window and no [from]: stock is the state of
  /// the shelf now.
  Future<PlatformAdminResult<PlatformProductPage>> products({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  });

  /// ONE market's stock that is promised to orders or divided between channels,
  /// product by product: the counts' own list, where [products] is the
  /// catalogue's. ONE market and never every one -- the server refuses `all`
  /// with a 422. There is NO window and no [from], for the reason the products
  /// list has none.
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  });

  /// ONE market's shops, the catalogue each holds there, and how many people may
  /// work in it. ONE market and never every one -- the server refuses `all` with
  /// a 422. No window and no [from]: which shops sell in a market is a state.
  Future<PlatformAdminResult<PlatformSellerPage>> sellers({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  });

  /// Whether ONE market can get a parcel to a customer. No page and no window:
  /// this is a state.
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market});

  /// What ONE market is configured to be. No page and no window: this is a
  /// state.
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market});

  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions();

  /// Ends one of the admin's own sessions; succeeds with its id.
  Future<PlatformAdminResult<int>> endSession(int id);

  /// Ends every session of the admin but the one that asks; succeeds with how many it ended.
  Future<PlatformAdminResult<int>> endOtherSessions();

  /// The phones of THIS session that alerts are pushed to. A device belongs to
  /// the session and not to the admin, so this is never every phone the admin
  /// has signed in on.
  Future<PlatformAdminResult<PlatformDeviceList>> devices();

  /// Registers this phone for the alerts of the markets the grant allows, and
  /// succeeds with the topics the SERVER subscribed it to. Sending the same
  /// token again in the same session replaces those topics.
  ///
  /// The token goes in the body of this one call and is kept nowhere: no field,
  /// no store, and nothing the answer carries.
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  });

  /// Stops sending alerts to one phone of this session; succeeds with its id. A
  /// device of another session is not found.
  Future<PlatformAdminResult<int>> forgetDevice(int id);

  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs({required int page, required int perPage});

  /// ONE market's support issues, newest first (GCC-20 level 2, L2-1).
  ///
  /// The market is never `all`: the server refuses the word with a 422, as it
  /// does for every drill-down of one market. The answer holds no customer and
  /// nothing a customer wrote.
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({
    required String market,
    required int page,
    required int perPage,
  });

  /// Assigns one support issue to one employee (GCC-20 level 2, L2-1).
  ///
  /// The MARKET IS NOT SENT: it is the issue's own, and the server checks it
  /// against the grant. Needs the capability, the daily-operations level and a
  /// second factor proved within the last few minutes, so a refusal may be
  /// `step_up_required` and the caller should prove it again and ask once more.
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  });

  /// ONE market's stock reviews, open asks first (GCC-20 level 2, L2-2).
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({
    required String market,
    required int page,
    required int perPage,
  });

  /// Asks the seller of one product to review its stock (GCC-20 level 2, L2-2).
  ///
  /// **It writes no stock.** The MARKET IS NOT SENT: it is the product's own, and
  /// the server checks it against the grant. A second ask about a product whose
  /// first ask is still open is refused with `stock_review_already_open`, which no
  /// retry changes.
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({
    required int productId,
    String? note,
  });

  /// ONE market's orders of one window, as the file the server streams. The
  /// only call of this API that answers something other than JSON, and the only
  /// one that needs [stepUp] proved within the last few minutes as well as a
  /// grant.
  ///
  /// The market is never `all`: a file holds one named market, and the server
  /// refuses the word. Both ends of the window are sent, because what the file
  /// says it covers is the window the server was asked for.
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required String from,
    required String to,
  });
}
