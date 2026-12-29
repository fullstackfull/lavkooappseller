import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/update/screen/update_screen.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

const String _ownPage =
    'https://play.google.com/store/apps/details?id=${AppConstants.androidApplicationId}';

List<String> _stores({String? android, String? ios, bool onAnIphone = false}) {
  PlatformVersion published(String? link) =>
      PlatformVersion(status: 1, version: '14.1', link: link);

  return UpdateScreen.storesOf(
      SellerAppVersionControl(
          forAndroid: published(android), forIos: published(ios)),
      isIos: onAnIphone,
      isAndroid: !onAnIphone);
}

/// A platform that asks for a newer app and leaves the address of it empty, as it is delivered, held the seller at the door: the button said
/// that it cannot open the link, and there was no other one.
void main() {
  test('the page the platform published comes first, without the blanks', () {
    expect(_stores(android: ' https://store.test/seller\n'),
        <String>['https://store.test/seller', _ownPage]);
    expect(_stores(ios: 'https://store.test/iphone', onAnIphone: true),
        <String>['https://store.test/iphone']);
  });

  test('without one, Android goes to the page of this app in Google Play', () {
    for (final String? none in <String?>[null, '', '  ']) {
      expect(_stores(android: none, ios: 'https://store.test/iphone'),
          <String>[_ownPage]);
      expect(
          _stores(android: 'https://store.test/a', ios: none, onAnIphone: true),
          isEmpty);
    }
    expect(UpdateScreen.storesOf(null, isIos: false, isAndroid: true),
        <String>[_ownPage]);
  });

  test('and that page is the one of the id the app is built with', () {
    expect(
        RegExp(r'applicationId\s*=\s*"([^"]+)"')
            .firstMatch(
                File('android/app/build.gradle.kts').readAsStringSync())!
            .group(1),
        AppConstants.androidApplicationId);
  });

  testWidgets('an address nothing opens is told in words',
      (WidgetTester tester) async {
    const MethodChannel launcher =
        MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        launcher,
        (MethodCall _) async =>
            throw PlatformException(code: 'ACTIVITY_NOT_FOUND'));
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, null));
    final Map<String, dynamic> config = moneyStoreConfig(
        currencyModel: 'single_currency',
        symbolPosition: 'left',
        currencies: <Map<String, Object?>>[
          moneyStoreCurrency(1, 'SR', 'SAR', 1),
        ]);
    config['seller_app_version_control'] = <String, Object?>{
      'for_android': <String, Object?>{
        'status': 1,
        'version': '99.0',
        'link': 'https://store.test/seller'
      },
    };
    await openWithWords(
        tester,
        ChangeNotifierProvider<SplashController>.value(
            value: await loadedSplashController(
                config: config, shownCurrencyCode: 'SAR'),
            child: const UpdateScreen()),
        locale: const Locale('en', 'US'));

    await tester.tap(find.text('Update now'));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Cannot open the link'), findsOneWidget);
  });
}
