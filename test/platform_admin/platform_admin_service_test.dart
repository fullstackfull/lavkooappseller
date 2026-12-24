import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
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
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service.dart';

/// How a window is asked for, and the sizes of the pages the screens ask for.
void main() {
  late _RecordingRepository repository;

  PlatformAdminService serviceAt(DateTime now) {
    repository = _RecordingRepository();
    return PlatformAdminService(
        platformAdminRepoInterface: repository, now: () => now);
  }

  group('the first day of a window', () {
    test('a window of n days ending today starts n - 1 days before today', () {
      final DateTime today = DateTime(2026, 11, 17, 23, 59);

      expect(PlatformWindows.firstDay(days: 1, today: today), '2026-11-17');
      expect(PlatformWindows.firstDay(days: 7, today: today), '2026-11-11');
      expect(PlatformWindows.firstDay(days: 30, today: today), '2026-10-19');
      expect(PlatformWindows.firstDay(days: 92, today: today), '2026-08-18');
    });

    test('crosses a month, a year and a leap day as the calendar does', () {
      expect(PlatformWindows.firstDay(days: 7, today: DateTime(2026, 3, 3)),
          '2026-02-25');
      expect(PlatformWindows.firstDay(days: 7, today: DateTime(2028, 3, 3)),
          '2028-02-26');
      expect(PlatformWindows.firstDay(days: 92, today: DateTime(2026, 1, 10)),
          '2025-10-11');
    });

    test(
        'is the same wherever the clocks change, because it counts days and not hours',
        () {
      expect(PlatformWindows.firstDay(days: 7, today: DateTime(2026, 3, 29)),
          '2026-03-23');
      expect(PlatformWindows.firstDay(days: 7, today: DateTime(2026, 10, 26)),
          '2026-10-20');
    });

    test(
        'is written with the digits the API reads, whatever the language of the app',
        () async {
      await initializeDateFormatting('ar', null);
      final String? before = Intl.defaultLocale;
      Intl.defaultLocale = 'ar';

      try {
        expect(PlatformWindows.firstDay(days: 7, today: DateTime(2026, 1, 9)),
            '2026-01-03');
      } finally {
        Intl.defaultLocale = before;
      }
    });

    test(
        'offers a week, a month and the longest the API allows, and the month is what the API answers by default',
        () {
      expect(PlatformWindows.choices, <int>[7, 30, 92]);
      expect(PlatformWindows.defaultDays, 30);
      expect(PlatformWindows.choices, contains(PlatformWindows.defaultDays));
    });
  });

  group('the service', () {
    test('asks the overview for a window by its first day, counted from today',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.overview(market: 'KW', windowDays: 7);

      expect(repository.overviewCalls, <String>['KW from 2026-11-11']);
    });

    test(
        'asks for no window at all when it has none, so the server chooses its own',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.overview(market: 'all');

      expect(repository.overviewCalls, <String>['all from null']);
    });

    test(
        'asks for health by the same first day as the overview, so the two cannot disagree about the window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.health(market: 'KW', windowDays: 7);
      await service.health(market: 'all');

      expect(repository.healthCalls,
          <String>['KW from 2026-11-11', 'all from null']);
    });

    test(
        'asks for a report by the same first day as the overview and the health, and for no last day at all',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.reports(market: 'SA', windowDays: 7);
      await service.reports(market: 'SA');

      // The first day and NOT the last: the day a report ends on is the day in
      // the zone the platform stamps its rows in, and this phone's is not
      // always that zone. Asking for a last day would be this phone deciding
      // where the window ends.
      expect(repository.reportCalls,
          <String>['SA from 2026-11-11', 'SA from null']);
    });

    test(
        'asks for the largest page of alerts the API gives, with the filters it was handed',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17));

      await service.alerts(market: 'KW', page: 2, severity: 'critical');
      await service.alerts(market: 'all', page: 1);

      expect(repository.alertCalls,
          <String>['KW p2 x50 critical', 'all p1 x50 null']);
    });

    test('asks for the default page of the audit log', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17));

      await service.auditLogs(page: 3);

      expect(repository.auditCalls, <String>['p3 x25']);
    });

    test(
        'asks for the largest page of orders the API gives, by the window the overview used',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.orders(market: 'KW', page: 2, windowDays: 7);
      await service.orders(market: 'SA', page: 1);

      expect(repository.orderCalls,
          <String>['KW p2 x50 from 2026-11-11', 'SA p1 x50 from null']);
    });

    test(
        'asks for returns the same way it asks for orders, because they are one drill-down twice',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.returns(market: 'KW', page: 2, windowDays: 7);
      await service.returns(market: 'SA', page: 1);

      expect(repository.returnCalls,
          <String>['KW p2 x50 from 2026-11-11', 'SA p1 x50 from null']);
    });

    test(
        'asks for the largest page of products the API gives, and never for a window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.products(market: 'KW', page: 2);
      await service.products(market: 'SA', page: 1);

      // No `from` in either call, and the service has no window to pass: stock
      // is the state of the shelf now, so the days the overview is showing make
      // no difference to what is asked for here.
      expect(repository.productCalls, <String>['KW p2 x50', 'SA p1 x50']);
    });

    test(
        'asks for the largest page of promised stock the API gives, and never for a window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.inventory(market: 'KW', page: 1);
      await service.inventory(market: 'SA', page: 3);

      // No `from` here either: what is held now is the state of the shelf now.
      expect(repository.inventoryCalls, <String>['KW p1 x50', 'SA p3 x50']);
    });

    test('asks for one market\'s shops a page at a time, and never for a window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.sellers(market: 'AE', page: 1);
      await service.sellers(market: 'SA', page: 2);

      // Who sells in a market is a state as well, so the window the overview is
      // showing is not passed on here either.
      expect(repository.sellerCalls, <String>['AE p1 x50', 'SA p2 x50']);
    });

    test('asks whether one market can deliver, with no page and no window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.logistics(market: 'KW');
      await service.logistics(market: 'SA');

      // The market alone. There is nothing else for the service to add: this
      // answer is a state, and the server takes neither a page nor a window.
      expect(repository.logisticsCalls, <String>['KW', 'SA']);
    });

    test('hands one market\'s configuration on with the market and nothing else',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.configuration(market: 'QA');
      await service.configuration(market: 'SA');

      // The market alone again: how a market is set up is a state, so there is
      // no page to pick a size for and no window to resolve.
      expect(repository.configurationCalls, <String>['QA', 'SA']);
    });

    // The six acts of daily operations (GCC-20 level 2). Each list gets the page
    // size the server ceilings at, and each write is handed over as it was given:
    // these ran in no test until the branch was repaired, which is how six slices
    // were pushed onto a red branch and called done.

    test('asks for the largest page of support issues the API gives, and never for a window', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.supportIssues(market: 'KW', page: 1);
      await service.supportIssues(market: 'SA', page: 3);

      // No `from`: an issue is open or it is not, and the window the overview is
      // showing says nothing about which issues are waiting (L2-1).
      expect(repository.supportCalls, <String>['KW p1 x50', 'SA p3 x50']);
    });

    test('hands an assignment over with the issue and the employee, and NO market', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.assignSupportIssue(issueId: 42, assigneeId: 7);

      // The market is the issue's own, read off the row by the server and checked
      // against the grant. There is nothing here for the service to add (L2-1).
      expect(repository.supportCalls, <String>['assign 42 to 7']);
    });

    test('asks for the largest page of stock reviews the API gives, and never for a window', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.stockReviews(market: 'AE', page: 2);

      expect(repository.stockReviewCalls, <String>['AE p2 x50']);
    });

    test('asks for a stock review by the product alone, with the note as it was given or absent', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.askStockReview(productId: 11, note: 'the shelf count looks wrong');
      await service.askStockReview(productId: 12);

      // An absent reason is not an empty one, so the second call carries null and
      // not '' -- and no market either: it is the product's own (L2-2).
      expect(repository.stockReviewCalls,
          <String>['ask 11 note the shelf count looks wrong', 'ask 12 note null']);
    });

    test('acknowledges an alert by its id, with no market and the note as it was given', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.acknowledgeAlert(alertId: 'payments.stalled:KW');
      await service.acknowledgeAlert(alertId: 'payments.stalled:SA', note: 'the gateway was down');

      // The id carries the market the server resolves it in; the app names none.
      expect(repository.alertAcknowledgements, <String>[
        'payments.stalled:KW note null',
        'payments.stalled:SA note the gateway was down',
      ]);
    });

    test('asks what is behind an alert by its id, with no market', () async {
      await serviceAt(DateTime(2026, 11, 17, 9)).alertEntities(alertId: 'ab12');

      expect(repository.alertCalls, <String>['behind ab12']);
    });

    test('hands on what an alert narrowed a list to, whichever list it is', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));
      const PlatformListNarrowing narrowing = (condition: 'oversold', id: 7);

      await service.orders(market: 'KW', page: 1, narrowing: narrowing);
      await service.returns(market: 'KW', page: 1, narrowing: narrowing);
      await service.products(market: 'KW', page: 1, narrowing: narrowing);
      await service.inventory(market: 'KW', page: 1, narrowing: narrowing);
      await service.sellers(market: 'KW', page: 1, narrowing: narrowing);

      expect(<String>[
        ...repository.orderCalls,
        ...repository.returnCalls,
        ...repository.productCalls,
        ...repository.inventoryCalls,
        ...repository.sellerCalls,
      ], everyElement(endsWith(' only oversold #7')));
      expect(repository.orderCalls.single, 'KW p1 x50 from null only oversold #7');
    });

    test("asks for the largest page of a market's notes, and writes one with its market", () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.marketNotes(market: 'QA', page: 1);
      await service.writeMarketNote(market: 'QA', note: 'the courier is on holiday until Sunday');

      // The write DOES name a market, because a note is ABOUT one and there is no
      // row to take it from -- the opposite call from the three above (L2-4).
      expect(repository.marketNoteCalls, <String>[
        'QA p1 x50',
        'write QA "the courier is on holiday until Sunday"',
      ]);
    });

    test('asks a market for its settings with the market alone, and clears one by sending null', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.marketSettings(market: 'BH');
      await service.writeMarketSetting(market: 'BH', setting: 'support_telephone', value: '+973 1700 0000');
      await service.writeMarketSetting(market: 'BH', setting: 'support_telephone', value: null);

      // Null is how a setting is CLEARED, and it travels as null rather than being
      // left out: an operator who empties the box has decided something (L2-5).
      expect(repository.marketSettingCalls, <String>[
        'BH',
        'write BH support_telephone = +973 1700 0000',
        'write BH support_telephone = null',
      ]);
    });

    test("asks for the largest page of a market's seller-task decisions, and takes one with its market", () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.sellerTaskApprovals(market: 'OM', page: 1);
      await service.decideSellerTask(
          market: 'OM', sellerId: 9, task: 'payouts.request', decision: 'withheld', note: 'awaiting the bank');
      await service.decideSellerTask(market: 'OM', sellerId: 9, task: 'payouts.request', decision: 'approved');

      // The market, because a decision is OF a market; the note only when given.
      expect(repository.sellerTaskCalls, <String>[
        'OM p1 x50',
        'decide OM #9 payouts.request withheld note awaiting the bank',
        'decide OM #9 payouts.request approved note null',
      ]);
    });

    test(
        'hands a sign-in to the repository as it is, and nothing is added to it',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17));

      await service.signIn(
          email: 'owner@example.test',
          password: 'a-password',
          deviceName: 'Pixel 9');

      expect(repository.signIns,
          <String>['owner@example.test/a-password/Pixel 9']);
    });

    test(
        'hands the second step to the repository as it is: the challenge, the way and the code',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17));

      await service.signInWithSecondFactor(
          challenge: 'lkpc_x',
          method: PlatformAdminMfaMethod.recoveryCode,
          code: 'abcde-fghj2');

      expect(
          repository.secondSteps, <String>['lkpc_x/recoveryCode/abcde-fghj2']);
    });

    test('asks the repository to end the other sessions, and nothing more',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17));

      await service.endOtherSessions();

      expect(repository.endOtherSessionsCalls, 1);
    });

    test('asks for the phones of this session with no page and no window',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.devices();
      await service.devices();

      // Which phones a session has registered is neither a page nor a window:
      // the server answers the lot, and the service has nothing to add.
      expect(repository.deviceCalls, <String>['devices', 'devices']);
    });

    test('hands a registration on with the platform and the token unchanged',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.registerDevice(
          platform: PlatformDevicePlatform.android, pushToken: 'a-push-token');
      await service.registerDevice(
          platform: PlatformDevicePlatform.ios, pushToken: 'another-token');

      // The topics a phone is subscribed to are the server's to decide, so a
      // registration carries only what the server cannot know: which build this
      // is, and where to push to.
      expect(repository.deviceCalls, <String>[
        'registerDevice android a-push-token',
        'registerDevice ios another-token',
      ]);
    });

    test('asks for one phone to be forgotten by its id alone', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.forgetDevice(4);

      expect(repository.deviceCalls, <String>['forgetDevice 4']);
    });
  });

  group('proving it is you again, and the file that leaves', () {
    test('hands the method and the code over unchanged', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.stepUp(
          method: PlatformAdminMfaMethod.totp, code: '123456');
      await service.stepUp(
          method: PlatformAdminMfaMethod.recoveryCode, code: 'abcd-efgh');

      // The code is the admin's own second factor: the service neither pads it,
      // trims it nor checks its shape, because only the server knows what a
      // valid one looks like, and a code it rejected is the server's answer to
      // give, not the app's to guess.
      expect(repository.stepUpCalls, <String>[
        'stepUp totp 123456',
        'stepUp recovery_code abcd-efgh',
      ]);
    });

    test('resolves both ends of the export window from one reading of the clock',
        () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.exportOrders(market: 'SA', windowDays: 30);

      // Both ends come from the same `today`. Were the service to read the
      // clock twice, an export asked for in the last moment of a day could
      // name a window that ends the day before it starts.
      expect(repository.exportCalls,
          <String>['exportOrders SA 2026-10-19 2026-11-17']);
    });

    test('names a one-day export with the same day at both ends', () async {
      final PlatformAdminService service =
          serviceAt(DateTime(2026, 11, 17, 23, 59));

      await service.exportOrders(market: 'KW', windowDays: 1);

      expect(repository.exportCalls,
          <String>['exportOrders KW 2026-11-17 2026-11-17']);
    });

    test('sends the market it was given and never widens it', () async {
      final PlatformAdminService service = serviceAt(DateTime(2026, 11, 17, 9));

      await service.exportOrders(market: 'AE', windowDays: 7);

      // The route refuses `all` with `one_market_only`, so a widened market
      // would be a round trip that cannot succeed. The screen is what holds
      // the admin to one market; the service does not second-guess it.
      expect(repository.exportCalls.single, isNot(contains('all')));
      expect(repository.exportCalls,
          <String>['exportOrders AE 2026-11-11 2026-11-17']);
    });
  });
}

