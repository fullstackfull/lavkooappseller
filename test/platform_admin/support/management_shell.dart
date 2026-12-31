import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_commerce_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_management_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_theme_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_token_store.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';

import 'contract.dart';
import 'fixtures.dart';
import 'harness.dart';
import 'scripted_adapter.dart';

/// One answer of the server: its status and its body.
typedef ServerAnswer = ({int status, Object? body});

/// The daily management from the first tap to the wire: the real screens, controllers, services, repositories and HTTP
/// client, over a server that answers what the backend's own contract files say.
class ManagementShell {
  ManagementShell._(this.controller, this.adapter, this.openedInBrowser,
      this._answers, this._held);

  /// What the clock of the shell says. A test puts it forward.
  static DateTime clock = _morning;
  static final DateTime _morning = DateTime.utc(2026, 11, 17, 6);

  final PlatformAdminController controller;
  final ScriptedAdapter adapter;
  final List<Uri> openedInBrowser;
  final Map<String, List<ServerAnswer>> _answers;
  final Map<String, Completer<void>> _held;

  static const String market = 'KW';

  /// The smallest picture there is, so that one can be drawn.
  static final PlatformPickedPicture picture = PlatformPickedPicture(
    name: 'glow.png',
    bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='),
  );

  /// Which contract file answers each route while nothing else is said.
  static const Map<String, String> _contract = <String, String>{
    'GET /market-readiness': 'market_readiness',
    'GET /own-products': 'own_products',
    'POST /own-products': 'own_product',
    'GET /own-products/700': 'own_product',
    'POST /own-products/700/words': 'own_product',
    'POST /own-products/700/pictures': 'own_product',
    'POST /own-products/700/visibility': 'own_product',
    'POST /own-products/700/details': 'own_product',
    'GET /own-products/700/figures': 'own_product_figures',
    'POST /own-products/700/price': 'own_product_figures',
    'POST /own-products/700/stock': 'own_product_figures',
    'GET /offers': 'offers',
    'POST /offers': 'offer',
    'GET /offers/90': 'offer',
    'POST /offers/90': 'offer',
    'POST /offers/90/products': 'offer',
    'POST /offers/90/state': 'offer',
    'GET /coupons': 'coupons',
    'GET /product-sets': 'product_sets',
    'POST /product-sets': 'product_set',
    'GET /product-sets/95': 'product_set',
    'POST /product-sets/95': 'product_set',
    'POST /product-sets/95/state': 'product_set',
    'GET /orders/7000/step': 'order_step',
    'GET /banners': 'banners',
    'GET /coupon-drafts': 'coupon_drafts',
    'GET /campaign-drafts': 'campaign_drafts',
    'GET /themes': 'themes',
    'GET /theme-versions': 'theme_versions',
    'POST /theme-versions': 'theme_change',
    'POST /theme-versions/1/restoration': 'theme_change',
    'GET /theme-publication': 'theme_publication',
    'POST /theme-publication': 'theme_publication',
    'GET /theme-draft': 'theme_draft',
    'GET /theme-sections/4': 'theme_section',
    'GET /theme-look': 'theme_look',
    'GET /theme-pictures': 'theme_pictures',
    'GET /theme-preview': 'theme_preview',
    'GET /theme-starts': 'theme_starts',
    'GET /theme-parts': 'theme_parts',
    'POST /theme-draft': 'theme_change',
    'POST /theme-draft/step': 'theme_change',
    'POST /theme-draft/order': 'theme_change',
    'POST /theme-sections/4/words': 'theme_change',
    'POST /theme-sections/4/visibility': 'theme_change',
    'POST /theme-look': 'theme_change',
  };

  /// Signs an operator in. [without] are the parts their grant does not hold, out of every one this app knows, and
  /// [addedMarkets] the markets it holds besides the six this app was released with.
  static Future<ManagementShell> signIn({
    int level = 2,
    Set<PlatformCapability> without = const <PlatformCapability>{},
    PlatformPickedPicture? chosen,
    String market = market,
    List<String> addedMarkets = const <String>[],
  }) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final Map<String, List<ServerAnswer>> answers =
        <String, List<ServerAnswer>>{};
    final Map<String, Completer<void>> held = <String, Completer<void>>{};
    final ScriptedAdapter adapter = ScriptedAdapter(
        (RequestOptions options, RecordedRequest request) async {
      final String route = routeOf(request);
      final List<ServerAnswer>? queued = answers[route];
      final ServerAnswer answer = queued == null || queued.isEmpty
          ? _usual(route,
              level: level, without: without, addedMarkets: addedMarkets)
          : queued.length == 1
              ? queued.single
              : queued.removeAt(0);
      await held.remove(route)?.future;
      if (answer.status == 0) {
        throw DioException.connectionError(
            requestOptions: options, reason: 'no signal');
      }
      return ResponseBody.fromString(jsonEncode(answer.body), answer.status,
          headers: ScriptedAdapter.jsonHeaders);
    });
    final PlatformAdminApiClient client = PlatformAdminApiClient(
        baseUrl: 'https://lavkoo.com', languageCode: () => 'ar');
    client.dio.httpClientAdapter = adapter;

