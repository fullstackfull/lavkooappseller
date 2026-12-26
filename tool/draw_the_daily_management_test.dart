import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/glass/glass_container.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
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
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

import '../test/platform_admin/support/harness.dart';

/// Draws the daily management and the theme drafts (F-036, F-037), and the prices, offers and publishing (F-048), as they are answered by a REAL server: the app's own
/// screens, controllers, repositories and HTTP client against a backend that runs on this machine with synthetic data.
///
///     SERVER=http://127.0.0.1:8360 TOKEN=lkpa_... MARKET=SA LANGUAGE=ar LOOK=light \
///       PICTURES=/some/folder flutter test --dart-define=SHOP_ADDRESS=http://127.0.0.1:8360 \
///       tool/draw_the_daily_management_test.dart
///
/// `SHOP_ADDRESS` is where the pictures that name no host are fetched from: without it the app asks the live shop.
///
/// `TOKEN` is of a session opened by hand, second factor included. It only reads, apart from the questions it opens and
/// turns down. `TEXT` is the size of the words and `WIDE` the width of the phone, for a small phone with large words.
final Map<String, String> _asked = Platform.environment;

Future<void> _loadTheFontsOfTheApp() async {
  for (final dynamic family
      in json.decode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>) {
    final FontLoader loader = FontLoader(family['family'] as String);
    for (final dynamic font in family['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// The session of this run, in memory: nothing of it is written on the machine that draws.
class _TokenOfTheRun implements PlatformAdminTokenStore {
  _TokenOfTheRun(String token)
      : _session = StoredPlatformSession(
            token: token,
            expiresAt: DateTime.now().add(const Duration(hours: 1)));

  StoredPlatformSession? _session;

  @override
  Future<StoredPlatformSession?> read() async => _session;

  @override
  Future<void> write(StoredPlatformSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}

void main() {
  final Locale locale = _asked['LANGUAGE'] == 'en'
      ? PlatformAdminHarness.english
      : PlatformAdminHarness.arabic;
  final Size phone = Size(double.parse(_asked['WIDE'] ?? '392'),
      double.parse(_asked['TALL'] ?? '850'));
  final Map<String, dynamic> words = jsonDecode(
      File('assets/language/${locale.languageCode}.json')
          .readAsStringSync()) as Map<String, dynamic>;
  String word(String key) => words[key] as String;

  setUpAll(_loadTheFontsOfTheApp);

  /// What the server answers comes in real time, and what the app draws in the time of the test.
  Future<void> settle(WidgetTester tester) async {
    for (int round = 0;
        round < 14 ||
            (round < 120 &&
                find.byType(PlatformAdminLoader).evaluate().isNotEmpty);
        round++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> keep(WidgetTester tester, String name) async {
    final OffsetLayer layer =
        tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final ui.Image picture =
          await layer.toImage(Offset.zero & phone, pixelRatio: 2);
      final ByteData? bytes =
          await picture.toByteData(format: ui.ImageByteFormat.png);
      File('${_asked['PICTURES'] ?? 'build/pictures'}/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> press(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what.first);
    await tester.pump();
    await tester.tap(what.first, warnIfMissed: false);
    await settle(tester);
  }

  Future<void> signIn(WidgetTester tester) async {
    HttpOverrides.global = null;
    final PlatformAdminApiClient client = PlatformAdminApiClient(
        baseUrl: _asked['SERVER']!, languageCode: () => locale.languageCode);
    final PlatformAdminRepository repository = PlatformAdminRepository(
        apiClient: client, tokenStore: _TokenOfTheRun(_asked['TOKEN']!));
    final PlatformAdminController controller = PlatformAdminController(
      platformAdminServiceInterface:
          PlatformAdminService(platformAdminRepoInterface: repository),
      partServices: PlatformAdminPartServices(
        management: PlatformAdminManagementService(
            repository: PlatformAdminManagementRepository(
                apiClient: client, session: repository),
            choosePicture: () async => null),
        commerce: PlatformAdminCommerceService(
            repository: PlatformAdminCommerceRepository(
                apiClient: client, session: repository),
            choosePicture: () async => null),
        themes: PlatformAdminThemeService(
            repository: PlatformAdminThemeRepository(
                apiClient: client, session: repository),
            choosePicture: () async => null,
            openInBrowser: (Uri address) async => true),
      ),
    );
    await tester.runAsync(controller.restoreSession);
    expect(controller.stage, PlatformAdminStage.signedIn,
        reason: 'the server did not know the session');
    controller.selectMarket(_asked['MARKET'] ?? 'SA');
    LavkooType.readIn(locale.languageCode);

    PlatformAdminHarness.useScreen(tester, phone);
    await tester.pumpWidget(await PlatformAdminHarness.app(tester,
        home: const AmbientBackground(child: PlatformAdminHomeScreen()),
        controller: controller,
        locale: locale,
        textScale: double.parse(_asked['TEXT'] ?? '1'),
        darkTheme: _asked['LOOK'] == 'dark'));
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, IconData icon, String name) async {
    await press(tester, find.byIcon(Icons.apps_rounded));
    await press(
        tester,
        find.descendant(
            of: find.byType(BottomSheet), matching: find.byIcon(icon)));
    await keep(tester, name);
  }

  Future<void> back(WidgetTester tester) =>
      press(tester, find.byIcon(Icons.arrow_back_rounded).last);

  testWidgets('the daily management, over a real server',
      (WidgetTester tester) async {
    await signIn(tester);
    await keep(tester, '00-overview');
    await press(tester, find.byIcon(Icons.apps_rounded));
    await tester.drag(
        find
            .descendant(
                of: find.byType(BottomSheet), matching: find.byType(Scrollable))
            .first,
        const Offset(0, -900));
    await settle(tester);
    await keep(tester, '01-parts');
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester);

    await open(tester, Icons.checklist_rounded, '02-before-opening');

    await open(tester, Icons.shopping_bag_outlined, '03-products');
    await press(tester, find.text('TST1024'));
    await keep(tester, '04-product');
    await press(tester, find.text(word('platform_admin_hide_product')));
    await keep(tester, '05-product-question');
    await press(
        tester,
        find.descendant(
            of: find.byType(Dialog), matching: find.text(word('cancel'))));
    await back(tester);
    await press(tester, find.byIcon(Icons.add_rounded));
    await keep(tester, '06-new-product');
    await back(tester);

    await open(tester, Icons.view_carousel_outlined, '07-banners');
    await press(tester, find.text(word('platform_admin_change_picture')));
    await keep(tester, '16-banner-picture');
    await back(tester);
    await open(tester, Icons.local_offer_outlined, '08-coupon-drafts');
    await press(tester, find.byIcon(Icons.add_rounded));
    await keep(tester, '09-new-coupon-draft');
    await back(tester);
    await open(tester, Icons.campaign_outlined, '10-campaign-drafts');

    await open(tester, Icons.palette_outlined, '11-shop-design');
    await press(tester, find.text(word('platform_admin_open_theme')));
    await keep(tester, '12-theme-draft');
    await press(tester, find.text(word('platform_admin_theme_look')));
    await keep(tester, '14-theme-look');
    await back(tester);
    await press(tester, find.text(word('platform_admin_theme_versions')));
    await keep(tester, '15-theme-versions');
    await back(tester);
    await press(tester, find.text(word('platform_admin_open_section')));
    await keep(tester, '13-theme-section');
    await back(tester);
    await press(tester, find.text(word('platform_admin_add_section')));
    await settle(tester);
    await settle(tester);
    await keep(tester, '17-ready-sections');
    await back(tester);
    await back(tester);
    await press(tester, find.text(word('platform_admin_give_it_a_design')));
    await keep(tester, '18-designs-to-start-with');

    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }, timeout: const Timeout(Duration(minutes: 8)));

  testWidgets('what the owner opened on 2026-12-26, over a real server',
      (WidgetTester tester) async {
    await signIn(tester);

    await open(tester, Icons.shopping_bag_outlined, '20-products');
    await press(tester, find.text('TST1024'));
    await keep(tester, '21-product');
    await press(tester, find.text(word('platform_admin_price_and_stock')));
    await keep(tester, '22-price-and-stock');
    await tester.enterText(find.byType(TextField).first, '49.50');
    await settle(tester);
    await press(tester, find.text(word('platform_admin_change_price')));
    await keep(tester, '23-price-question');
    await press(
        tester,
        find.descendant(
            of: find.byType(Dialog), matching: find.text(word('cancel'))));
    await back(tester);
    await press(tester, find.text(word('platform_admin_product_filing')));
    await keep(tester, '24-details');
    await back(tester);
    await back(tester);

    await open(tester, Icons.bolt_outlined, '25-offers');
    await press(tester, find.byIcon(Icons.add_rounded));
    await keep(tester, '26-new-offer');
    await back(tester);
    await press(tester, find.text(word('platform_admin_open_offer')));
    await keep(tester, '27-offer');
    await back(tester);

    await open(tester, Icons.confirmation_number_outlined, '28-coupons');
    await open(tester, Icons.collections_bookmark_outlined, '29-sets');
    await press(tester, find.text(word('platform_admin_open_product_set')));
    await keep(tester, '30-set');
    await back(tester);

    await open(tester, Icons.palette_outlined, '31-shop-design');
    await press(tester, find.text(word('platform_admin_open_theme')));
    await press(tester, find.text(word('platform_admin_publish_or_keep')));
    await keep(tester, '32-publish');
    await press(tester, find.text(word('platform_admin_publish_theme')).last);
    await keep(tester, '33-publish-question');
    await press(
        tester,
        find.descendant(
            of: find.byType(Dialog), matching: find.text(word('cancel'))));
    await back(tester);
    await press(tester, find.text(word('platform_admin_theme_versions')));
    await keep(tester, '34-versions');
    await press(tester, find.text(word('platform_admin_restore_version')));
    await keep(tester, '35-restore-question');
    await press(
        tester,
        find.descendant(
            of: find.byType(Dialog), matching: find.text(word('cancel'))));

    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
