import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_level.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';

import 'support/contract.dart';

/// The app's own models, over the answers the backend itself renders.
///
/// Every other test of this directory reads `test/platform_admin/fixtures/`, and
/// 56 of those files say in the index that they were written by hand from
/// `GCC-20-PLATFORM-ADMIN-API.md`. A test over one of those proves that the app
/// parses the document. This one proves that the app parses the SERVER: the
/// files under `contract/` are copied byte for byte out of the backend's
/// `docs/gcc/platform-admin-fixtures/`, which `ContractFixturesTest` renders by
/// asking the running API and compares on every backend run.
///
/// The two halves catch different things, so both stay. A hand-written fixture
/// can hold a shape the server never sends; a rendered one cannot. A rendered
/// one only holds the shapes the backend's own test world produces; a
/// hand-written one can hold the empty market, the throttled answer and the
/// file download that world does not reach.
///
/// What this caught on the day it was written: `GET /markets` answers a company
/// per country, and both the document and the app's `markets_owner.json` said
/// one company for all six. Three weeks of green runs did not notice, because
/// the fixture agreed with the document and the document was wrong.
void main() {
  /// The answers in the directory, each against the model that is the app's
  /// entry point for that endpoint. A read with no entry here is an endpoint
  /// the app cannot parse at all, which is what the census below turns red.
  ///
  /// IN SORTED ORDER, because `contractNames()` sorts the directory and the
  /// assertion below compares the two lists in order: four names of level 2 were
  /// added at the top of this list rather than in their places, and the census
  /// then failed on the ORDER while every file it names was there.
  const List<String> answers = <String>[
    'alert_entities_sa',
    'alerts',
    'audit_logs',
    'configuration_qa',
    'configuration_sa',
    'devices',
    'error_alert_not_found',
    'error_capability_not_allowed',
    'error_invalid_legal_entity',
    'error_invalid_market',
    'error_market_not_allowed',
    'error_one_market_only',
    'error_order_legal_entity_not_recorded',
    'error_order_market_not_recorded',
    'error_step_up_required',
    'error_unauthenticated',
    'figures_all',
    'figures_all_sold',
    'figures_sa',
    'health',
    'inventory_qa',
    'inventory_sa',
    'logistics_qa',
    'logistics_sa',
    'market_notes_qa',
    'market_notes_sa',
    'market_settings_qa',
    'market_settings_sa',
    'markets',
    'me',
    'orders_qa',
    'orders_sa',
    'orders_sa_pending_too_long',
    'overview_all',
    'overview_sa',
    'products_qa',
    'products_sa',
    'reports_qa',
    'reports_sa',
    'returns_qa',
    'returns_sa',
    'seller_task_approvals_qa',
    'seller_task_approvals_sa',
    'sellers_qa',
    'sellers_sa',
    'sessions',
    'stock_reviews_qa',
    'stock_reviews_sa',
    'support_issues_qa',
    'support_issues_sa',
  ];

  group('the directory of rendered answers', () {
    test('holds exactly the answers this test parses', () {
      // A backend that begins answering a new read commits a file here, and
      // this is what then asks for a parse to be written for it rather than
      // letting it sit in the directory unread.
      expect(contractNames(), answers);
    });

    test('is the backend\'s own, not a transcription of the contract', () {
      // Every file is an envelope of a status and a body, which is what
      // `ContractFixturesTest::render()` writes and what no hand-written
      // fixture of this app looks like: those are bodies alone, with the
      // status in `index.json`.
      for (final String name in answers) {
        final Map<String, dynamic> answer = contractAnswer(name);

        expect(answer.keys.toList(), <String>['status', 'body'], reason: name);
        expect(answer['status'], isA<int>(), reason: name);
        expect(answer['body'], isA<Map<String, dynamic>>(), reason: name);
      }
    });
  });

  /// The three files of this route come from the server's own branch for it, which was not merged when they were copied. A
  /// server without the route answers 404, and the page is then what it was.
  group('GET /figures', () {
    test('is read as the orders of every day, of all markets and of each', () {
      final PlatformTrends trends =
          PlatformTrends.fromJson(contractData('figures_all_sold'));

      expect(trends.window.from, '2026-11-11');
      expect(trends.window.days, 7);
      expect(trends.words.period, '11 – 17 November 2026');
      expect(trends.words.marks, hasLength(7));
      expect(trends.words.days.first, 'Wednesday 11 November');
      expect(trends.orders.count, 7);
      expect(trends.orders.change, 600);
      expect(trends.orders.perDay, hasLength(7));
      expect(trends.markets.map((PlatformMarketTrend market) => market.market),
          <String>['SA', 'AE', 'KW', 'QA', 'BH', 'OM']);
      expect(trends.marketOf('AE')?.orders.change, isNull,
          reason: 'nothing was ordered before, so there is nothing to compare');
    });

    test('keeps the currencies of a market apart, in the words of the server',
        () {
      final List<PlatformSalesTrend> sales =
          PlatformTrends.fromJson(contractData('figures_all_sold'))
              .marketOf('SA')!
              .sales;

      expect(sales.map((PlatformSalesTrend sale) => sale.sold),
          <String>['4.500KWD', '439.95SAR']);
      expect(sales.last.average, '219.98SAR');
      expect(sales.last.back, isNull, reason: 'nothing went back');
      expect(sales.last.heights, <int?>[0, 0, 0, 0, 1000, 0, 419]);
    });

    test('names what went back only where something did', () {
      final PlatformMarketTrend kuwait =
          PlatformTrends.fromJson(contractData('figures_all_sold'))
              .marketOf('KW')!;

      expect(kuwait.sales.single.back, '9.250KWD');
    });

    test('has no sales where the orders do not record their currency', () {
      final PlatformTrends trends =
          PlatformTrends.fromJson(contractData('figures_sa'));

      expect(trends.markets.single.sales, isEmpty);
      expect(trends.orders.perDay.last, isNull,
          reason: 'the days of the week that have not come yet');
    });
  });

  group('GET /markets', () {
    test('is read as six markets, each with its own company', () {
      final PlatformMarketDirectory directory =
          PlatformMarketDirectory.fromJson(contractData('markets'));

      expect(directory.scope, PlatformScope.all);
      expect(directory.codes, <String>['SA', 'AE', 'KW', 'QA', 'BH', 'OM']);
      expect(
        directory.generatedAt,
        DateTime.parse('2026-11-17T06:00:00Z'),
      );
    });

    test('names a different company under each market', () {
      // The defect this file exists for. One name under six markets would say
      // one company sells in six countries, which is the opposite of the plan,
      // and is what the app's own hand-written fixture said until today.
      final PlatformMarketDirectory directory =
          PlatformMarketDirectory.fromJson(contractData('markets'));

      final Set<String?> companies = directory.markets
          .map((PlatformMarketModel market) => market.legalEntity)
          .toSet();

      expect(companies, hasLength(directory.markets.length));
      expect(
        directory.marketOf('SA')?.legalEntity,
        'Lavkoo Arabia Trading Co.',
      );
      expect(directory.marketOf('QA')?.legalEntity, 'Lavkoo Qatar W.L.L.');
    });

    test('reads a trade name only where the company has one', () {
      // Kuwait's company trades under its registered name, so the member is
      // null there and a name at every market would be the wrong reading.
      final PlatformMarketDirectory directory =
          PlatformMarketDirectory.fromJson(contractData('markets'));

      expect(directory.marketOf('SA')?.legalEntityTradeName, 'Lavkoo');
      expect(directory.marketOf('QA')?.legalEntityTradeName, 'Lavkoo Qatar');
      expect(directory.marketOf('KW')?.legalEntityTradeName, isNull);
    });

    test('reads Saudi as the one market whose legal documents are in', () {
      final PlatformMarketDirectory directory =
          PlatformMarketDirectory.fromJson(contractData('markets'));

      expect(directory.marketOf('SA')?.active, isTrue);
      expect(directory.marketOf('SA')?.legalReady, isTrue);
      expect(directory.marketOf('SA')?.currency, 'SAR');
      expect(directory.marketOf('AE')?.active, isFalse);
      expect(directory.marketOf('AE')?.legalReady, isFalse);
    });
  });

  group('GET /me', () {
    test('is read as the owner, with every capability', () {
      final PlatformAdminProfile profile =
          PlatformAdminProfile.fromJson(contractData('me'));

      expect(profile.adminId, 4);
      expect(profile.name, 'The platform owner');
      // TWO since 2026-12-20, and the change is the point rather than an
      // adjustment: the backend renders these answers for an operator of the
      // DAILY OPERATIONS class, because its reads are no longer all of one
      // class and a monitor is refused the newest of them with a 403 of its own.
      expect(profile.level, 2);
      expect(profile.isAtLeast(PlatformAdminLevel.dailyOperations), isTrue);
      expect(profile.scope, PlatformScope.all);
      expect(profile.markets, <String>['SA', 'AE', 'KW', 'QA', 'BH', 'OM']);
      expect(profile.tokenExpiresAt, isNotNull);
    });

    test('is read as a session that has not enrolled a second factor', () {
      // The backend's test world runs with the factor switched off, which is
      // the one-step sign-in of a staging server. The app has to read that as
      // not enrolled rather than as enrolled and unverified.
      final PlatformAdminProfile profile =
          PlatformAdminProfile.fromJson(contractData('me'));

      // `isFalse` matches `false` and not null, so each of these asks both
      // that the member came and that it says what it says.
      expect(profile.mfa?.enrolled, isFalse);
      expect(profile.mfa?.verified, isFalse);
    });
  });

  group('GET /overview', () {
    test('of every market is read as six market rows', () {
      final PlatformOverviewModel overview =
          PlatformOverviewModel.fromJson(contractData('overview_all'));

      expect(overview.scope, PlatformScope.all);
      expect(overview.market, 'all');
      expect(overview.markets, hasLength(6));
      expect(overview.unattributed, isNotNull);
    });

    test('of one market is read as that market alone', () {
      final PlatformOverviewModel overview =
          PlatformOverviewModel.fromJson(contractData('overview_sa'));

      expect(overview.market, 'SA');
      expect(overview.markets, hasLength(1));
    });
  });

  group('GET /health', () {
    test('is read as a reading per market', () {
      final PlatformMarketHealth? saudi =
          PlatformHealthModel.fromJson(contractData('health')).marketOf('SA');

      expect(
        PlatformHealthModel.fromJson(contractData('health')).markets,
        hasLength(6),
      );
      expect(saudi, isNotNull);
      expect(saudi!.market, 'SA');
    });

    test(
        'counts the webhook events that came to nothing, and says what each count is',
        () {
      final PlatformHealthModel health =
          PlatformHealthModel.fromJson(contractData('health'));

      expect(health.marketOf('SA')!.webhooks, isNotNull);
      expect(health.marketOf('SA')!.webhooks!.failedEvents, 0);
      for (final String figure in <String>[
        'failed_events',
        'failed_carrier_events',
        'failed_payment_events',
        'failed_shop_deliveries',
      ]) {
        expect(health.means['integrations.webhooks.$figure'], isNotEmpty,
            reason: figure);
      }
    });
  });

  group('the pages', () {
    test('GET /alerts is read as its rows and what it says about itself', () {
      final PlatformAlertPage page = PlatformAlertPage.fromJson(
        contractRows('alerts'),
        contractMeta('alerts'),
      );

      expect(page.alerts, hasLength(2));
      expect(page.total, 2);
      expect(page.page, 1);
      expect(page.hasMore, isFalse);
      expect(page.scope, PlatformScope.all);
    });

    test(
        'GET /alerts says how many each alert counted and which list holds them',
        () {
      final PlatformAlertPage page = PlatformAlertPage.fromJson(
        contractRows('alerts'),
        contractMeta('alerts'),
      );

      for (final PlatformAlertModel alert in page.alerts) {
        final PlatformAlertWay way = alert.leadsTo.single;

        expect(alert.count, 1, reason: alert.market);
        expect(way.kind, 'order', reason: alert.market);
        expect(way.link!.place, PlatformAlertPlace.orders,
            reason: alert.market);
        expect(way.link!.market, alert.market);
        expect(way.link!.narrowing, (condition: 'pending_too_long', id: null),
            reason: alert.market);
        expect(alert.link!.place, PlatformAlertPlace.market,
            reason: 'an older build opens the market from the same answer');
      }
    });

    test(
        'GET /alerts/{id} names the order behind an alert, and its list under the condition holds that one and no other',
        () {
      final PlatformAlertPage alerts = PlatformAlertPage.fromJson(
        contractRows('alerts'),
        contractMeta('alerts'),
      );
      final PlatformAlertEntities behind = PlatformAlertEntities.fromJson(
        contractData('alert_entities_sa'),
        contractMeta('alert_entities_sa'),
      );
      final PlatformOrderPage list = PlatformOrderPage.fromJson(
        contractData('orders_sa_pending_too_long'),
        contractMeta('orders_sa_pending_too_long'),
      );

      expect(
          behind.alertId,
          alerts.alerts
              .firstWhere((PlatformAlertModel alert) => alert.market == 'SA')
              .id);
      expect(behind.market, 'SA');
      expect(<int>[behind.count, behind.total], <int>[1, 1]);
      expect(behind.withheld, isEmpty);
      expect(behind.onlyOneOf(PlatformAlertPlace.orders)!.narrowing,
          (condition: 'pending_too_long', id: behind.entities.single.id));
      expect(list.orders.map((PlatformOrderModel order) => order.id),
          <int?>[behind.entities.single.id]);
    });

    test(
        'an acknowledged alert is STILL in the list, and carries who saw it (L2-3)',
        () {
      // The server's own answer holds both shapes on purpose: the Saudi alert was
      // acknowledged and the Kuwaiti one was not. A reader written from one example
      // gets the other wrong, and `acknowledged` is a member that is sometimes an
      // object and sometimes null.
      final PlatformAlertPage page = PlatformAlertPage.fromJson(
        contractRows('alerts'),
        contractMeta('alerts'),
      );
      final PlatformAlertModel saudi =
          page.alerts.firstWhere((PlatformAlertModel a) => a.market == 'SA');
      final PlatformAlertModel kuwait =
          page.alerts.firstWhere((PlatformAlertModel a) => a.market == 'KW');

      expect(saudi.acknowledged, isNotNull);
      expect(saudi.acknowledged!.by, 4);
      expect(saudi.acknowledged!.note, 'Chased the courier, waiting on them');
      expect(saudi.acknowledged!.at, isNotNull);
      expect(saudi.severity, 'info',
          reason: 'acknowledging silences nothing and changes no severity');
      expect(kuwait.acknowledged, isNull,
          reason: 'acknowledging one condition acknowledges no other');
    });

    test('GET /audit-logs is read as its lines', () {
      final PlatformAuditPage page = PlatformAuditPage.fromJson(
        contractRows('audit_logs'),
        contractMeta('audit_logs'),
      );

      expect(page.lines, hasLength(6));
      expect(page.page, 1);
      expect(page.hasMore, isFalse);
    });

    test('GET /orders is read as the market\'s orders', () {
      final PlatformOrderPage saudi = PlatformOrderPage.fromJson(
        contractData('orders_sa'),
        contractMeta('orders_sa'),
      );

      expect(saudi.market, 'SA');
      expect(saudi.orders, hasLength(5));
      expect(saudi.perPage, 25);
      expect(saudi.hasMore, isFalse);
    });

    test('GET /orders says whether orders record the company that sold them',
        () {
      // The backend's test world has not run the company migration, so every
      // row answers null and `recorded` is false. Those are the two halves a
      // screen reads: it does not offer the division at all here, and a null
      // on a row is the absence of the fact and not "the platform sold it".
      final PlatformOrderPage saudi = PlatformOrderPage.fromJson(
        contractData('orders_sa'),
        contractMeta('orders_sa'),
      );

      expect(saudi.legalEntity, isNotNull);
      expect(saudi.legalEntity?.recorded, isFalse);
      expect(saudi.legalEntity?.id, isNull);
      expect(saudi.legalEntity?.name, isNull);
      expect(
        saudi.orders
            .map((PlatformOrderModel order) => order.legalEntityId)
            .toSet(),
        <int?>{null},
      );
    });

    test('GET /orders of an empty market says the same about companies', () {
      // The installation is what `recorded` is about, not the page: a market
      // with no orders at all answers it the same way, so a screen cannot read
      // "no rows" as "no company column".
      final PlatformOrderPage qatar = PlatformOrderPage.fromJson(
        contractData('orders_qa'),
        contractMeta('orders_qa'),
      );

      expect(qatar.orders, isEmpty);
      expect(qatar.legalEntity?.recorded, isFalse);
    });

    test('GET /returns is read as the market\'s returns', () {
      final PlatformReturnPage saudi = PlatformReturnPage.fromJson(
        contractData('returns_sa'),
        contractMeta('returns_sa'),
      );

      expect(saudi.market, 'SA');
      expect(saudi.returns, hasLength(2));
      expect(saudi.window, isNotNull);
    });

    test('GET /products is read as the market\'s products', () {
      final PlatformProductPage saudi = PlatformProductPage.fromJson(
        contractData('products_sa'),
        contractMeta('products_sa'),
      );

      expect(saudi.market, 'SA');
      expect(saudi.products, hasLength(6));
    });

    test('GET /inventory is read as the market\'s stock', () {
      final PlatformInventoryPage saudi = PlatformInventoryPage.fromJson(
        contractData('inventory_sa'),
        contractMeta('inventory_sa'),
      );

      expect(saudi.market, 'SA');
      expect(saudi.page, 1);
    });

    test('GET /sellers is read as the market\'s sellers', () {
      final PlatformSellerPage saudi = PlatformSellerPage.fromJson(
        contractData('sellers_sa'),
        contractMeta('sellers_sa'),
      );

      expect(saudi.market, 'SA');
      expect(saudi.sellers, hasLength(1));
    });

    test('of a market with nothing in it are read as empty, not as absent', () {
      // Qatar is seeded with no rows at all. An answer of none is not an
      // answer of unknown, and a page that read it as unknown would draw the
      // screen's own "no figures" state over a market that really has none.
      expect(
        PlatformOrderPage.fromJson(
          contractData('orders_qa'),
          contractMeta('orders_qa'),
        ).orders,
        isEmpty,
      );
      expect(
        PlatformReturnPage.fromJson(
          contractData('returns_qa'),
          contractMeta('returns_qa'),
        ).returns,
        isEmpty,
      );
      expect(
        PlatformProductPage.fromJson(
          contractData('products_qa'),
          contractMeta('products_qa'),
        ).products,
        isEmpty,
      );
      expect(
        PlatformSellerPage.fromJson(
          contractData('sellers_qa'),
          contractMeta('sellers_qa'),
        ).sellers,
        isEmpty,
      );
      expect(
        PlatformInventoryPage.fromJson(
          contractData('inventory_qa'),
          contractMeta('inventory_qa'),
        ).rows,
        isEmpty,
      );
    });
  });

  group('the states', () {
    test('GET /logistics is read as the market\'s delivery', () {
      final PlatformLogisticsState state =
          PlatformLogisticsState.fromJson(contractData('logistics_sa'));

      expect(state.market, 'SA');
      expect(state.generatedAt, isNotNull);
    });

    test('GET /configuration is read as the market\'s settings', () {
      final PlatformConfigurationState state =
          PlatformConfigurationState.fromJson(contractData('configuration_sa'));

      expect(state.market, 'SA');
      expect(state.generatedAt, isNotNull);
    });

    test('GET /devices is read as the phones of this session', () {
      final PlatformDeviceList devices =
          PlatformDeviceList.fromJson(contractData('devices'));

      expect(devices.devices, isEmpty);
      expect(devices.generatedAt, isNotNull);
    });

    test('GET /sessions is read as the sessions themselves', () {
      final List<PlatformSessionModel> sessions =
          contractRows('sessions').map(PlatformSessionModel.fromJson).toList();

      expect(sessions, hasLength(1));
      expect(sessions.single.deviceName, 'Test phone');
      expect(sessions.single.isCurrent, isTrue);
    });
  });

  group('GET /reports', () {
    test('carries the selling company of the market, as an object', () {
      // `/markets` sends the company as three flat members and `/reports`
      // sends it as an object. Both are the contract, and reading either shape
      // in place of the other gives a report with no company on it at all.
      final PlatformReportState report =
          PlatformReportState.fromJson(contractData('reports_sa'));

      expect(report.market, 'SA');
      expect(report.legalEntity?.name, 'Lavkoo Arabia Trading Co.');
      expect(report.legalEntityReason, isNull);
      expect(report.orders.total, 5);
    });

    test('of an empty market still names that market\'s own company', () {
      final PlatformReportState report =
          PlatformReportState.fromJson(contractData('reports_qa'));

      expect(report.market, 'QA');
      expect(report.legalEntity?.name, 'Lavkoo Qatar W.L.L.');
      expect(report.legalEntity?.tradeName, 'Lavkoo Qatar');
      expect(report.orders.total, 0);
    });

    test(
        'says nothing of the orders of a marketplace where it could not say what a market took',
        () {
      final PlatformReportState report =
          PlatformReportState.fromJson(contractData('reports_sa'));

      expect(report.payments.rows, isNull);
      expect(report.payments.reason, isNotNull);
      expect(report.marketplaceOrdersCounted, isNull);
    });

    test('reads money the server will not total as a reason, not a zero', () {
      // The seeded world records no currency against its sales, so the server
      // sends a reason in place of the figures. A zero here would be a report
      // saying nothing was sold.
      final PlatformReportState report =
          PlatformReportState.fromJson(contractData('reports_sa'));

      expect(report.sales.byCurrency, isNull);
      expect(report.sales.reason, isNotNull);
    });
  });

  group('the refusals', () {
    test('are each read as the kind the app acts on', () {
      const Map<String, PlatformAdminFailureKind> expected =
          <String, PlatformAdminFailureKind>{
        'error_unauthenticated': PlatformAdminFailureKind.unauthenticated,
        'error_invalid_market': PlatformAdminFailureKind.invalidRequest,
        'error_one_market_only': PlatformAdminFailureKind.invalidRequest,
        'error_market_not_allowed': PlatformAdminFailureKind.marketNotAllowed,
        'error_capability_not_allowed':
            PlatformAdminFailureKind.capabilityNotAllowed,
        'error_alert_not_found': PlatformAdminFailureKind.alertNotFound,
        'error_step_up_required': PlatformAdminFailureKind.stepUpRequired,
        'error_order_market_not_recorded':
            PlatformAdminFailureKind.orderMarketNotRecorded,
        // The second 409, and a different fact: a platform can record the
        // market an order was sold in and not the company that sold it. Both
        // are 409s with a code, so reading one as the other would be a sentence
        // about markets in front of a refusal about companies.
        'error_order_legal_entity_not_recorded':
            PlatformAdminFailureKind.orderLegalEntityNotRecorded,
        'error_invalid_legal_entity': PlatformAdminFailureKind.invalidRequest,
      };

      for (final MapEntry<String, PlatformAdminFailureKind> entry
          in expected.entries) {
        final PlatformAdminFailure failure = PlatformAdminFailure.fromResponse(
          statusCode: contractStatus(entry.key),
          body: contractBody(entry.key),
        );

        expect(failure.kind, entry.value, reason: entry.key);
      }
    });

    test('are not read as a server error by falling through the switch', () {
      // Every one of them has a branch of its own. `server` is what an answer
      // the app has not been taught becomes, so finding it here would mean a
      // refusal arrived under a status or code the switch does not name --
      // which is exactly how the step-up refusal read until today, when the
      // backend rendered a 409 under its name.
      for (final String name in contractNames()) {
        if (!name.startsWith('error_')) continue;

        final PlatformAdminFailure failure = PlatformAdminFailure.fromResponse(
          statusCode: contractStatus(name),
          body: contractBody(name),
        );

        expect(failure.kind, isNot(PlatformAdminFailureKind.server),
            reason: name);
        expect(failure.statusCode, contractStatus(name), reason: name);
      }
    });

    test('carry the capability the account was refused for', () {
      final PlatformAdminFailure failure = PlatformAdminFailure.fromResponse(
        statusCode: contractStatus('error_capability_not_allowed'),
        body: contractBody('error_capability_not_allowed'),
      );

      // The app keeps the capability as its own enum and not as the server's
      // word, so that a screen asks `is it this one` and never spells it.
      expect(failure.capability, PlatformCapability.markets);
    });
  });

  group('GET /support-issues', () {
    test('is read as one market\'s issues, with the count of what is waiting',
        () {
      final PlatformSupportIssuePage page = PlatformSupportIssuePage.fromJson(
        contractRows('support_issues_sa'),
        contractMeta('support_issues_sa'),
      );

      expect(page.market, 'SA');
      expect(page.total, 1);
      expect(page.hasMore, isFalse);
      expect(page.issues, hasLength(1));
      expect(page.issues.single.id, 1);
      expect(page.issues.single.subject, 'Parcel has not arrived');
      expect(page.issues.single.type, 'delivery');
      expect(page.issues.single.priority, 'medium');
      expect(page.issues.single.status, 'pending');
      expect(page.issues.single.isAssigned, isFalse);
    });

    test('holds no customer and nothing a customer wrote', () {
      // The server's own answer is the proof: the issue it renders was raised with
      // a customer and a message, and neither member is in the body at all -- so
      // there is nothing here for the app to leave out by mistake.
      final Map<String, dynamic> row = contractRows('support_issues_sa').single;

      expect(row.keys, isNot(contains('customer_id')));
      expect(row.keys, isNot(contains('description')));
      expect(row.keys, isNot(contains('reply')));
      expect(row.keys, isNot(contains('attachment')));
    });

    test('is read as an empty page for a market that holds none', () {
      final PlatformSupportIssuePage page = PlatformSupportIssuePage.fromJson(
        contractRows('support_issues_qa'),
        contractMeta('support_issues_qa'),
      );

      expect(page.market, 'QA');
      expect(page.issues, isEmpty);
      expect(page.total, 0);
      expect(page.hasMore, isFalse);
    });
  });

  group('GET /market-settings', () {
    test(
        'is read as the three settings, with the server\'s own sentence and limit for each',
        () {
      final PlatformMarketSettingsPage page =
          PlatformMarketSettingsPage.fromJson(
        contractRows('market_settings_sa'),
        contractMeta('market_settings_sa'),
      );

      expect(page.market, 'SA');
      expect(page.settingsInScope, <String>[
        'support_telephone',
        'delivery_window',
        'order_note_template'
      ]);
      expect(
          page.settings
              .map((PlatformMarketSettingModel one) => one.setting)
              .toList(),
          page.settingsInScope);

      for (final PlatformMarketSettingModel setting in page.settings) {
        expect(setting.means, isNotEmpty,
            reason:
                'the app shows the server\'s sentence, so it must have one');
        expect(setting.limit, greaterThan(0));
      }
    });

    test('a setting that was set and two that never were are told apart (L2-5)',
        () {
      final PlatformMarketSettingsPage page =
          PlatformMarketSettingsPage.fromJson(
        contractRows('market_settings_sa'),
        contractMeta('market_settings_sa'),
      );
      final PlatformMarketSettingModel telephone = page.settings.firstWhere(
          (PlatformMarketSettingModel one) =>
              one.setting == 'support_telephone');
      final PlatformMarketSettingModel window = page.settings.firstWhere(
          (PlatformMarketSettingModel one) => one.setting == 'delivery_window');

      expect(telephone.set, isTrue);
      expect(telephone.value, '+966 11 800 1000');
      expect(telephone.changedBy, 4);
      expect(telephone.cleared, isFalse);

      expect(window.set, isFalse,
          reason:
              'nobody has set it, which is not the same as having cleared it');
      expect(window.value, isNull);
      expect(window.changedAt, isNull);
      expect(window.cleared, isFalse);
    });

    test(
        'the scope the screen may NOT change comes from the server, with a reason each',
        () {
      final PlatformMarketSettingsPage page =
          PlatformMarketSettingsPage.fromJson(
        contractRows('market_settings_sa'),
        contractMeta('market_settings_sa'),
      );

      expect(page.notInScope.keys, contains('currency'));
      expect(page.notInScope.keys, contains('active'));
      expect(page.notInScope.keys, contains('tax'));
      for (final String why in page.notInScope.values) {
        expect(why, isNotEmpty,
            reason:
                'a thing out of scope must say why, or the screen cannot explain itself');
      }
    });

    test('a market nobody has configured still answers all three, never set',
        () {
      final PlatformMarketSettingsPage page =
          PlatformMarketSettingsPage.fromJson(
        contractRows('market_settings_qa'),
        contractMeta('market_settings_qa'),
      );

      expect(page.market, 'QA');
      expect(page.settings, hasLength(3));
      expect(page.settings.every((PlatformMarketSettingModel one) => !one.set),
          isTrue);
    });
  });

  group('GET /seller-task-approvals', () {
    test('is read as the WHOLE log of one market, newest first', () {
      final PlatformSellerTaskApprovalPage page =
          PlatformSellerTaskApprovalPage.fromJson(
        contractRows('seller_task_approvals_sa'),
        contractMeta('seller_task_approvals_sa'),
      );

      expect(page.market, 'SA');
      expect(page.total, 1);
      expect(page.approvals.single.sellerId, 10);
      expect(page.approvals.single.task, 'payouts.request');
      expect(page.approvals.single.decision, 'approved');
      expect(page.approvals.single.isApproved, isTrue);
      expect(page.approvals.single.decidedBy, 4);
      expect(page.approvals.single.decidedAt, isNotNull);
      expect(page.approvals.single.note,
          'Their finance lead has been with the shop two years');
      expect(page.approvals.single.means, isNotEmpty,
          reason: 'the row carries the server\'s own sentence about the task');
    });

    test(
        'the three tasks and the two decisions are the server\'s, not the app\'s',
        () {
      final PlatformSellerTaskApprovalPage page =
          PlatformSellerTaskApprovalPage.fromJson(
        contractRows('seller_task_approvals_sa'),
        contractMeta('seller_task_approvals_sa'),
      );

      expect(page.tasksInScope.keys.toList(),
          <String>['payouts.request', 'promotions.manage', 'staff.manage']);
      expect(page.decisions, <String>[
        PlatformSellerTaskDecision.approved,
        PlatformSellerTaskDecision.withheld
      ]);
      for (final String means in page.tasksInScope.values) {
        expect(means, isNotEmpty,
            reason: 'a task the screen offers must say what it is');
      }
    });

    test(
        'what this action may NOT decide about comes from the server, with a reason each',
        () {
      final PlatformSellerTaskApprovalPage page =
          PlatformSellerTaskApprovalPage.fromJson(
        contractRows('seller_task_approvals_sa'),
        contractMeta('seller_task_approvals_sa'),
      );

      expect(page.notInScope.keys, contains('products.manage'));
      expect(page.notInScope.keys, contains('orders.manage'));
      expect(page.notInScope.keys, contains('shop_settings.manage'));
      for (final String why in page.notInScope.values) {
        expect(why, isNotEmpty,
            reason:
                'a task out of scope must say why, or the screen cannot explain itself');
      }
    });

    test(
        'the server says the enforcement is OFF, and the screen has to be able to say so',
        () {
      // The platform ships with `gcc.seller.task_approvals` off: a decision is
      // recorded and read by nothing, so a shop's team is held to exactly what
      // its owner granted. A screen that could not read this would promise
      // something the platform does not do.
      for (final String name in <String>[
        'seller_task_approvals_sa',
        'seller_task_approvals_qa'
      ]) {
        final PlatformSellerTaskApprovalPage page =
            PlatformSellerTaskApprovalPage.fromJson(
          contractRows(name),
          contractMeta(name),
        );

        expect(page.enforced, isFalse, reason: name);
      }
    });

    test('a market with no decision is an empty log and not a failure', () {
      final PlatformSellerTaskApprovalPage page =
          PlatformSellerTaskApprovalPage.fromJson(
        contractRows('seller_task_approvals_qa'),
        contractMeta('seller_task_approvals_qa'),
      );

      expect(page.market, 'QA');
      expect(page.approvals, isEmpty);
      expect(page.total, 0);
      expect(page.hasMore, isFalse);
      expect(page.tasksInScope, hasLength(3),
          reason: 'the scope is the same whether or not anybody has decided');
    });
  });

  group('GET /market-notes', () {
    test('is read as one market\'s log, newest first', () {
      final PlatformMarketNotePage page = PlatformMarketNotePage.fromJson(
        contractRows('market_notes_sa'),
        contractMeta('market_notes_sa'),
      );

      expect(page.market, 'SA');
      expect(page.total, 1);
      expect(page.notes.single.writtenBy, 4);
      expect(page.notes.single.writtenAt, isNotNull);
      expect(page.notes.single.note,
          'Courier late this week; chased them on Tuesday and again on Thursday');
    });

    test('a market with no notes is an empty log and not a failure', () {
      final PlatformMarketNotePage page = PlatformMarketNotePage.fromJson(
        contractRows('market_notes_qa'),
        contractMeta('market_notes_qa'),
      );

      expect(page.market, 'QA');
      expect(page.notes, isEmpty);
      expect(page.total, 0);
    });
  });

  group('GET /stock-reviews', () {
    test(
        'is read as one market\'s asks, with the note and whether each still stands',
        () {
      final PlatformStockReviewPage page = PlatformStockReviewPage.fromJson(
        contractRows('stock_reviews_sa'),
        contractMeta('stock_reviews_sa'),
      );

      expect(page.market, 'SA');
      expect(page.total, 1);
      expect(page.reviews.single.productId, 1);
      expect(page.reviews.single.sellerId, 10);
      expect(page.reviews.single.market, 'SA');
      expect(
          page.reviews.single.note, 'Two customers say this is out of stock');
      expect(page.reviews.single.open, isTrue);
      expect(page.reviews.single.closedAt, isNull);
    });

    test('holds no stock figure at all', () {
      // The server's own answer is the proof that this action reports a REQUEST and
      // not a shelf: there is no quantity in the body for a screen to show.
      final Map<String, dynamic> row = contractRows('stock_reviews_sa').single;

      expect(row.keys, isNot(contains('current_stock')));
      expect(row.keys, isNot(contains('quantity')));
      expect(row.keys, isNot(contains('stock')));
    });

    test('is read as an empty page for a market that holds none', () {
      final PlatformStockReviewPage page = PlatformStockReviewPage.fromJson(
        contractRows('stock_reviews_qa'),
        contractMeta('stock_reviews_qa'),
      );

      expect(page.market, 'QA');
      expect(page.reviews, isEmpty);
      expect(page.total, 0);
    });
  });
}
