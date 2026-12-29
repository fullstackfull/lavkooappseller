import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_second_factor_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sign_in_screen.dart';

import '../test/platform_admin/support/fake_service.dart';
import '../test/platform_admin/support/harness.dart';
import '../test/platform_admin/support/level_two.dart';
import '../test/platform_admin/support/management_shell.dart';
import '../test/platform_admin/support/markets_over_time.dart';

/// Draws the pages of the platform's own shell for somebody who has to approve how they look. The figures are the ones its
/// tests are answered with; no server is asked.
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder flutter test tool/draw_the_platform_admin_test.dart
///
/// `TALL=2400` draws a longer screen, to see a whole page at once, and `WIDE=360` a narrower one. `STILL=1` draws the first
/// moment of a phone that asks for no movement: all of the page must be there.
final Map<String, String> _asked = Platform.environment;

/// The test engine draws every letter as a box until the app's own fonts are given to it.
Future<void> _loadTheFontsOfTheApp() async {
  final List<dynamic> families =
      json.decode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>;

  for (final dynamic family in families) {
    final FontLoader loader = FontLoader(family['family'] as String);
    for (final dynamic font in family['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// The app of the tests over the page the whole app is drawn on.
Future<Widget> _app(WidgetTester tester,
    {required Widget home,
    required PlatformAdminController controller,
    required Locale locale,
    required bool darkTheme}) {
  return PlatformAdminHarness.app(tester,
      home: LavkooGroundWidget(child: home),
      controller: controller,
      locale: locale,
      darkTheme: darkTheme);
}

void main() {
  setUpAll(_loadTheFontsOfTheApp);

  final Locale locale = _asked['LANGUAGE'] == 'en'
      ? PlatformAdminHarness.english
      : PlatformAdminHarness.arabic;
  final Size phone = Size(double.parse(_asked['WIDE'] ?? '392'),
      double.parse(_asked['TALL'] ?? '850'));

  final bool isStill = _asked['STILL'] == '1';

  Future<void> settle(WidgetTester tester) async {
    for (int frame = 0; frame < 10; frame++) {
      await tester.pump(Duration(milliseconds: isStill ? 1 : 100));
    }
  }

  /// A test draws a shadow as a hard line; the picture wants the soft one of a phone.
  Future<void> drawShadows(WidgetTester tester, {required bool areSoft}) async {
    debugDisableShadows = !areSoft;
    void paintAgain(RenderObject object) {
      object.markNeedsPaint();
      object.visitChildren(paintAgain);
    }

    paintAgain(tester.binding.renderViews.first);
    await tester.pump();
  }

  Future<void> keep(WidgetTester tester, String name) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await drawShadows(tester, areSoft: true);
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
    await drawShadows(tester, areSoft: false);
  }

  Future<PlatformAdminController> pump(WidgetTester tester, Widget page,
      {bool isSignedIn = true}) async {
    final FakePlatformAdminService service = FakePlatformAdminService();
    answerTheDailyOperations(service);
    if (isSignedIn) {
      service.onRestore = () async =>
          PlatformAdminResult<PlatformAdminProfile?>.success(
              everythingAtLevel(2));
    }
    final PlatformAdminController controller = PlatformAdminController(
        platformAdminServiceInterface: service,
        now: () => DateTime.utc(2026, 11, 17, 10));
    await controller.restoreSession();
    LavkooType.readIn(locale.languageCode);

    PlatformAdminHarness.useScreen(tester, phone);
    await tester.pumpWidget(await _app(tester,
        home: page,
        controller: controller,
        locale: locale,
        darkTheme: _asked['LOOK'] == 'dark'));
    await settle(tester);
    return controller;
  }

  testWidgets('signing in', (WidgetTester tester) async {
    await pump(tester, const PlatformAdminSignInScreen(), isSignedIn: false);
    await keep(tester, 'admin-sign-in');
  });

  testWidgets('the second factor', (WidgetTester tester) async {
    final FakePlatformAdminService service = FakePlatformAdminService()
      ..onSignIn = () async =>
          PlatformAdminResult<PlatformAdminSignInStep>.success(
              secondFactorWanted());
    final PlatformAdminController controller =
        PlatformAdminController(platformAdminServiceInterface: service);
    await controller.signIn(
        email: 'owner@example.test', password: 'drawn', deviceName: 'Drawn');
    PlatformAdminHarness.useScreen(tester, phone);
    await tester.pumpWidget(await _app(tester,
        home: const PlatformAdminSecondFactorScreen(),
        controller: controller,
        locale: locale,
        darkTheme: _asked['LOOK'] == 'dark'));
    await settle(tester);
    await keep(tester, 'admin-second-factor');
    await tester.pumpWidget(const SizedBox());
  });

  /// The first page over the answers of a server that tells the days, does not know them, refuses them or has not answered.
  Future<void> drawToday(WidgetTester tester, String name,
      {String? market,
      int days = 30,
      int figures = 200,
      bool isAnswered = true}) async {
    final ManagementShell shell =
        await ManagementShell.signIn(addedMarkets: <String>['EG', 'SY']);
    final MarketsOverTime all = MarketsOverTime(
        days: days, only: market, isArabic: locale.languageCode == 'ar');
    shell.controller.selectMarket(market ?? PlatformMarketCode.all);
    shell
      ..answer('GET /markets', <ServerAnswer>[all.markets])
      ..answer('GET /overview', <ServerAnswer>[all.overview])
      ..answer('GET /figures', <ServerAnswer>[
        if (figures == 200)
          all.figures
        else
          (status: figures, body: <String, Object?>{'errors': <Object?>[]})
      ]);
    if (!isAnswered) {
      shell
        ..holdBack('GET /overview')
        ..holdBack('GET /figures');
    }
    LavkooType.readIn(locale.languageCode);
    if (isStill) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }
    PlatformAdminHarness.useScreen(tester, phone);
    await tester.pumpWidget(await _app(tester,
        home: const PlatformAdminHomeScreen(),
        controller: shell.controller,
        locale: locale,
        darkTheme: _asked['LOOK'] == 'dark'));
    await settle(tester);
    await keep(tester, name);
    await tester.pumpWidget(const SizedBox());
  }

  group('today', () {
    testWidgets('the first page of all markets',
        (WidgetTester tester) => drawToday(tester, 'admin-today-all'));
    testWidgets(
        'of all markets over a week',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-week', days: 7));
    testWidgets(
        'of one market',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-sa', market: 'SA'));
    testWidgets(
        'of a market with small amounts',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-kw', market: 'KW', days: 7));
    testWidgets(
        'of a market with large amounts',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-sy', market: 'SY'));
    testWidgets(
        'of a market with nothing in it',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-om', market: 'OM'));
    testWidgets(
        'before the days of the markets are known to the server',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-unknown', figures: 404));
    testWidgets(
        'while the server counts',
        (WidgetTester tester) =>
            drawToday(tester, 'admin-today-waiting', isAnswered: false));
  });

  testWidgets('the parts', (WidgetTester tester) async {
    final PlatformAdminController controller =
        await pump(tester, const PlatformAdminHomeScreen());
    final Finder lastPlace = find
        .descendant(
            of: find.byType(LavkooNavBarWidget),
            matching: find.byType(InkResponse))
        .last;
    final Finder parts = find.descendant(
        of: find.byType(BottomSheet), matching: find.byType(InkWell));

    await keep(tester, 'admin-overview');
    await tester.tap(lastPlace);
    await settle(tester);
    await keep(tester, 'admin-parts');
    final int count = parts.evaluate().length;
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester);

    controller.selectMarket('SA');
    for (int index = 0; index < count; index++) {
      await tester.tap(lastPlace);
      await settle(tester);
      await tester.ensureVisible(parts.at(index));
      await tester.pump();
      await tester.tap(parts.at(index), warnIfMissed: false);
      await settle(tester);
      await keep(tester, 'admin-part-${index.toString().padLeft(2, '0')}');
    }
  });
}