    clock = _morning;
    DateTime now() => clock;
    final PlatformAdminRepository repository = PlatformAdminRepository(
        apiClient: client,
        tokenStore: SecurePlatformAdminTokenStore(),
        now: now);
    final List<Uri> opened = <Uri>[];
    Future<PlatformPickedPicture?> choose() async => chosen;

    final PlatformAdminController controller = PlatformAdminController(
      platformAdminServiceInterface: PlatformAdminService(
          platformAdminRepoInterface: repository, now: now),
      partServices: PlatformAdminPartServices(
        management: PlatformAdminManagementService(
          repository: PlatformAdminManagementRepository(
              apiClient: client, session: repository),
          choosePicture: choose,
        ),
        themes: PlatformAdminThemeService(
          repository: PlatformAdminThemeRepository(
              apiClient: client, session: repository),
          choosePicture: choose,
          openInBrowser: (Uri address) async {
            opened.add(address);
            return true;
          },
        ),
        commerce: PlatformAdminCommerceService(
          repository: PlatformAdminCommerceRepository(
              apiClient: client, session: repository),
          choosePicture: choose,
        ),
      ),
      now: now,
    );
    await TestWidgetsFlutterBinding.instance.runAsync(() => controller.signIn(
        email: 'owner@example.test',
        password: 'the-admins-own-password',
        deviceName: 'Pixel 9'));
    controller.selectMarket(market);
    adapter.requests.clear();