class _RecordingRepository implements PlatformAdminRepositoryInterface {
  final List<String> overviewCalls = <String>[];
  final List<String> healthCalls = <String>[];
  final List<String> alertCalls = <String>[];
  final List<String> auditCalls = <String>[];
  final List<String> orderCalls = <String>[];
  final List<String> returnCalls = <String>[];
  final List<String> productCalls = <String>[];
  final List<String> inventoryCalls = <String>[];
  final List<String> sellerCalls = <String>[];
  final List<String> logisticsCalls = <String>[];
  final List<String> configurationCalls = <String>[];
  final List<String> reportCalls = <String>[];
  final List<String> deviceCalls = <String>[];
  final List<String> exportCalls = <String>[];
  final List<String> stepUpCalls = <String>[];
  final List<String> supportCalls = <String>[];
  final List<String> stockReviewCalls = <String>[];
  final List<String> alertAcknowledgements = <String>[];
  final List<String> marketNoteCalls = <String>[];
  final List<String> marketSettingCalls = <String>[];
  final List<String> sellerTaskCalls = <String>[];
  final List<String> signIns = <String>[];
  final List<String> secondSteps = <String>[];
  int endOtherSessionsCalls = 0;

  static const PlatformAdminResult<Never> _nothing =
      PlatformAdminResult<Never>.failure(PlatformAdminFailure.network());

