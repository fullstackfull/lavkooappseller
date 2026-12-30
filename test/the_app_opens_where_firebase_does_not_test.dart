import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/splash/screens/splash_screen.dart';
import 'package:syriacosmeticsmanger/helper/crash_reports.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;

import 'served_world/a_phone_of_the_tests.dart';

const String _crashes = 'app_health_pending_crashes';

Never _refuses() =>
    throw PlatformException(code: 'unavailable', message: 'not on this phone');

/// A phone without the services of Google, or one whose Firebase does not answer.
class _NoFirebase implements TestFirebaseCoreHostApi {
  @override
  Future<CoreInitializeResponse> initializeApp(
          String appName, CoreFirebaseOptions initializeAppRequest) async =>
      _refuses();

  @override
  Future<List<CoreInitializeResponse>> initializeCore() async => _refuses();

  @override
  Future<CoreFirebaseOptions> optionsFromResource() async => _refuses();
}

/// The app asked Crashlytics how it is before its first page. On a phone where Firebase had not started that was an error nobody caught, and
/// telling Crashlytics of it was the next one: the app stayed on its empty first picture. The downloads could keep it there as well.
void main() {
  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(
      'the app opens, and an error it meets later is counted and nothing else',
      (WidgetTester tester) async {
    await beAPhone(binding);
    TestFirebaseCoreHostApi.setUp(_NoFirebase());
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('vn.hunghd/downloader'),
        (MethodCall _) async => _refuses());
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final void Function(FlutterErrorDetails)? ofTheTest = FlutterError.onError;
    final ErrorCallback? unseen = PlatformDispatcher.instance.onError;

    try {
      await app.main();
      // The first page asks the shop, and nobody answers a test. It says so then, and has done with asking: an app that is closed in
      // the middle of a question is another story.
      final Finder saysSo = find.descendant(
          of: find.byType(SplashScreen), matching: find.byType(FilledButton));
      final Stopwatch waited = Stopwatch()..start();
      while (saysSo.evaluate().isEmpty &&
          waited.elapsed < const Duration(minutes: 1)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(Firebase.apps, isEmpty);
      expect(saysSo, findsOneWidget);

      final SharedPreferences kept = await SharedPreferences.getInstance();
      final int before = kept.getInt(_crashes) ?? 0;
      expect(
          PlatformDispatcher.instance.onError!(
              StateError('later'), StackTrace.current),
          isTrue);
      await tester.pump(const Duration(milliseconds: 100));
      expect(kept.getInt(_crashes), before + 1);
    } finally {
      FlutterError.onError = ofTheTest;
      PlatformDispatcher.instance.onError = unseen;
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('where Firebase has started, Crashlytics gets every trace',
      (WidgetTester tester) async {
    await beAPhone(binding);
    final List<MethodCall> told = <MethodCall>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/firebase_crashlytics'),
        (MethodCall call) async {
      told.add(call);

      return <String, Object?>{'isCrashlyticsCollectionEnabled': false};
    });
    await Firebase.initializeApp();
    final void Function(FlutterErrorDetails)? ofTheTest = FlutterError.onError;
    final ErrorCallback? unseen = PlatformDispatcher.instance.onError;

    try {
      await CrashReports.start();
      FlutterError.onError!(
          FlutterErrorDetails(exception: StateError('while drawing')));
      PlatformDispatcher.instance.onError!(
          StateError('while waiting'), StackTrace.current);
      CrashReports.tell(StateError('at the start'), StackTrace.current);
      await tester.pump(const Duration(milliseconds: 100));
    } finally {
      FlutterError.onError = ofTheTest;
      PlatformDispatcher.instance.onError = unseen;
    }

    expect(<Object?>[
      for (final MethodCall one in told)
        if (one.method == 'Crashlytics#recordError')
          (one.arguments as Map<Object?, Object?>)['exception']
    ], <String>[
      'Bad state: while drawing',
      'Bad state: while waiting',
      'Bad state: at the start'
    ]);
  });
}
