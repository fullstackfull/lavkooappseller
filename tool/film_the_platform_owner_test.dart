import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_second_factor_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sign_in_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_entry_button.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../test/served_world/a_phone_of_the_tests.dart';
import '../test/served_world/served_world.dart';

/// Films the owner at work in the platform admin: the whole app from its first page, over a REAL server of this machine
/// with synthetic data. Nothing is answered by the film: every page shows what the server said.
///
///     ADMIN_EMAIL=... ADMIN_PASSWORD=... CODE="command that prints the code of now" BROWSER="command ADDRESS FOLDER" \
///       GALLERY=/a/banner.webp,/a/slide.webp PICTURES=/some/folder flutter test --dart-define=SHOP_ADDRESS=http://127.0.0.1:8360 \
///       --dart-define=GCC_PLATFORM_ADMIN_ENABLED=true tool/film_the_platform_owner_test.dart
///
/// It keeps the frames with the moment each was drawn, and `moments.json` beside them: when the browser of
/// the phone was opened, and what may be cut. The green cross is the test engine's own mark of a finger. `CODE` is run twice, for the sign-in and for the act. `BROWSER` is given
/// the address the app hands to the phone's browser and keeps `browser-1.png` and so on of what that page is.
///
/// `GALLERY` is the two pictures the phone holds: the one a banner is given, and the one a slide of the theme is given.
///
/// It looks at what each market sold, an order, a coupon that waits and the support issues, hides a product and shows it
/// again, gives a banner another picture, and drafts the theme: its words, a picture and the order of its sections, looked
/// at in the browser, and the last step taken back.
final Map<String, String> _asked = Platform.environment;

const Size _phone = Size(392, 850);
const double _density = 2;
const String _product = 'TST1024';
const String _order = '100102';
const String _coupon = 'TESTEID10';
const String _banner = 'بانر تجريبي';
const String _pictureOfTheSlide = 'skincare-phone';
const String _market = 'السعودية';

class _Gallery extends ImagePickerPlatform {
  final List<String> _pictures = _asked['GALLERY']!.split(',');

  @override
  Future<XFile?> getImageFromSource(
          {required ImageSource source,
          ImagePickerOptions options = const ImagePickerOptions()}) async =>
      XFile(_pictures.removeAt(0));
}

class _Camera {
  final String folder = _asked['PICTURES'] ?? 'build/film';
  final Stopwatch _clock = Stopwatch();
  final List<Map<String, Object>> _moments = <Map<String, Object>>[];
  Uint8List? _last;
  bool _isOn = false;
  Future<void> _running = Future<void>.value();

  int get now => _clock.elapsedMilliseconds;

  void start(WidgetTester tester) {
    Directory(folder).createSync(recursive: true);
    _isOn = true;
    _clock.start();
    _running = _film(tester);
  }

  Future<void> _film(WidgetTester tester) async {
    while (_isOn) {
      final int at = now;
      final OffsetLayer? layer =
          tester.binding.renderViews.first.debugLayer as OffsetLayer?;
      if (layer != null) {
        final ui.Image picture =
            await layer.toImage(Offset.zero & _phone * _density);
        final Uint8List drawn =
            (await picture.toByteData())!.buffer.asUint8List();
        if (_last == null || !listEquals(drawn, _last)) {
          _last = drawn;
          final ByteData png =
              (await picture.toByteData(format: ui.ImageByteFormat.png))!;
          File('$folder/${at.toString().padLeft(7, '0')}.png')
              .writeAsBytesSync(png.buffer.asUint8List());
        }
        picture.dispose();
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
  }

  void note(String what) =>
      _moments.add(<String, Object>{'at': now, 'what': what});

  Future<void> stop() async {
    if (!_isOn) return;

    note('end');
    _isOn = false;
    await _running;
    File('$folder/moments.json').writeAsStringSync(jsonEncode(_moments));
  }
}

void main() {
  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final Map<String, dynamic> words =
      jsonDecode(File('assets/language/ar.json').readAsStringSync())
          as Map<String, dynamic>;
  String word(String key) => words[key] as String;

  testWidgets('the owner at work', (WidgetTester tester) async {
    tester.view.physicalSize = _phone * _density;
    tester.view.devicePixelRatio = _density;
    addTearDown(tester.view.reset);
    await binding.setSurfaceSize(_phone);
    addTearDown(() => binding.setSurfaceSize(null));
    HttpOverrides.global = OnlyThisMachine();
    await beAPhone(binding);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.theme: _asked['LOOK'] == 'dark',
      AppConstants.languageCode: 'ar',
      AppConstants.countryCode: 'SY',
    });
    // ignore: invalid_use_of_visible_for_testing_member
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    String? opened;
    Future<Object?> browser(MethodCall call) async {
      if (call.method == 'launch') {
        opened = (call.arguments as Map<Object?, Object?>)['url'] as String?;
      }
      return true;
    }

    for (final String channel in <String>[
      'plugins.flutter.io/url_launcher',
      'plugins.flutter.io/url_launcher_linux'
    ]) {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), browser);
    }
    ImagePickerPlatform.instance = _Gallery();
    await Firebase.initializeApp();