  @override
  Future<PlatformAdminResult<PlatformOverviewModel>> overview(
      {required String market, String? from}) async {
    overviewCalls.add('$market from $from');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformHealthModel>> health(
      {required String market, String? from}) async {
    healthCalls.add('$market from $from');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAlertPage>> alerts({
    required String market,
    required int page,
    required int perPage,
    String? severity,
  }) async {
    alertCalls.add('$market p$page x$perPage $severity');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities(
      {required String alertId}) async {
    alertCalls.add('behind $alertId');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs(
      {required int page, required int perPage}) async {
    auditCalls.add('p$page x$perPage');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformOrderPage>> orders({
    required String market,
    required int page,
    required int perPage,
    String? from,
    int? legalEntity,
    PlatformListNarrowing? narrowing,
  }) async {
    // The company is recorded as `for <id>` only when one was asked for, so a
    // call that asks for none reads as it did before the parameter existed and
    // the service's own expectations stay the sentence they were. What a list was
    // narrowed to is recorded in the same way.
    orderCalls.add('$market p$page x$perPage from $from${legalEntity == null ? '' : ' for $legalEntity'}'
        '${_narrowed(narrowing)}');
    return _nothing;
  }

  static String _narrowed(PlatformListNarrowing? narrowing) =>
      narrowing == null ? '' : ' only ${narrowing.condition} #${narrowing.id}';

  @override
  Future<PlatformAdminResult<PlatformReturnPage>> returns({
    required String market,
    required int page,
    required int perPage,
    String? from,
    PlatformListNarrowing? narrowing,
  }) async {
    returnCalls.add(
        '$market p$page x$perPage from $from${_narrowed(narrowing)}');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformProductPage>> products({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) async {
    productCalls.add('$market p$page x$perPage${_narrowed(narrowing)}');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) async {
    inventoryCalls.add('$market p$page x$perPage${_narrowed(narrowing)}');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformSellerPage>> sellers({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) async {
    sellerCalls.add('$market p$page x$perPage${_narrowed(narrowing)}');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market}) async {
    logisticsCalls.add(market);
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market}) async {
    configurationCalls.add(market);
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformReportState>> reports(
      {required String market, String? from}) async {
    reportCalls.add('$market from $from');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    signIns.add('$email/$password/$deviceName');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  }) async {
    secondSteps.add('$challenge/${method.name}/$code');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<int>> endOtherSessions() async {
    endOtherSessionsCalls++;
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore() =>
      throw UnimplementedError();

  @override
  Future<PlatformAdminResult<PlatformAdminProfile>> profile() =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();

  @override
  Future<PlatformAdminResult<PlatformMarketDirectory>> markets() =>
      throw UnimplementedError();

  @override
  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions() =>
      throw UnimplementedError();

  @override
  Future<PlatformAdminResult<int>> endSession(int id) =>
      throw UnimplementedError();

  @override
  Future<PlatformAdminResult<PlatformDeviceList>> devices() async {
    deviceCalls.add('devices');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  }) async {
    // The token is recorded here, and only here: this is the one test that has
    // to see that the service did not touch it on its way through.
    deviceCalls.add('registerDevice ${platform.wire} $pushToken');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<int>> forgetDevice(int id) async {
    deviceCalls.add('forgetDevice $id');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  }) async {
    // The code is recorded here, and only here: this is the one test that has
    // to see that the service did not touch it on its way through.
    stepUpCalls.add('stepUp ${method.wireName} $code');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required String from,
    required String to,
  }) async {
    exportCalls.add('exportOrders $market $from $to');
    return _nothing;
  }

  // The six level-2 functions. Each list records the page size it was asked for,
  // because that size is what the service adds to the call and the server's own
  // ceiling is the only correct value for it; each write records every argument
  // it was handed, because what a write must NOT carry -- a market the server
  // takes from the row itself -- is as much the point as what it must.

  @override
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({
    required String market,
    required int page,
    required int perPage,
  }) async {
    supportCalls.add('$market p$page x$perPage');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  }) async {
    supportCalls.add('assign $issueId to $assigneeId');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({
    required String market,
    required int page,
    required int perPage,
  }) async {
    stockReviewCalls.add('$market p$page x$perPage');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({
    required int productId,
    String? note,
  }) async {
    stockReviewCalls.add('ask $productId note $note');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({
    required String alertId,
    String? note,
  }) async {
    alertAcknowledgements.add('$alertId note $note');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({
    required String market,
    required int page,
    required int perPage,
  }) async {
    marketNoteCalls.add('$market p$page x$perPage');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformMarketNoteModel>> writeMarketNote({
    required String market,
    required String note,
  }) async {
    marketNoteCalls.add('write $market "$note"');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformMarketSettingsPage>> marketSettings({
    required String market,
  }) async {
    marketSettingCalls.add(market);
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformMarketSettingChanged>> writeMarketSetting({
    required String market,
    required String setting,
    required String? value,
  }) async {
    marketSettingCalls.add('write $market $setting = $value');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
    required int perPage,
  }) async {
    sellerTaskCalls.add('$market p$page x$perPage');
    return _nothing;
  }

  @override
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  }) async {
    sellerTaskCalls.add('decide $market #$sellerId $task $decision note $note');
    return _nothing;
  }
}
