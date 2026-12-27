import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/dashboard/widgets/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_second_factor_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sign_in_screen.dart';

import '../test/platform_admin/support/fake_service.dart';
import '../test/platform_admin/support/harness.dart';
import '../test/platform_admin/support/level_two.dart';

/// Draws the pages of the platform's own shell for somebody who has to approve how they look. The figures are the ones its
/// tests are answered with; no server is asked.
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder flutter test tool/draw_the_platform_admin_test.dart
///
/// `TALL=2400` draws a longer screen, to see a whole page at once.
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
  final Size phone = Size(392, double.parse(_asked['TALL'] ?? '850'));

  Future<void> settle(WidgetTester tester) async {
    for (int frame = 0; frame < 10; frame++) {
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