    final _Camera camera = _Camera();
    addTearDown(camera.stop);

    Future<void> wait(int milliseconds) async {
      for (int past = 0; past < milliseconds; past += 50) {
        await tester.pump(const Duration(milliseconds: 50));
        final Object? wrong = tester.takeException();
        if (wrong != null) {
          debugPrint('WRONG ${wrong.toString().split('\n').first}');
        }
      }
    }

    Future<void> waitFor(Finder wanted) async {
      for (int past = 0; past < 400 && wanted.evaluate().isEmpty; past++) {
        await wait(50);
      }
      expect(wanted, findsWidgets);
      for (int past = 0;
          past < 400 && find.byType(PlatformAdminLoader).evaluate().isNotEmpty;
          past++) {
        await wait(50);
      }
      await wait(900);
    }

    /// Scrolls to what a thumb could not reach where it is, and leaves the page alone otherwise.
    Future<void> reach(Finder what) async {
      final double middle = tester.getCenter(what.first).dy;
      if (middle > 130 && middle < 700) return;

      unawaited(Scrollable.ensureVisible(tester.element(what.first),
          alignment: .5,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut));
      await wait(700);
    }

    Future<void> press(Finder what, {Finder? then, int look = 500}) async {
      await reach(what);
      await wait(450);
      await tester.tapAt(tester.getCenter(what.first));
      await wait(look);
      if (then != null) await waitFor(then);
    }

    Future<void> write(Finder field, String text) async {
      await reach(field);
      for (int letters = 3; letters < text.length + 3; letters += 3) {
        await tester.enterText(
            field.first, text.substring(0, letters.clamp(0, text.length)));
        await wait(50);
      }
      await wait(300);
    }

    Future<void> slideTo(Finder what) async {
      for (int past = 0; past < 12 && what.evaluate().isEmpty; past++) {
        await tester.timedDragFrom(_phone.center(const Offset(0, 120)),
            const Offset(0, -260), const Duration(milliseconds: 450));
        await wait(350);
      }
      unawaited(Scrollable.ensureVisible(tester.element(what.first),
          alignment: .15,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut));
      await wait(1000);
    }

    Future<void> goBack() async {
      await press(find.byIcon(Icons.arrow_back_rounded).last);
      await wait(400);
    }

    Future<String> codeOfNow() async {
      final ProcessResult said =
          await Process.run('sh', <String>['-c', _asked['CODE']!]);
      return (said.stdout as String).trim();
    }

    Finder inDialog(String text) =>
        find.descendant(of: find.byType(Dialog), matching: find.text(text));
    Finder fieldsOf(Type page) => find.descendant(
        of: find.byType(page), matching: find.byType(TextField));

    Future<void> agree() async {
      await waitFor(find.byType(Dialog));
      await press(inDialog(word('confirm')));
      for (int past = 0;
          past < 40 &&
              find.byType(PlatformAdminStepUpDialog).evaluate().isEmpty;
          past++) {
        await wait(50);
      }
      if (find.byType(PlatformAdminStepUpDialog).evaluate().isEmpty) return;
      await wait(1200);
      camera.note('cut');
      final String code = await codeOfNow();
      camera.note('go on');
      await write(fieldsOf(PlatformAdminStepUpDialog), code);
      await press(find
          .descendant(
              of: find.byType(PlatformAdminStepUpDialog),
              matching: find.text(word('platform_admin_mfa_verify_button')))
          .first);
      for (int past = 0;
          past < 200 &&
              find.byType(PlatformAdminStepUpDialog).evaluate().isNotEmpty;
          past++) {
        await wait(50);
      }
    }

    Future<void> openPart(IconData icon, Finder then) async {
      await press(find.byIcon(Icons.apps_rounded),
          then: find.byType(BottomSheet));
      final Finder part = find.descendant(
          of: find.byType(BottomSheet), matching: find.byIcon(icon));
      await press(part, then: then);
    }

    await app.main();
    FlutterError.onError = (FlutterErrorDetails details) =>
        debugPrint('WRONG ${details.exceptionAsString().split('\n').first}');
    await waitFor(find.byType(LoginScreen));
    camera.start(tester);
    await wait(1800);

    await press(
        find.descendant(
            of: find.byType(PlatformAdminEntryButton),
            matching: find.byType(TextButton)),
        then: find.byType(PlatformAdminSignInScreen));
    final Finder signIn = fieldsOf(PlatformAdminSignInScreen);
    await write(signIn.at(0), _asked['ADMIN_EMAIL']!);
    await write(signIn.at(1), _asked['ADMIN_PASSWORD']!);
    await press(find.text(word('platform_admin_sign_in_button')).last,
        then: find.byType(PlatformAdminSecondFactorScreen));
    camera.note('cut');
    final String code = await codeOfNow();
    camera.note('go on');
    await write(fieldsOf(PlatformAdminSecondFactorScreen), code);
    await press(find.text(word('platform_admin_mfa_verify_button')),
        then: find.byType(PlatformAdminHomeScreen));
    await wait(2500);
    for (final String market in <String>['الإمارات', 'الكويت']) {
      await slideTo(find.descendant(
          of: find.byType(PlatformMarketCard), matching: find.text(market)));
      await wait(1600);
      camera.note('look');
    }
    for (int past = 0; past < 5; past++) {
      await tester.timedDragFrom(_phone.center(const Offset(0, -200)),
          const Offset(0, 560), const Duration(milliseconds: 300));
      await wait(60);
    }
    await wait(500);
    await press(find.text(_market), then: find.byType(PlatformAdminHomeScreen));
    await wait(1800);

