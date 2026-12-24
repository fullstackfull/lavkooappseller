import 'dart:async';

import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service_interface.dart';

import 'fixtures.dart';

/// What a refusal looks like to the controller, made the way the client makes it.
PlatformAdminFailure refusal(String fixtureName, {DateTime? now}) => PlatformAdminFailure.fromResponse(
      statusCode: fixtureStatus(fixtureName),
      body: fixture(fixtureName),
      retryAfter: fixtureRetryAfter(fixtureName),
      now: now,
    );

/// A refusal; with [now], a wait the API names is counted from that moment and not from the wall clock.
PlatformAdminResult<T> refused<T>(String fixtureName, {DateTime? now}) =>
    PlatformAdminResult<T>.failure(refusal(fixtureName, now: now));

PlatformAdminResult<T> unreachable<T>() => PlatformAdminResult<T>.failure(const PlatformAdminFailure.network());

PlatformAdminProfile ownerProfile() => PlatformAdminProfile.fromJson(fixtureData('me_owner'));

PlatformAdminProfile restrictedProfile() => PlatformAdminProfile.fromJson(fixtureData('me_restricted'));

PlatformAdminSignIn ownerSignIn() => PlatformAdminSignIn.fromJson(fixtureData('login_success'));

/// The answer of the password step that asks for a code.
PlatformAdminSignInStep secondFactorWanted() => PlatformAdminSignInStep.fromJson(fixtureData('login_mfa_required'))!;

/// The answer of the second step, by the name of the fixture that carries it.
PlatformAdminSignIn secondFactorSignIn([String fixtureName = 'mfa_success_totp']) =>
    PlatformAdminSignIn.fromJson(fixtureData(fixtureName));

/// The service behind the controller: scripted, and it remembers what it was asked.
///
/// Every answer is a function so that a test can hold one back and let it go
/// later, which is how a late answer is made.
class FakePlatformAdminService implements PlatformAdminServiceInterface {
  final List<String> calls = <String>[];

  Future<PlatformAdminResult<PlatformAdminSignInStep>> Function() onSignIn =
      () async => PlatformAdminResult<PlatformAdminSignInStep>.success(PlatformAdminSessionOpened(ownerSignIn()));

  /// What each attempt at the second step handed over, in order: the challenge, the way and the code.
  final List<({String challenge, PlatformAdminMfaMethod method, String code})> secondFactorAttempts =
      <({String challenge, PlatformAdminMfaMethod method, String code})>[];

  Future<PlatformAdminResult<PlatformAdminSignIn>> Function() onSignInWithSecondFactor =
      () async => PlatformAdminResult<PlatformAdminSignIn>.success(secondFactorSignIn());

  Future<PlatformAdminResult<PlatformAdminProfile?>> Function() onRestore =
      () async => const PlatformAdminResult<PlatformAdminProfile?>.success(null);

  Future<PlatformAdminResult<PlatformAdminProfile>> Function() onProfile =
      () async => PlatformAdminResult<PlatformAdminProfile>.success(ownerProfile());

  Future<void> Function() onSignOut = () async {};

  Future<PlatformAdminResult<PlatformMarketDirectory>> Function() onMarkets = () async =>
      PlatformAdminResult<PlatformMarketDirectory>.success(
          PlatformMarketDirectory.fromJson(fixtureData('markets_owner')));

  Future<PlatformAdminResult<PlatformOverviewModel>> Function(String market, int? windowDays) onOverview =
      (String market, int? windowDays) async =>
          PlatformAdminResult<PlatformOverviewModel>.success(overviewOf(market, windowDays));

  Future<PlatformAdminResult<PlatformHealthModel>> Function(String market, int? windowDays) onHealth =
      (String market, int? windowDays) async => PlatformAdminResult<PlatformHealthModel>.success(healthOf(market));

  Future<PlatformAdminResult<PlatformAlertPage>> Function(String market, int page, String? severity) onAlerts =
      (String market, int page, String? severity) async =>
          PlatformAdminResult<PlatformAlertPage>.success(alertsOf(market, page, severity));

