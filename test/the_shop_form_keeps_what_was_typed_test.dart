import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_update_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'market_money/support/money_store.dart';

class _Shop implements ShopServiceInterface {
  ShopModel? sent;

  @override
  Future<dynamic> getShop() async =>
      ApiResponse.withSuccess(Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/shop'),
          statusCode: 200,
          data: <String, dynamic>{
            'id': 3,
            'name': 'Quillaia',
            'contact': '+966550000002',
            'address': 'Building 1',
            'rating': 0
          }));

  @override
  Future<dynamic> updateShop(ShopModel userInfoModel, File? file,
      XFile? shopBanner, XFile? secondaryBanner, XFile? offerBanner,
      {String? minimumOrderAmount,
      String? freeDeliveryStatus,
      String? freeDeliveryOverAmount,
      String? taxIdentificationNumber,
      String? tinExpireDate,
      String? stockLimit,
      XFile? tinCertificate}) async {
    sent = userInfoModel;

    return http.StreamedResponse(const Stream<List<int>>.empty(), 500);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoAuth implements AuthServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// The form was filled anew each time anything of the shop spoke, so that choosing a dial code wiped the name just typed; and the code stood at
/// Bangladesh beside a number that already carried its own, and was never sent.
void main() {
  late _Shop service;
  late ShopController shop;

  setUp(rootBundle.clear);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    service = _Shop();
    shop = ShopController(shopServiceInterface: service);
    await shop.getShopInfo();
    final SplashController splash =
        await loadedSplashController(config: <String, dynamic>{
      ...moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SR', 'SAR', 1)
          ]),
      'country_code': 'SA',
    }, shownCurrencyCode: 'SAR');

    await tester.pumpWidget(MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<ShopController>.value(value: shop),
        ChangeNotifierProvider<ThemeController>.value(
            value: ThemeController(
                sharedPreferences: await SharedPreferences.getInstance())),
        ChangeNotifierProvider<AuthController>.value(
            value: AuthController(authServiceInterface: _NoAuth())),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en', 'US'),
        supportedLocales: const <Locale>[Locale('en', 'US')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalization.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate
        ],
        // The letters of a test are as wide as they are high.
        builder: (BuildContext context, Widget? child) =>
            MediaQuery.withClampedTextScaling(
                maxScaleFactor: 0.5, child: child!),
        home: const ShopUpdateScreen(),
      ),
    ));
    for (int turn = 0;
        turn < 50 && find.byType(TextFormField).evaluate().isEmpty;
        turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Finder field(String text) => find.widgetWithText(TextFormField, text);

  testWidgets(
      'a name just typed stays when the shop speaks, and the number goes out with the dial code chosen beside it',
      (WidgetTester tester) async {
    await open(tester);

    expect(shop.countryDialCode, '+966');
    expect(field('550000002'), findsOneWidget);

    await tester.enterText(field('Quillaia'), 'Quillaia II');
    shop.setCountryCode('+971');
    await tester.pump();

    expect(field('Quillaia II'), findsOneWidget);

    await tester.enterText(field('550000002'), '501112222');
    shop.setCountryCode('+971');
    await tester.pump();
    await tester.tap(find.text('Save changes').last);
    await tester.pump();

    expect(service.sent?.contact, '+971501112222');
  });

  testWidgets('a number nobody can call is not kept',
      (WidgetTester tester) async {
    await open(tester);

    await tester.enterText(field('550000002'), '12');
    await tester.tap(find.text('Save changes').last);
    await tester.pump();

    expect(service.sent, isNull);
    expect(find.text('Phone number is not valid'), findsOneWidget);
  });
}
