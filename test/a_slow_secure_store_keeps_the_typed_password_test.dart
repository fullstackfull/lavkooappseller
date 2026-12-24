import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

/// The saved password is read from the phone's secure store, which answers late on a slow phone. What the seller typed meanwhile stays: it was once
/// replaced by the saved password, and by nothing where none was saved, so "sign in" asked for a password that had just been typed.
void main() {
  testWidgets('a password typed before the secure store answers is kept',
      (WidgetTester tester) async {
    final _SlowStore store = _SlowStore(saved: '');
    await _open(tester, store);

    await tester.enterText(find.byType(TextField).at(1), 'typed-by-hand');
    store.answer();
    await tester.pumpAndSettle();

    expect(_password(tester), 'typed-by-hand');
  });

  testWidgets('a saved password still fills an empty field',
      (WidgetTester tester) async {
    final _SlowStore store = _SlowStore(saved: 'saved-before');
    await _open(tester, store);

    store.answer();
    await tester.pumpAndSettle();

    expect(_password(tester), 'saved-before');
  });
}

String _password(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text;

Future<void> _open(WidgetTester tester, _SlowStore store) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(MultiProvider(
    providers: <ChangeNotifierProvider<ChangeNotifier>>[
      ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(authServiceInterface: store)),
      ChangeNotifierProvider<SplashController>(
          create: (_) => _ConfiguredSplash()),
      ChangeNotifierProvider<LocalizationController>(
          create: (_) =>
              LocalizationController(sharedPreferences: preferences)),
      ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(sharedPreferences: preferences)),
    ],
    child: const MaterialApp(
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[_Words()],
      home: Scaffold(body: SingleChildScrollView(child: LoginScreen())),
    ),
  ));
  await tester.pumpAndSettle();
}

class _SlowStore implements AuthServiceInterface {
  _SlowStore({required this.saved});

  final String saved;
  final Completer<void> _read = Completer<void>();

  void answer() => _read.complete();

  @override
  Future<void> primeCredentialCache() => _read.future;

  @override
  String getUserPassword() => saved;

  @override
  String getUserEmail() => '';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ConfiguredSplash extends SplashController {
  _ConfiguredSplash() : super(serviceInterface: _UnusedSplashService());

  @override
  ConfigModel? get configModel => ConfigModel();
}

class _UnusedSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Words extends LocalizationsDelegate<AppLocalization> {
  const _Words();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalization> load(Locale locale) =>
      SynchronousFuture<AppLocalization>(AppLocalization(locale));

  @override
  bool shouldReload(_Words old) => false;
}