  /// What is behind an alert has no answer of its own here: it is about the alert a test raises, so the hook refuses
  /// until the test says what the server sent.
  Future<PlatformAdminResult<PlatformAlertEntities>> Function(String alertId) onAlertEntities =
      (String alertId) async => unreachable<PlatformAlertEntities>();

  /// What each list was narrowed to, in the order the lists were asked for: null for one that was asked for whole.
  final List<PlatformListNarrowing?> narrowings = <PlatformListNarrowing?>[];

  Future<PlatformAdminResult<PlatformOrderPage>> Function(String market, int page, int? windowDays) onOrders =
      (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformOrderPage>.success(ordersOf(market, page));

  Future<PlatformAdminResult<PlatformReturnPage>> Function(String market, int page, int? windowDays) onReturns =
      (String market, int page, int? windowDays) async =>
          PlatformAdminResult<PlatformReturnPage>.success(returnsOf(market, page));

  /// Products take NO window, so the hook takes none either: there is nothing for
  /// a test to pass and nothing for the controller to send.
  Future<PlatformAdminResult<PlatformProductPage>> Function(String market, int page) onProducts =
      (String market, int page) async => PlatformAdminResult<PlatformProductPage>.success(productsOf(market, page));

  /// What a market's stock is promised to takes no window either, for the reason
  /// the products hook takes none.
  Future<PlatformAdminResult<PlatformInventoryPage>> Function(String market, int page) onInventory =
      (String market, int page) async =>
          PlatformAdminResult<PlatformInventoryPage>.success(inventoryOf(market, page));

  /// Who sells in a market is a state and not something that happened between
  /// two dates, so this hook takes no window either.
  Future<PlatformAdminResult<PlatformSellerPage>> Function(String market, int page) onSellers =
      (String market, int page) async =>
          PlatformAdminResult<PlatformSellerPage>.success(sellersOf(market, page));

  /// Whether a market can deliver takes neither a window nor a page, so the hook
  /// takes the market alone.
  Future<PlatformAdminResult<PlatformLogisticsState>> Function(String market) onLogistics =
      (String market) async =>
          PlatformAdminResult<PlatformLogisticsState>.success(logisticsOf(market));

  /// How a market is set up takes neither a window nor a page either.
  Future<PlatformAdminResult<PlatformConfigurationState>> Function(String market) onConfiguration =
      (String market) async =>
          PlatformAdminResult<PlatformConfigurationState>.success(configurationOf(market));

  /// What a market sold over a window: unlike the two state drill-downs beside
  /// it, this one DOES take the days, because every figure in it is of them.
  Future<PlatformAdminResult<PlatformReportState>> Function(String market, int? windowDays) onReports =
      (String market, int? windowDays) async =>
          PlatformAdminResult<PlatformReportState>.success(reportOf(market));

  Future<PlatformAdminResult<List<PlatformSessionModel>>> Function() onSessions = () async =>
      PlatformAdminResult<List<PlatformSessionModel>>.success(
          fixtureRows('sessions_owner').map(PlatformSessionModel.fromJson).toList());

  Future<PlatformAdminResult<int>> Function(int id) onEndSession =
      (int id) async => PlatformAdminResult<int>.success(id);

  Future<PlatformAdminResult<int>> Function() onEndOtherSessions =
      () async => const PlatformAdminResult<int>.success(2);

  Future<PlatformAdminResult<PlatformDeviceList>> Function() onDevices =
      () async => PlatformAdminResult<PlatformDeviceList>.success(devicesOf('one'));

  Future<PlatformAdminResult<PlatformDeviceRegistration>> Function(PlatformDevicePlatform platform, String pushToken)
      onRegisterDevice = (PlatformDevicePlatform platform, String pushToken) async =>
          PlatformAdminResult<PlatformDeviceRegistration>.success(
              PlatformDeviceRegistration.fromJson(fixtureData('devices_registered')));

  Future<PlatformAdminResult<int>> Function(int id) onForgetDevice =
      (int id) async => PlatformAdminResult<int>.success(id);

  Future<PlatformAdminResult<PlatformStepUp>> Function(PlatformAdminMfaMethod method, String code) onStepUp =
      (PlatformAdminMfaMethod method, String code) async =>
          PlatformAdminResult<PlatformStepUp>.success(PlatformStepUp.fromJson(fixtureData('step_up_fresh')));

  Future<PlatformAdminResult<PlatformExportFile>> Function(String market, int windowDays) onExportOrders =
      (String market, int windowDays) async => PlatformAdminResult<PlatformExportFile>.success(exportOf(market));

  Future<PlatformAdminResult<PlatformAuditPage>> Function(int page) onAuditLogs =
      (int page) async => PlatformAdminResult<PlatformAuditPage>.success(auditOf(page));

  // The six level-2 functions. There is no fixture for any of them, so each hook
  // REFUSES by default -- unreachable, the one failure no answer of the API can be
  // mistaken for -- rather than answering a model built here by hand. A double
  // that invents an answer the server has never sent is a test of the double. A
  // test that wants one of these scripts its hook and says what the server sent.
  //
  // Nothing in this test tree scripts them yet: the six level-2 SCREENS have no
  // widget test of their own, which is recorded against task #444 and is not
  // closed by this file compiling again.

  Future<PlatformAdminResult<PlatformAlertAcknowledged>> Function(String alertId, String? note)
      onAcknowledgeAlert = (String alertId, String? note) async => unreachable<PlatformAlertAcknowledged>();

  Future<PlatformAdminResult<PlatformSupportIssuePage>> Function(String market, int page) onSupportIssues =
      (String market, int page) async => unreachable<PlatformSupportIssuePage>();

  Future<PlatformAdminResult<PlatformSupportAssignment>> Function(int issueId, int assigneeId)
      onAssignSupportIssue = (int issueId, int assigneeId) async => unreachable<PlatformSupportAssignment>();

  Future<PlatformAdminResult<PlatformStockReviewPage>> Function(String market, int page) onStockReviews =
      (String market, int page) async => unreachable<PlatformStockReviewPage>();

  Future<PlatformAdminResult<PlatformStockReviewAsked>> Function(int productId, String? note) onAskStockReview =
      (int productId, String? note) async => unreachable<PlatformStockReviewAsked>();

  Future<PlatformAdminResult<PlatformMarketNotePage>> Function(String market, int page) onMarketNotes =
      (String market, int page) async => unreachable<PlatformMarketNotePage>();

  Future<PlatformAdminResult<PlatformMarketNoteModel>> Function(String market, String note) onWriteMarketNote =
      (String market, String note) async => unreachable<PlatformMarketNoteModel>();

  Future<PlatformAdminResult<PlatformMarketSettingsPage>> Function(String market) onMarketSettings =
      (String market) async => unreachable<PlatformMarketSettingsPage>();

  Future<PlatformAdminResult<PlatformMarketSettingChanged>> Function(String market, String setting, String? value)
      onWriteMarketSetting =
      (String market, String setting, String? value) async => unreachable<PlatformMarketSettingChanged>();

  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> Function(String market, int page)
      onSellerTaskApprovals = (String market, int page) async => unreachable<PlatformSellerTaskApprovalPage>();

  Future<PlatformAdminResult<PlatformSellerTaskDecided>> Function(
          String market, int sellerId, String task, String decision, String? note) onDecideSellerTask =
      (String market, int sellerId, String task, String decision, String? note) async =>
          unreachable<PlatformSellerTaskDecided>();

  /// Records a list with what it was narrowed to written after it, and nothing for one that was asked for whole.
  void _recordList(String call, PlatformListNarrowing? narrowing) {
    narrowings.add(narrowing);
    calls.add(<String>[
      call,
      if (narrowing?.condition != null) 'condition=${narrowing!.condition}',
      if (narrowing?.id != null) 'id=${narrowing!.id}',
    ].join(' '));
  }

  int count(String prefix) => calls.where((String call) => call.startsWith(prefix)).length;

  /// The file of the market asked for: one with rows, and one of a market that
  /// sold nothing in the window.
  static PlatformExportFile exportOf(String market) {
    final String fixtureName = market == 'KW' ? 'export_orders_kw_none' : 'export_orders_sa';

    return PlatformExportFile(name: fixtureFileName(fixtureName), text: rawFixture(fixtureName));
  }

  /// The overview of the real answers that fits what was asked.
  static PlatformOverviewModel overviewOf(String market, int? windowDays) {
    final String fixtureName = switch ((market, windowDays)) {
      ('KW', _) => 'overview_owner_kw',
      (_, 7) => 'overview_owner_window_7',
      _ => 'overview_owner_all',
    };
    return PlatformOverviewModel.fromJson(fixtureData(fixtureName));
  }

  /// Every market's health, or one market's: Kuwait answers with its own, which has no unattributed row.
  static PlatformHealthModel healthOf(String market) =>
      PlatformHealthModel.fromJson(fixtureData(market == 'KW' ? 'health_owner_kw' : 'health_owner_all'));

  /// All markets answer with two pages of three and one, a market with nothing wrong with none.
  static PlatformAlertPage alertsOf(String market, int page, String? severity) {
    final String fixtureName;
    if (market == 'QA') {
      fixtureName = 'alerts_owner_qa_none';
    } else if (page == 2) {
      fixtureName = 'alerts_owner_page_2_of_2';
    } else if (severity == 'critical') {
      fixtureName = 'alerts_owner_critical';
    } else {
      fixtureName = 'alerts_owner_page_1_of_2';
    }
    return PlatformAlertPage.fromJson(fixtureRows(fixtureName), fixtureMeta(fixtureName));
  }

  /// Saudi answers with two pages, of two orders and of one; a market with nothing
  /// in the window answers with none. The envelope names the market it is of, which
  /// is what the controller checks before it shows the days and the moment.
  static PlatformOrderPage ordersOf(String market, int page) {
    final String fixtureName;
    if (market == 'KW') {
      fixtureName = 'orders_owner_kw_none';
    } else if (page == 2) {
      fixtureName = 'orders_owner_sa_page_2_of_2';
    } else {
      fixtureName = 'orders_owner_sa_page_1_of_2';
    }
    return PlatformOrderPage.fromJson(fixtureData(fixtureName), fixtureMeta(fixtureName));
  }

  /// The returns of the real answers that fit what was asked, as the orders do:
  /// Saudi answers with two pages, of two returns and of one, and a market with
  /// nothing in the window answers with none.
  static PlatformReturnPage returnsOf(String market, int page) {
    final String fixtureName;
    if (market == 'KW') {
      fixtureName = 'returns_owner_kw_none';
    } else if (page == 2) {
      fixtureName = 'returns_owner_sa_page_2_of_2';
    } else {
      fixtureName = 'returns_owner_sa_page_1_of_2';
    }
    return PlatformReturnPage.fromJson(fixtureData(fixtureName), fixtureMeta(fixtureName));
  }

  /// The products of the real answers that fit what was asked: Saudi answers with
  /// two pages of two, and a market with nothing on its shelves answers with none.
  /// The envelope names the market and the moment and NO window, which is what
  /// the screen shows.
  static PlatformProductPage productsOf(String market, int page) {
    final String fixtureName;
    if (market == 'KW') {
      fixtureName = 'products_owner_kw_none';
    } else if (page == 2) {
      fixtureName = 'products_owner_sa_page_2_of_2';
    } else {
      fixtureName = 'products_owner_sa_page_1_of_2';
    }
    return PlatformProductPage.fromJson(fixtureData(fixtureName), fixtureMeta(fixtureName));
  }

  /// What one market's stock is promised to, in the three worlds the API can be
  /// in: a market that keeps both halves and answers in two pages, one that
  /// keeps the holds alone, and one that keeps neither and says so instead of
  /// answering with zeros.
  static PlatformInventoryPage inventoryOf(String market, int page) {
    final String fixtureName;
    if (market == 'KW') {
      fixtureName = 'inventory_owner_kw_not_recorded';
    } else if (market == 'AE') {
      fixtureName = 'inventory_owner_ae_holds_only';
    } else if (page == 2) {
      fixtureName = 'inventory_owner_sa_page_2_of_2';
    } else {
      fixtureName = 'inventory_owner_sa_page_1_of_2';
    }
    return PlatformInventoryPage.fromJson(fixtureData(fixtureName), fixtureMeta(fixtureName));
  }

  /// One market's shops, in the four worlds the API can be in: a market whose
  /// two scopes are both kept and enforced and whose shops run to two pages, one
  /// that keeps the employees' scope but does not enforce it and keeps the
  /// shops' not at all, and one with no shop selling in it.
  static PlatformSellerPage sellersOf(String market, int page) {
    final String fixtureName;
    if (market == 'KW') {
      fixtureName = 'sellers_owner_kw_none';
    } else if (market == 'AE') {
      fixtureName = 'sellers_owner_ae_scopes_off';
    } else if (page == 2) {
      fixtureName = 'sellers_owner_sa_page_2_of_2';
    } else {
      fixtureName = 'sellers_owner_sa_page_1_of_2';
    }
    return PlatformSellerPage.fromJson(fixtureData(fixtureName), fixtureMeta(fixtureName));
  }

  /// Whether one market can deliver, in the four worlds the API can be in: the
  /// gate switched off, which is the Saudi platform of today; the gate on before
  /// the shipping migration, where every market reads the one set of methods; a
  /// market with methods kept per market and none of its own, which is the only
  /// NO this answer has; and one whose products record no source at all.
  static PlatformLogisticsState logisticsOf(String market) {
    final String fixtureName = switch (market) {
      'AE' => 'logistics_owner_ae_one_set',
      'KW' => 'logistics_owner_kw_no_method',
      'QA' => 'logistics_owner_qa_sources_not_recorded',
      _ => 'logistics_owner_sa_not_asked',
    };
    return PlatformLogisticsState.fromJson(fixtureData(fixtureName));
  }

  /// One market's configuration, in four worlds: the Saudi platform of today,
  /// whose state nobody recorded and whose theme is not asked for; a market with
  /// a recorded decision, a trade name, a text due to take effect and the
  /// platform's books standing in for its own; a paused market with no company
  /// recorded, no connection and a real zero of its own coupons; and one on an
  /// installation that keeps neither campaigns, nor channel accounts, nor books.
  static PlatformConfigurationState configurationOf(String market) {
    final String fixtureName = switch (market) {
      'AE' => 'configuration_owner_ae_one_set',
      'KW' => 'configuration_owner_kw_paused',
      'QA' => 'configuration_owner_qa_nothing_recorded',
      _ => 'configuration_owner_sa_fully_set',
    };
    return PlatformConfigurationState.fromJson(fixtureData(fixtureName));
  }

  /// One market's summary in the four worlds the answer can be in: everything
  /// recorded, with one currency and one company; two currencies and two
  /// companies with NO combined figure, because no rate covers them both; an
  /// installation that records neither currency, nor method, nor tax, nor a
  /// settlement ledger, each saying so in its own words; and a market whose six
  /// orders are a real zero of sales rather than a record that is not kept.
  static PlatformReportState reportOf(String market) {
    final String fixtureName = switch (market) {
      'AE' => 'report_owner_ae_two_currencies_no_combined',
      'KW' => 'report_owner_kw_nothing_recorded',
      'QA' => 'report_owner_qa_sold_nothing',
      _ => 'report_owner_sa_everything_recorded',
    };
    return PlatformReportState.fromJson(fixtureData(fixtureName));
  }

  /// The phones of a session in the three worlds the answer can be in: one
  /// Android phone with the topics of two markets; a session that registered
  /// none; and two phones, the second of which is a platform this app has never
  /// heard of, with no topics and no moment of registration.
  static PlatformDeviceList devicesOf(String world) {
    final String fixtureName = switch (world) {
      'none' => 'devices_owner_none',
      'two' => 'devices_owner_two_phones',
      _ => 'devices_owner_one_phone',
    };
    return PlatformDeviceList.fromJson(fixtureData(fixtureName));
  }

  static PlatformAuditPage auditOf(int page) {
    final String fixtureName = page == 1 ? 'audit_logs_owner_page_1_of_n' : 'audit_logs_owner';
    final List<Map<String, dynamic>> rows = fixtureRows(fixtureName);
    return PlatformAuditPage.fromJson(
      rows,
      <String, dynamic>{...fixtureMeta(fixtureName), 'page': page, 'has_more': page == 1},
    );
  }

  @override
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) {
    calls.add('signIn $email/$deviceName');
    return onSignIn();
  }

