import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_signpost_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_products_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sellers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_export_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_alert_tile.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// What an alert opens: the one order, product or shop behind it, the list of the
/// several it counted, or its market where the grant includes neither.
///
/// The answers are written as `GET /alerts` and `GET /alerts/{id}` of
/// `docs/gcc/GCC-20-PLATFORM-ADMIN-API.md` word them, of the backend. Its own
/// renderings of both are parsed in `platform_admin_contract_answers_test`.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  setUp(() {
    service = FakePlatformAdminService();
    controller =
        PlatformAdminController(platformAdminServiceInterface: service);
  });

  const List<String> everyList = <String>[
    'overview',
    'markets',
    'alerts',
    'orders',
    'returns',
    'products',
    'inventory',
    'sellers',
  ];

  PlatformAdminProfile operatorWith(
    List<String> capabilities, {
    List<String> markets = const <String>['SA', 'AE', 'KW', 'QA', 'BH', 'OM'],
  }) =>
      PlatformAdminProfile.fromJson(<String, dynamic>{
        ...fixtureData('me_owner'),
        'markets': markets,
        'capabilities': capabilities,
      });

  Future<void> signIn({
    List<String> capabilities = everyList,
    List<String> markets = const <String>['SA', 'AE', 'KW', 'QA', 'BH', 'OM'],
  }) async {
    final PlatformAdminProfile operator =
        operatorWith(capabilities, markets: markets);
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(operator);
    service.onProfile =
        () async => PlatformAdminResult<PlatformAdminProfile>.success(operator);
    await controller.restoreSession();
    service.calls.clear();
  }

  const String oversoldProducts = 'products?market=KW&condition=oversold';

  /// One row of `GET /alerts`. Without [leadsTo] it is a row of a server that says
  /// no more of an alert than its market.
  Map<String, dynamic> row({
    String code = 'stock_oversold',
    String market = 'KW',
    int count = 1,
    Map<String, String>? leadsTo = const <String, String>{
      'product': oversoldProducts,
    },
  }) =>
      <String, dynamic>{
        'id': 'b7d0c2f1a4e85936',
        'severity': 'critical',
        'market': market,
        'code': code,
        'message': '$count of them.',
        'deep_link': 'markets/$market',
        'generated_at': '2026-11-17T09:00:00Z',
        if (leadsTo != null) ...<String, dynamic>{
          'count': count,
          'leads_to': <Map<String, dynamic>>[
            for (final MapEntry<String, String> way in leadsTo.entries)
              <String, dynamic>{'kind': way.key, 'link': way.value},
          ],
        },
      };

  PlatformAlertModel alert({
    String code = 'stock_oversold',
    String market = 'KW',
    int count = 1,
    Map<String, String>? leadsTo = const <String, String>{
      'product': oversoldProducts,
    },
  }) =>
      PlatformAlertModel.fromJson(
          row(code: code, market: market, count: count, leadsTo: leadsTo));

  Map<String, dynamic> entity(String kind, int? id, String link) =>
      <String, dynamic>{
        'kind': kind,
        'id': id,
        'market': 'KW',
        'link': id == null ? link : '$link&id=$id',
      };

  /// Answers what is behind an alert with these things.
  void answerWith(
    List<Map<String, dynamic>> entities, {
    bool hasMore = false,
    List<String> withheld = const <String>[],
  }) {
    service.onAlertEntities = (String alertId) async =>
        PlatformAdminResult<PlatformAlertEntities>.success(
            PlatformAlertEntities.fromJson(
          <String, dynamic>{
            'alert_id': alertId,
            'alert_code': 'stock_oversold',
            'market': 'KW',
            'severity': 'critical',
            'count': entities.length,
            'entities': entities,
            'generated_at': '2026-11-17T09:00:00Z',
          },
          <String, dynamic>{
            'page': 1,
            'per_page': 25,
            'total': entities.length + (hasMore ? 25 : 0),
            'has_more': hasMore,
            'withheld': withheld,
          },
        ));
  }

  /// What the server answers for an alert that no longer stands.
  PlatformAdminFailure alertIsOver() => PlatformAdminFailure.fromResponse(
        statusCode: 404,
        body: <String, dynamic>{
          'errors': <Map<String, dynamic>>[
            <String, dynamic>{
              'code': 'alert_not_found',
              'message': 'No such alert.'
            },
          ],
        },
      );

  /// A link as it is compared here: the screen, the market, and what it shows of it.
  String wayTo(PlatformDeepLink link) => <Object?>[
        link.place.name,
        link.market,
        link.narrowing.condition,
        link.narrowing.id,
      ].join(' ');

  Future<List<String>> waysFrom(PlatformAlertModel alert) async =>
      (await controller.waysFrom(alert)).map(wayTo).toList();

  group('a link of an alert', () {
    test('is read whole: the list, the market, the condition and the one id',
        () {
      expect(
          wayTo(PlatformDeepLink.parse('markets/KW')!), 'market KW null null');
      expect(wayTo(PlatformDeepLink.parse(oversoldProducts)!),
          'products KW oversold null');
      expect(wayTo(PlatformDeepLink.parse('$oversoldProducts&id=7')!),
          'products KW oversold 7');
      expect(
          wayTo(PlatformDeepLink.parse(
              'orders?market=sa&condition=pending_too_long')!),
          'orders SA pending_too_long null');
      expect(<PlatformAlertPlace?>[
        for (final String list in <String>[
          'orders',
          'returns',
          'products',
          'inventory',
          'sellers'
        ])
          PlatformDeepLink.parse('$list?market=KW&condition=later')?.place,
      ], <PlatformAlertPlace>[
        PlatformAlertPlace.orders,
        PlatformAlertPlace.returns,
        PlatformAlertPlace.products,
        PlatformAlertPlace.inventory,
        PlatformAlertPlace.sellers,
      ], reason: 'and a condition of a later server is kept as it came');
    });

    test('is no link at all when a part of it cannot be read', () {
      for (final String link in <String>[
        '',
        'products',
        'products?',
        'products?condition=oversold',
        'products?market=KWT&condition=oversold',
        'products?market=KW&market=SA&condition=oversold',
        'products?market=KW&condition=oversold&id=0',
        'products?market=KW&condition=oversold&id=-7',
        'products?market=KW&condition=oversold&id=seven',
        'products?market=KW&condition=oversold&page=2',
        'products?market=KW&condition=Over%20sold',
        'health?market=KW&condition=oversold',
        'https://example.test/products?market=KW&condition=oversold',
        'products/7?market=KW',
      ]) {
        expect(PlatformDeepLink.parse(link), isNull, reason: link);
      }
    });
  });

  group('an alert opens', () {
    test('the one thing behind it, by itself', () async {
      await signIn();
      answerWith(
          <Map<String, dynamic>>[entity('product', 7, oversoldProducts)]);

      expect(await waysFrom(alert()), <String>['products KW oversold 7']);
      expect(service.calls, <String>['alertEntities b7d0c2f1a4e85936']);
    });

    test('the list of the several it counted, and not one of them', () async {
      await signIn();
      answerWith(<Map<String, dynamic>>[
        entity('product', 7, oversoldProducts),
        entity('product', 9, oversoldProducts),
      ]);

      expect(await waysFrom(alert(count: 2)),
          <String>['products KW oversold null']);
    });

    test('the list too when more follow the one on the first page', () async {
      await signIn();
      answerWith(<Map<String, dynamic>>[entity('product', 7, oversoldProducts)],
          hasMore: true);

      expect(await waysFrom(alert(count: 26)),
          <String>['products KW oversold null']);
    });

    test('its market, and asks for nothing, when the grant leaves out the list',
        () async {
      await signIn(capabilities: <String>['overview', 'alerts', 'orders']);

      expect(controller.opensItsMarket(alert()), isTrue);
      expect(await waysFrom(alert()), <String>['market KW null null']);
      expect(service.calls, isEmpty);
    });

    test('its market, and asks for nothing, when it is about the market itself',
        () async {
      await signIn();

      expect(
          await waysFrom(alert(
              code: 'legal_not_ready',
              leadsTo: <String, String>{'market': 'markets/KW'})),
          <String>['market KW null null']);
      expect(service.calls, isEmpty);
    });

    test('its market, as before, for a server that names no kind', () async {
      await signIn();
      final PlatformAlertModel older = alert(leadsTo: null);

      expect(older.leadsTo, isEmpty);
      expect(older.count, isNull);
      expect(await waysFrom(older), <String>['market KW null null']);
      expect(service.calls, isEmpty);
    });

    test('its market when the only way it names is one the app cannot read',
        () async {
      await signIn();

      expect(
          await waysFrom(alert(leadsTo: <String, String>{
            'parcel': 'parcels?market=KW&condition=lost'
          })),
          <String>['market KW null null']);
      expect(service.calls, isEmpty);
    });

    test(
        'one way for every kind of thing it counted, and the market among them',
        () async {
      await signIn();
      const String orders = 'orders?market=KW&condition=webhook_failed';
      const String sellers = 'sellers?market=KW&condition=webhook_failed';
      answerWith(<Map<String, dynamic>>[
        entity('order', 5, orders),
        entity('order', 6, orders),
        entity('seller', 10, sellers),
        entity('market', null, 'markets/KW'),
      ]);

      expect(
          await waysFrom(alert(
              code: 'webhooks_failing',
              count: 9,
              leadsTo: <String, String>{
                'order': orders,
                'seller': sellers,
                'market': 'markets/KW',
              })),
          <String>[
            'orders KW webhook_failed null',
            'sellers KW webhook_failed 10',
            'market KW null null',
          ]);
    });

    test('no list the server held back', () async {
      await signIn();
      const String orders = 'orders?market=KW&condition=webhook_failed';
      const String sellers = 'sellers?market=KW&condition=webhook_failed';
      answerWith(<Map<String, dynamic>>[entity('order', 5, orders)],
          withheld: <String>['seller']);

      expect(
          await waysFrom(alert(
              code: 'webhooks_failing',
              leadsTo: <String, String>{'order': orders, 'seller': sellers})),
          <String>['orders KW webhook_failed 5']);
    });

    test('nothing for a market the grant does not hold', () async {
      await signIn(markets: <String>['SA', 'AE']);

      expect(controller.canOpen(alert()), isFalse);
      expect(await waysFrom(alert()), isEmpty);
      expect(service.calls, isEmpty);
    });

    test(
        'its market when the server has stopped including the list, and the grant is read again',
        () async {
      await signIn();
      service.onAlertEntities = (String alertId) async =>
          refused<PlatformAlertEntities>('error_capability_not_allowed');

      expect(await waysFrom(alert()), <String>['market KW null null']);
      expect(
          service.calls, <String>['alertEntities b7d0c2f1a4e85936', 'profile']);
      expect(controller.openAlertFailure, isNull);
    });

    test('nothing when it is over: that is said, and the list is read again',
        () async {
      await signIn();
      await controller.loadAlerts();
      service.calls.clear();
      service.onAlertEntities = (String alertId) async =>
          PlatformAdminResult<PlatformAlertEntities>.failure(alertIsOver());

      expect(await waysFrom(alert()), isEmpty);
      expect(controller.openAlertFailure!.kind,
          PlatformAdminFailureKind.alertNotFound);
      expect(service.calls,
          <String>['alertEntities b7d0c2f1a4e85936', 'alerts all p1 null']);
      expect(controller.alerts, isNotEmpty, reason: 'and it is kept meanwhile');

      await controller.loadAlerts(force: true);
      expect(controller.openAlertFailure, isNull,
          reason: 'the next reading of the list puts the sentence away');
    });

    test('nothing when the server cannot be reached, and says so', () async {
      await signIn();

      expect(await waysFrom(alert()), isEmpty);
      expect(
          controller.openAlertFailure!.kind, PlatformAdminFailureKind.network);
      expect(controller.openingAlertId, isNull,
          reason: 'it can be tried again');
    });

    test('nothing when the session has ended meanwhile', () async {
      await signIn();
      service.onAlertEntities = (String alertId) async =>
          refused<PlatformAlertEntities>('error_unauthenticated');

      expect(await waysFrom(alert()), isEmpty);
      expect(controller.stage, PlatformAdminStage.signedOut);
      expect(controller.openAlertFailure, isNull);
    });

    test('nothing for an answer that comes after the market was switched',
        () async {
      await signIn();
      final Gate<PlatformAdminResult<PlatformAlertEntities>> late =
          Gate<PlatformAdminResult<PlatformAlertEntities>>();
      service.onAlertEntities = (String alertId) => late.future;

      final Future<List<PlatformDeepLink>> ways = controller.waysFrom(alert());
      controller.selectMarket('SA');
      late.open(const PlatformAdminResult<PlatformAlertEntities>.failure(
          PlatformAdminFailure.network()));

      expect(await ways, isEmpty);
      expect(controller.openAlertFailure, isNull);
      expect(controller.openingAlertId, isNull);
    });

    test('one at a time: a second tap is not sent while the first is asked',
        () async {
      await signIn();
      final Gate<PlatformAdminResult<PlatformAlertEntities>> gate =
          Gate<PlatformAdminResult<PlatformAlertEntities>>();
      service.onAlertEntities = (String alertId) => gate.future;

      final Future<List<PlatformDeepLink>> first = controller.waysFrom(alert());
      expect(controller.openingAlertId, 'b7d0c2f1a4e85936');
      expect(await controller.waysFrom(alert()), isEmpty);
      gate.open(const PlatformAdminResult<PlatformAlertEntities>.failure(
          PlatformAdminFailure.network()));
      await first;

      expect(service.calls, <String>['alertEntities b7d0c2f1a4e85936']);
    });
  });

  group('the list an alert leads to', () {
    void follow(String link) =>
        controller.follow(PlatformDeepLink.parse(link)!);

    /// What was asked for beside the markets, which are the chips over a list.
    List<String> asked() =>
        service.calls.where((String call) => call != 'markets').toList();

    test('is asked for with the condition, in the market of the alert',
        () async {
      await signIn();
      follow(oversoldProducts);

      await controller.loadProducts();

      expect(controller.market, 'KW');
      expect(asked(), <String>['products KW p1 condition=oversold']);
      expect(controller.narrowingOf(PlatformAlertPlace.products),
          (condition: 'oversold', id: null));
      expect(controller.narrowingOf(PlatformAlertPlace.inventory), isNull,
          reason: 'the other lists of the market are whole');
    });

    test('is asked for page after page with the same condition', () async {
      await signIn();
      service.onProducts = (String market, int page) async =>
          PlatformAdminResult<PlatformProductPage>.success(
              FakePlatformAdminService.productsOf('SA', page));
      follow('products?market=SA&condition=zero_stock');

      await controller.loadProducts();
      await controller.loadMoreProducts();

      expect(asked(), <String>[
        'products SA p1 condition=zero_stock',
        'products SA p2 condition=zero_stock',
      ]);
    });

    test('of every kind is narrowed the same way', () async {
      await signIn();
      final Map<String, Future<void> Function()> lists =
          <String, Future<void> Function()>{
        'orders?market=SA&condition=pending_too_long&id=5':
            controller.loadOrders,
        'returns?market=SA&condition=awaiting_approval': controller.loadReturns,
        'inventory?market=SA&condition=oversold': controller.loadInventory,
        'sellers?market=SA&condition=open_issue&id=10': controller.loadSellers,
      };
      for (final MapEntry<String, Future<void> Function()> list
          in lists.entries) {
        follow(list.key);
        await list.value();
      }

      expect(asked(), <String>[
        'orders SA p1 null condition=pending_too_long id=5',
        'returns SA p1 null condition=awaiting_approval',
        'inventory SA p1 condition=oversold',
        'sellers SA p1 condition=open_issue id=10',
      ]);
    });

    test(
        'of orders is asked for with no window beside the condition, which has days of its own',
        () async {
      await signIn();
      controller.selectWindow(7);
      follow('orders?market=SA&condition=pending_too_long');

      await controller.loadOrders();
      expect(asked(), <String>['orders SA p1 null condition=pending_too_long']);

      controller.showAll(PlatformAlertPlace.orders);
      await controller.loadOrders();
      expect(service.calls.last, 'orders SA p1 7',
          reason: 'and the window that was chosen is still chosen');
    });

    test(
        'is held apart from the whole list, so neither shows the other\'s rows',
        () async {
      await signIn();
      controller.selectMarket('SA');
      await controller.loadProducts();
      final int whole = controller.products.length;
      expect(whole, greaterThan(0));

      service.onProducts = (String market, int page) async =>
          PlatformAdminResult<PlatformProductPage>.success(
              FakePlatformAdminService.productsOf('KW', page));
      follow('products?market=SA&condition=oversold');
      expect(controller.hasProductList, isFalse,
          reason: 'the whole list is not shown as the narrowed one');
      await controller.loadProducts();
      expect(controller.products, isEmpty);

      controller.showAll(PlatformAlertPlace.products);
      expect(controller.products, hasLength(whole));
    });

    test('is whole again once another market is chosen, or the admin signs out',
        () async {
      await signIn();
      follow(oversoldProducts);
      controller.selectMarket('SA');
      expect(controller.narrowingOf(PlatformAlertPlace.products), isNull);

      follow(oversoldProducts);
      await controller.signOut();
      expect(controller.narrowingOf(PlatformAlertPlace.products), isNull);
    });

    test('is not narrowed by a link to a market the grant does not hold',
        () async {
      await signIn(markets: <String>['SA']);
      follow(oversoldProducts);

      expect(controller.market, isNot('KW'));
      expect(controller.narrowingOf(PlatformAlertPlace.products), isNull);
    });

    test('a refusal of the narrowed list is not said over the whole one',
        () async {
      await signIn();
      service.onProducts =
          (String market, int page) async => unreachable<PlatformProductPage>();
      follow(oversoldProducts);
      await controller.loadProducts();
      expect(controller.productsFailure, isNotNull);

      controller.showAll(PlatformAlertPlace.products);
      expect(controller.productsFailure, isNull);
    });
  });

  group('on the screen', () {
    Finder tab(String label) => find.descendant(
        of: find.byType(LavkooNavBarWidget), matching: find.text(label));

    void raise(List<Map<String, dynamic>> rows) {
      service.onAlerts = (String market, int page, String? severity) async =>
          PlatformAdminResult<PlatformAlertPage>.success(
              PlatformAlertPage.fromJson(rows, <String, dynamic>{
            ...fixtureMeta('alerts_owner'),
            'total': rows.length,
            'has_more': false,
          }));
    }

    Future<void> settle(WidgetTester tester) async {
      for (int step = 0; step < 4; step++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// The home of the shell with the alerts in front.
    Future<void> pumpAtTheAlerts(
      WidgetTester tester, {
      Locale locale = PlatformAdminHarness.english,
      double textScale = 1.0,
      Size size = PlatformAdminHarness.tallPhone,
    }) async {
      PlatformAdminHarness.useScreen(tester, size);
      await tester.pumpWidget(await PlatformAdminHarness.app(
        tester,
        home: const PlatformAdminHomeScreen(atAlerts: true),
        controller: controller,
        locale: locale,
        textScale: textScale,
      ));
      await settle(tester);
      service.calls.clear();
    }

    Future<void> openTheAlert(WidgetTester tester) async {
      await tester.tap(find.byType(PlatformAlertTile).first);
      await settle(tester);
    }

    testWidgets(
        'one product opens as itself, and the list says what it was narrowed to',
        (WidgetTester tester) async {
      await signIn();
      raise(<Map<String, dynamic>>[row()]);
      answerWith(
          <Map<String, dynamic>>[entity('product', 7, oversoldProducts)]);
      await pumpAtTheAlerts(tester);

      await openTheAlert(tester);

      expect(find.byType(PlatformAdminProductsScreen), findsOneWidget);
      expect(service.calls, contains('products KW p1 condition=oversold id=7'));
      expect(
          find.text(
              'Only what the alert counted, Products sold beyond stock, #7'),
          findsOneWidget);
    });

    testWidgets(
        'several open the narrowed list, and everything can be shown again',
        (WidgetTester tester) async {
      await signIn();
      raise(<Map<String, dynamic>>[
        row(code: 'stock_zero', count: 2, leadsTo: <String, String>{
          'product': 'products?market=KW&condition=zero_stock'
        })
      ]);
      answerWith(<Map<String, dynamic>>[
        entity('product', 7, 'products?market=KW&condition=zero_stock'),
        entity('product', 9, 'products?market=KW&condition=zero_stock'),
      ]);
      await pumpAtTheAlerts(tester);

      await openTheAlert(tester);
      expect(service.calls, contains('products KW p1 condition=zero_stock'));
      expect(
          find.text('Only what the alert counted, Products out of stock'),
          findsOneWidget);
      expect(
          find.text('Nothing is behind this alert any more.'), findsOneWidget,
          reason: 'the market answers with no row, and the alert is why');

      service.calls.clear();
      await tester.tap(find.text('Show all'));
      await settle(tester);

      expect(service.calls, <String>['products KW p1']);
      expect(find.textContaining('Only what the alert counted'), findsNothing);
      expect(find.text('No products on sale in this market.'), findsOneWidget);
    });

    testWidgets(
        'the market opens where the grant leaves out the list, as it always did',
        (WidgetTester tester) async {
      await signIn(capabilities: <String>['overview', 'markets', 'alerts']);
      raise(<Map<String, dynamic>>[row()]);
      await pumpAtTheAlerts(tester);

      await openTheAlert(tester);

      expect(find.byType(PlatformAdminOverviewScreen), findsOneWidget);
      expect(controller.market, 'KW');
      expect(service.count('alertEntities'), 0);
    });

    testWidgets('an alert about two kinds of thing asks which to open, by name',
        (WidgetTester tester) async {
      await signIn();
      const String orders = 'orders?market=KW&condition=webhook_failed';
      const String sellers = 'sellers?market=KW&condition=webhook_failed';
      raise(<Map<String, dynamic>>[
        row(code: 'webhooks_failing', count: 3, leadsTo: <String, String>{
          'order': orders,
          'seller': sellers,
          'market': 'markets/KW',
        })
      ]);
      answerWith(<Map<String, dynamic>>[
        entity('order', 5, orders),
        entity('order', 6, orders),
        entity('seller', 10, sellers),
        entity('market', null, 'markets/KW'),
      ]);
      await pumpAtTheAlerts(tester);
      expect(find.text('Failed webhook events'), findsOneWidget);

      await openTheAlert(tester);
      final Finder choices = find.byType(PlatformSignpostSheet);
      expect(find.descendant(of: choices, matching: find.text('Orders')),
          findsOneWidget);
      expect(find.descendant(of: choices, matching: find.text('Open market')),
          findsOneWidget);

      await tester.tap(
          find.descendant(of: choices, matching: find.textContaining('#10')));
      await settle(tester);

      expect(find.byType(PlatformAdminSellersScreen), findsOneWidget);
      expect(service.calls,
          contains('sellers KW p1 condition=webhook_failed id=10'));
    });

    testWidgets('closing the question opens nothing',
        (WidgetTester tester) async {
      await signIn();
      const String orders = 'orders?market=KW&condition=webhook_failed';
      raise(<Map<String, dynamic>>[
        row(code: 'webhooks_failing', count: 3, leadsTo: <String, String>{
          'order': orders,
          'market': 'markets/KW',
        })
      ]);
      answerWith(<Map<String, dynamic>>[
        entity('order', 5, orders),
        entity('market', null, 'markets/KW'),
      ]);
      await pumpAtTheAlerts(tester);
      await openTheAlert(tester);
      expect(find.byType(PlatformSignpostSheet), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      await settle(tester);

      expect(find.byType(PlatformSignpostSheet), findsNothing);
      expect(controller.market, PlatformMarketCode.all);
      expect(service.count('orders'), 0);
    });

    testWidgets(
        'an alert that is over says so above the alerts, and opens nothing',
        (WidgetTester tester) async {
      await signIn();
      raise(<Map<String, dynamic>>[row()]);
      service.onAlertEntities = (String alertId) async =>
          PlatformAdminResult<PlatformAlertEntities>.failure(alertIsOver());
      await pumpAtTheAlerts(tester);

      await openTheAlert(tester);

      expect(find.text('This alert is over. The list was read again.'),
          findsOneWidget);
      expect(find.byType(PlatformAdminProductsScreen), findsNothing);
      expect(controller.market, PlatformMarketCode.all);
    });

    testWidgets(
        'an alert that is being asked about shows that it is, and is not sent twice',
        (WidgetTester tester) async {
      await signIn();
      raise(<Map<String, dynamic>>[row()]);
      final Gate<PlatformAdminResult<PlatformAlertEntities>> gate =
          Gate<PlatformAdminResult<PlatformAlertEntities>>();
      service.onAlertEntities = (String alertId) => gate.future;
      await pumpAtTheAlerts(tester);

      await tester.tap(find.byType(PlatformAlertTile));
      await tester.pump();
      expect(
          find.descendant(
              of: find.byType(PlatformAlertTile),
              matching: find.byType(CircularProgressIndicator)),
          findsOneWidget);
      await tester.tap(find.byType(PlatformAlertTile));
      gate.open(const PlatformAdminResult<PlatformAlertEntities>.failure(
          PlatformAdminFailure.network()));
      await settle(tester);

      expect(service.count('alertEntities'), 1);
      expect(find.text('Could not reach the server'), findsOneWidget);
    });

    testWidgets('a mark that could not be recorded is said above the alerts',
        (WidgetTester tester) async {
      await signIn();
      raise(<Map<String, dynamic>>[row()]);
      await pumpAtTheAlerts(tester);

      await controller.acknowledgeAlert(alertId: 'b7d0c2f1a4e85936');
      await settle(tester);

      expect(controller.acknowledgeFailure, isNotNull);
      expect(find.text('Could not reach the server'), findsOneWidget);
    });

    testWidgets(
        'the file of the orders is not offered over the ones an alert counted',
        (WidgetTester tester) async {
      await signIn(capabilities: <String>[...everyList, 'export']);
      raise(<Map<String, dynamic>>[
        row(
            code: 'orders_pending_too_long',
            market: 'SA',
            count: 2,
            leadsTo: <String, String>{
              'order': 'orders?market=SA&condition=pending_too_long'
            })
      ]);
      answerWith(<Map<String, dynamic>>[
        entity('order', 5, 'orders?market=SA&condition=pending_too_long'),
        entity('order', 6, 'orders?market=SA&condition=pending_too_long'),
      ]);
      await pumpAtTheAlerts(tester);

      await openTheAlert(tester);
      expect(service.calls,
          contains('orders SA p1 null condition=pending_too_long'));
      expect(find.byType(PlatformAdminExportPanel), findsNothing);

      await tester.tap(find.text('Show all'));
      await settle(tester);
      expect(find.byType(PlatformAdminExportPanel), findsOneWidget);
    });

    testWidgets(
        'reads the same in Arabic, and fits a small phone with large text',
        (WidgetTester tester) async {
      await signIn();
      const String orders = 'orders?market=KW&condition=webhook_failed';
      raise(<Map<String, dynamic>>[
        row(code: 'webhooks_failing', count: 3, leadsTo: <String, String>{
          'order': orders,
          'market': 'markets/KW',
        })
      ]);
      answerWith(<Map<String, dynamic>>[
        entity('order', 5, orders),
        entity('order', 6, orders),
        entity('market', null, 'markets/KW'),
      ]);
      await pumpAtTheAlerts(
        tester,
        locale: PlatformAdminHarness.arabic,
        textScale: 1.5,
        size: const Size(320, 1600),
      );
      expect(find.text('إشعارات ويب هوك فاشلة'), findsOneWidget);

      await openTheAlert(tester);
      expect(find.text('ماذا تريد أن تفتح؟'), findsOneWidget);
      await tester.tap(find.byType(PlatformSignBoard).first);
      await settle(tester);

      expect(find.textContaining('ما أحصاه التنبيه فقط'), findsOneWidget);
      expect(find.text('عرض الكل'), findsWidgets);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
      expect(tester.takeException(), isNull);
      expect(tab('التنبيهات'), findsOneWidget);
    });
  });
}