    return ManagementShell._(controller, adapter, opened, answers, held);
  }

  static String routeOf(RecordedRequest request) =>
      '${request.method} ${request.uri.path.replaceFirst('/api/platform-admin/v1', '')}';

  static ServerAnswer contractFile(String name) {
    final Map<String, dynamic> answer = contractAnswer(name);
    return (status: answer['status'] as int, body: answer['body']);
  }

  static Map<String, dynamic> couponOfTheList() =>
      (contractBody('daily-management/coupons')['data'] as List<dynamic>).first
          as Map<String, dynamic>;

  static ServerAnswer management(String name) =>
      contractFile('daily-management/$name');

  static final ServerAnswer stepUpRequired =
      contractFile('error_step_up_required');
  static const ServerAnswer offline = (status: 0, body: null);

  static ServerAnswer _usual(String route,
      {required int level,
      required Set<PlatformCapability> without,
      List<String> addedMarkets = const <String>[]}) {
    final Map<String, dynamic> granted = fixtureData('me_with_capabilities');
    final Map<String, dynamic> me = <String, dynamic>{
      ...granted,
      'level': level,
      'markets': <Object?>[
        ...granted['markets'] as List<dynamic>,
        ...addedMarkets
      ],
      'capabilities': <String>[
        for (final PlatformCapability capability in PlatformCapability.values)
          if (!without.contains(capability)) capability.wireName,
      ],
    };

    return switch (route) {
      'POST /auth/login' => (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              ...fixtureData('login_success'),
              'me': me
            },
          }
        ),
      'POST /auth/step-up' => (status: 200, body: fixture('step_up_fresh')),
      'GET /me' => (status: 200, body: <String, Object?>{'data': me}),
      'GET /markets' => contractFile('markets'),
      'GET /overview' => contractFile('overview_all'),
      'GET /orders' => _ordersOf(),
      'GET /support-issues' => _issuesOf('open'),
      'POST /coupons/81' || 'POST /coupons/81/state' => (
          status: 200,
          body: <String, Object?>{'data': couponOfTheList()}
        ),
      'POST /support-issues/31/status' => (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              'id': 31,
              'market': market,
              'from': 'open',
              'to': 'close'
            },
          }
        ),
      _ => _contract.containsKey(route)
          ? management(_contract[route]!)
          : (status: 404, body: fixture('error_api_switched_off')),
    };
  }

  static Map<String, Object?> _page(int total) => <String, Object?>{
        'market': market,
        'generated_at': '2026-11-17T06:00:00Z',
        'page': 1,
        'per_page': 25,
        'total': total,
        'has_more': false,
      };

  static ServerAnswer _ordersOf() {
    final Map<String, dynamic> data = contractData('orders_sa');

    return (
      status: 200,
      body: <String, Object?>{
        'data': <String, Object?>{
          ...data,
          'market': market,
          'orders': <Object?>[
            <String, Object?>{
              'id': 7000,
              'status': 'pending',
              'placed_at': '2026-11-17T05:00:00Z',
              'lines': 2
            },
            <String, Object?>{
              'id': 6990,
              'status': 'delivered',
              'placed_at': '2026-11-16T05:00:00Z',
              'lines': 1
            },
          ],
        },
        'meta': contractBody('orders_sa')['meta'],
      }
    );
  }

  static ServerAnswer _issuesOf(String status) => (
        status: 200,
        body: <String, Object?>{
          'data': <Object?>[
            <String, Object?>{
              'id': 31,
              'market': market,
              'subject': 'The parcel arrived open',
              'status': status,
              'created_at': '2026-11-17T05:20:00Z',
            },
          ],
          'meta': _page(1),
        }
      );

  /// Makes [route] answer [answers], one after the other; the last of them stays.
  void answer(String route, List<ServerAnswer> answers) =>
      _answers[route] = answers;

  /// Keeps the next answer of [route] back until the one who asked says so.
  Completer<void> holdBack(String route) => _held[route] = Completer<void>();

  /// Makes [route] refuse once and then answer as it always does.
  void refuseOnce(String route, ServerAnswer refusal) =>
      _answers[route] = <ServerAnswer>[
        refusal,
        _usual(route, level: 2, without: const <PlatformCapability>{})
      ];

  List<RecordedRequest> sent(String route) => adapter.requests
      .where((RecordedRequest request) => routeOf(request) == route)
      .toList();

  List<RecordedRequest> get writes => adapter.requests
      .where((RecordedRequest request) => request.method != 'GET')
      .toList();

  // ---- the hands of the operator ------------------------------------------------------------------------------------

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1,
    bool darkTheme = false,
    Size size = PlatformAdminHarness.tallPhone,
    Widget home = const PlatformAdminHomeScreen(),
  }) async {
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(tester,
        home: home,
        controller: controller,
        locale: locale,
        textScale: textScale,
        darkTheme: darkTheme));
    await settle(tester);
  }

  /// The loader turns for ever, so what is waited for is frames and not rest.
  static Future<void> settle(WidgetTester tester) async {
    for (int frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  static Future<void> press(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what.first);
    await tester.pump();
    await tester.tap(what.first);
    await settle(tester);
  }

  /// Goes down the page in front until [what] is on it, which a list that builds its rows as they come needs.
  static Future<void> reach(WidgetTester tester, Finder what) async {
    final Finder page = find.byWidgetPredicate((Widget widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down);
    for (int step = 0; step < 30 && what.evaluate().isEmpty; step++) {
      await tester.drag(page.last, const Offset(0, -160), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  static Finder button(String label) => find.ancestor(
      of: find.text(label),
      matching: find
          .byWidgetPredicate((Widget widget) => widget is ButtonStyleButton));

  /// Opens a part from the sheet that holds them all, by its icon, which is the same in every language.
  static Future<void> open(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(Icons.apps_rounded));
    await settle(tester);
    await press(
        tester,
        find.descendant(
            of: find.byType(BottomSheet), matching: find.byIcon(icon)));
  }

  static Future<void> agree(WidgetTester tester) async {
    expect(find.byType(Dialog), findsOneWidget,
        reason: 'nothing is written before it is agreed to');
    await press(
        tester,
        find.descendant(
            of: find.byType(Dialog), matching: find.text('Confirm')));
  }

  static Future<void> type(
      WidgetTester tester, String field, String words) async {
    final Finder input = find.descendant(
        of: fieldNamed(field), matching: find.byType(TextField));
    await tester.ensureVisible(input);
    await tester.enterText(input, words);
    await tester.pump();
  }

  static Finder fieldNamed(String name) =>
      find.byWidgetPredicate((Widget widget) => switch (widget) {
            final PlatformTextField field => field.name == name,
            _ => false
          });
}