    await openPart(Icons.receipt_long_outlined, find.textContaining(_order));
    await press(
        find.descendant(
            of: find.ancestor(
                of: find.textContaining(_order),
                matching: find.byType(PlatformRowWidget)),
            matching: find.text(word('platform_admin_move_order'))),
        then: find.byType(BottomSheet));
    await wait(2200);
    await tester.tapAt(const Offset(196, 30));
    await wait(900);

    await openPart(Icons.shopping_bag_outlined, find.text(_product));
    await press(find.text(_product),
        then: find.text(word('platform_admin_hide_product')));
    await wait(1000);
    await press(find.text(word('platform_admin_hide_product')));
    await agree();
    await waitFor(find.text(word('platform_admin_show_product')));
    await wait(1800);
    await press(find.text(word('platform_admin_show_product')));
    await agree();
    await waitFor(find.text(word('platform_admin_hide_product')));
    await wait(1200);
    await goBack();

    await openPart(Icons.view_carousel_outlined, find.text(_banner));
    await press(find.text(word('platform_admin_change_picture')),
        then: find.byType(PlatformPictureField));
    await wait(1200);
    await press(find.descendant(
        of: find.byType(PlatformPictureField).first,
        matching: find.byWidgetPredicate(
            (Widget widget) => widget is ButtonStyleButton)));
    await wait(1200);
    await press(find.text(word('platform_admin_save_picture')));
    await agree();
    await waitFor(find.text(_banner));
    await wait(1800);
    camera.note('look');

    await openPart(Icons.local_offer_outlined, find.textContaining(_coupon));
    await wait(1800);
    camera.note('look');
    await openPart(Icons.support_agent_outlined, find.textContaining('تجريبي'));
    await wait(2000);
    camera.note('look');

    await openPart(
        Icons.palette_outlined, find.text(word('platform_admin_open_theme')));
    await wait(1200);
    await press(find.text(word('platform_admin_open_theme')),
        then: find.text(word('platform_admin_start_draft')));
    await press(find.text(word('platform_admin_start_draft')));
    await agree();
    await waitFor(find.text(word('platform_admin_open_section')));
    await wait(1500);
    await press(find.text(word('platform_admin_open_section')),
        then: find.byIcon(Icons.edit_outlined));
    await press(find.byIcon(Icons.edit_outlined),
        then: find.byType(PlatformPictureField));
    final Finder picture = find.byWidgetPredicate((Widget widget) =>
        widget is PlatformPictureField &&
        (widget.address ?? '').contains(_pictureOfTheSlide));
    await slideTo(picture);
    await press(
        find.descendant(
            of: picture,
            matching: find.byWidgetPredicate(
                (Widget widget) => widget is ButtonStyleButton)),
        then: find.text(word('platform_admin_picture_from_phone')));
    await wait(900);
    await press(find.text(word('platform_admin_picture_from_phone')));
    await agree();
    await wait(1600);
    final TextEditingController title = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((TextField field) => field.controller!)
        .firstWhere(
            (TextEditingController held) => held.text.startsWith('جمال'));
    await write(
        find.byWidgetPredicate((Widget widget) =>
            widget is TextField && widget.controller == title),
        'جمال يليق بك كل يوم');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await press(find.text(word('platform_admin_save_to_draft')));
    await agree();
    await wait(1500);
    await goBack();
    await goBack();
    await waitFor(find.text(word('platform_admin_look_at_draft')));

    await press(find.byIcon(Icons.arrow_downward_rounded));
    await wait(1200);
    await press(find.text(word('platform_admin_save_order')));
    await agree();
    await wait(1800);
    await slideTo(find.text(word('platform_admin_look_at_draft')));

    await press(find.text(word('platform_admin_look_at_draft')));
    for (int past = 0; past < 200 && opened == null; past++) {
      await wait(50);
    }
    expect(opened, isNotNull,
        reason: 'the app did not hand the preview to the browser of the phone');
    camera.note('browser');
    final ProcessResult seen = await Process.run('sh', <String>[
      '-c',
      '${_asked['BROWSER']} "\$0" "\$1"',
      opened!,
      camera.folder
    ]);
    expect(seen.exitCode, 0, reason: '${seen.stderr}');
    camera.note('back in the app');

    await wait(800);
    await press(find.text(word('platform_admin_undo_step')));
    if (find.byType(Dialog).evaluate().isNotEmpty) await agree();
    await wait(2500);

    await camera.stop();
  }, timeout: const Timeout(Duration(minutes: 20)));
}
