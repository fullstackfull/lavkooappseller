import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/repositories/auth_repository.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

import '../../market_money/support/money_store.dart';
import '../../support/a_page_with_words.dart';
import 'a_server_with_members.dart';

/// The app on one phone, in front of a server that answers from a script: the real sign-in, the real session and the real pages.
class TheAppOfAMember {
  TheAppOfAMember._(this.server, this.store, this.preferences);

  final AServerWithMembers server;
  final AStoreInMemory store;
  final SharedPreferences preferences;

  late final MemberSession session = sessionOver(server, store);
  late final AuthController auth = AuthController(
      authServiceInterface: AuthService(
          authRepoInterface: AuthRepository(
              dioClient: DioClient('https://shop.example.test',
                  Dio()..httpClientAdapter = server,
                  loggingInterceptor: LoggingInterceptor(),
                  sharedPreferences: preferences),
              sharedPreferences: preferences)));

  static Future<TheAppOfAMember> start(WidgetTester tester,
      {AServerWithMembers? server,
      String? token,
      Size size = const Size(390, 844),
      String language = 'ar'}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    LavkooType.readIn(language);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (MethodCall call) async => null);
    final TheAppOfAMember app = TheAppOfAMember._(
        server ?? AServerWithMembers(),
        AStoreInMemory(token),
        await SharedPreferences.getInstance());
    GetIt.instance.registerSingleton<MemberSession>(app.session);
    addTearDown(GetIt.instance.reset);
    if (token != null) await app.session.restore();

    return app;
  }

  Future<void> open(WidgetTester tester, Widget page,
      {String language = 'ar',
      Brightness light = Brightness.light,
      double letters = 1}) async {
    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SR', 'SAR', 1)
          ]),
      shownCurrencyCode: 'SAR',
    );
    await openWithWords(
      tester,
      page,
      locale: language == 'ar'
          ? const Locale('ar', 'SA')
          : const Locale('en', 'US'),
      theme: lavkooTheme(light, languageCode: language),
      builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(letters)),
          child: LavkooGroundWidget(child: child!)),
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<LocalizationController>(
            create: (_) =>
                LocalizationController(sharedPreferences: preferences)),
        ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(sharedPreferences: preferences)),
      ],
    );
    await settle(tester);
  }

  /// Until every answer has come and stands on the page.
  static Future<void> settle(WidgetTester tester) async {
    for (int turn = 0; turn < 12; turn++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  static Iterable<String> words(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((RichText text) => text.text
          .toPlainText()
          .replaceAll(RegExp('[\u2066-\u2069\u200e\u200f]'), '')
          .replaceAll('\u00a0', ' ')
          .trim());
}