  @override
  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  }) {
    calls.add('signInWithSecondFactor ${method.name}');
    secondFactorAttempts.add((challenge: challenge, method: method, code: code));
    return onSignInWithSecondFactor();
  }

  @override
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore() {
    calls.add('restore');
    return onRestore();
  }

  @override
  Future<PlatformAdminResult<PlatformAdminProfile>> profile() {
    calls.add('profile');
    return onProfile();
  }

  @override
  Future<void> signOut() {
    calls.add('signOut');
    return onSignOut();
  }

  @override
  Future<PlatformAdminResult<PlatformMarketDirectory>> markets() {
    calls.add('markets');
    return onMarkets();
  }

  @override
  Future<PlatformAdminResult<PlatformOverviewModel>> overview({required String market, int? windowDays}) {
    calls.add('overview $market $windowDays');
    return onOverview(market, windowDays);
  }

  @override
  Future<PlatformAdminResult<PlatformHealthModel>> health({required String market, int? windowDays}) {
    calls.add('health $market $windowDays');
    return onHealth(market, windowDays);
  }

  @override
  Future<PlatformAdminResult<PlatformAlertPage>> alerts({required String market, required int page, String? severity}) {
    calls.add('alerts $market p$page $severity');
    return onAlerts(market, page, severity);
  }

  @override
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities({required String alertId}) {
    calls.add('alertEntities $alertId');
    return onAlertEntities(alertId);
  }

  @override
  Future<PlatformAdminResult<PlatformOrderPage>> orders(
      {required String market, required int page, int? windowDays, PlatformListNarrowing? narrowing}) {
    _recordList('orders $market p$page $windowDays', narrowing);
    return onOrders(market, page, windowDays);
  }

  @override
  Future<PlatformAdminResult<PlatformReturnPage>> returns(
      {required String market, required int page, int? windowDays, PlatformListNarrowing? narrowing}) {
    _recordList('returns $market p$page $windowDays', narrowing);
    return onReturns(market, page, windowDays);
  }

  @override
  Future<PlatformAdminResult<PlatformProductPage>> products(
      {required String market, required int page, PlatformListNarrowing? narrowing}) {
    _recordList('products $market p$page', narrowing);
    return onProducts(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory(
      {required String market, required int page, PlatformListNarrowing? narrowing}) {
    _recordList('inventory $market p$page', narrowing);
    return onInventory(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformSellerPage>> sellers(
      {required String market, required int page, PlatformListNarrowing? narrowing}) {
    _recordList('sellers $market p$page', narrowing);
    return onSellers(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market}) {
    calls.add('logistics $market');
    return onLogistics(market);
  }

  @override
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market}) {
    calls.add('configuration $market');
    return onConfiguration(market);
  }

  @override
  Future<PlatformAdminResult<PlatformReportState>> reports({required String market, int? windowDays}) {
    calls.add('reports $market $windowDays');
    return onReports(market, windowDays);
  }

  @override
  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions() {
    calls.add('sessions');
    return onSessions();
  }

  @override
  Future<PlatformAdminResult<int>> endSession(int id) {
    calls.add('endSession $id');
    return onEndSession(id);
  }

  @override
  Future<PlatformAdminResult<int>> endOtherSessions() {
    calls.add('endOtherSessions');
    return onEndOtherSessions();
  }

  @override
  Future<PlatformAdminResult<PlatformDeviceList>> devices() {
    calls.add('devices');
    return onDevices();
  }

  @override
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  }) {
    // The token's LENGTH and never the token: a recorded call is read in a
    // failure message, and these tests also look for the token in places it must
    // never be.
    calls.add('registerDevice ${platform.wire} ${pushToken.length}');
    return onRegisterDevice(platform, pushToken);
  }

  @override
  Future<PlatformAdminResult<int>> forgetDevice(int id) {
    calls.add('forgetDevice $id');
    return onForgetDevice(id);
  }

  @override
  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs({required int page}) {
    calls.add('auditLogs p$page');
    return onAuditLogs(page);
  }

  @override
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  }) {
    // The code's LENGTH and never the code, for the reason the push token is
    // recorded by its length.
    calls.add('stepUp ${method.name} ${code.length}');
    return onStepUp(method, code);
  }

  @override
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required int windowDays,
  }) {
    calls.add('exportOrders $market d$windowDays');
    return onExportOrders(market, windowDays);
  }

  @override
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({
    required String alertId,
    String? note,
  }) {
    // No market in the recorded call, because none is sent: the alert's market is
    // the alert's own and the server resolves it (L2-3).
    calls.add('acknowledgeAlert $alertId');
    return onAcknowledgeAlert(alertId, note);
  }

  @override
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({
    required String market,
    required int page,
  }) {
    calls.add('supportIssues $market p$page');
    return onSupportIssues(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  }) {
    // No market again: it is the issue's own (L2-1).
    calls.add('assignSupportIssue $issueId to $assigneeId');
    return onAssignSupportIssue(issueId, assigneeId);
  }

  @override
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({
    required String market,
    required int page,
  }) {
    calls.add('stockReviews $market p$page');
    return onStockReviews(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({
    required int productId,
    String? note,
  }) {
    // No market: it is the product's own (L2-2). The note is recorded as present
    // or absent and never quoted, as the trail itself records it.
    calls.add('askStockReview $productId note ${note == null ? 'none' : 'given'}');
    return onAskStockReview(productId, note);
  }

  @override
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({
    required String market,
    required int page,
  }) {
    calls.add('marketNotes $market p$page');
    return onMarketNotes(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformMarketNoteModel>> writeMarketNote({
    required String market,
    required String note,
  }) {
    // The note's LENGTH and never its text, for the reason the push token and the
    // step-up code are recorded by their lengths: the server's own audit line
    // records the length too.
    calls.add('writeMarketNote $market ${note.length}');
    return onWriteMarketNote(market, note);
  }

  @override
  Future<PlatformAdminResult<PlatformMarketSettingsPage>> marketSettings({required String market}) {
    calls.add('marketSettings $market');
    return onMarketSettings(market);
  }

  @override
  Future<PlatformAdminResult<PlatformMarketSettingChanged>> writeMarketSetting({
    required String market,
    required String setting,
    required String? value,
  }) {
    // Which setting, and whether a value was given or the box was CLEARED. The
    // value itself is not recorded: a support telephone number is somebody's.
    calls.add('writeMarketSetting $market $setting ${value == null ? 'cleared' : 'set'}');
    return onWriteMarketSetting(market, setting, value);
  }

  @override
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
  }) {
    calls.add('sellerTaskApprovals $market p$page');
    return onSellerTaskApprovals(market, page);
  }

  @override
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  }) {
    calls.add('decideSellerTask $market #$sellerId $task $decision');
    return onDecideSellerTask(market, sellerId, task, decision, note);
  }
}

/// An answer held back until the test lets it go.
class Gate<T> {
  final Completer<T> _completer = Completer<T>();

  Future<T> get future => _completer.future;

  void open(T value) => _completer.complete(value);
}
