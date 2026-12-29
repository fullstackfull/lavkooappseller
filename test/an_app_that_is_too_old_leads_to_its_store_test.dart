import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/update/screen/update_screen.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

const MethodChannel _phone = MethodChannel('plugins.flutter.io/url_launcher');

/// Opens the page with the address the platform published and answers which address the phone was asked to open.
Future<List<String>> _pressUpdate(WidgetTester tester, String store) async {
  final List<String> asked = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_phone,
      (MethodCall call) async {
    if (call.method != 'launch') return true;
    asked.add((call.arguments as Map<Object?, Object?>)['url']! as String);

    return true;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger
      .setMockMethodCallHandler(_phone, null));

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
      'link': store
    },
  };
  final SplashController splash =
      await loadedSplashController(config: config, shownCurrencyCode: 'SAR');

  await openWithWords(
      tester,
      ChangeNotifierProvider<SplashController>.value(
          value: splash, child: const UpdateScreen()),
      locale: const Locale('en', 'US'));
  expect(find.text('Update the app to go on'), findsOneWidget);
  await tester.tap(find.text('Update now'));
  await tester.pump(const Duration(milliseconds: 700));

  return asked;
}

void main() {
  testWidgets('The key opens the page of the store that the platform published',
      (WidgetTester tester) async {
    const String store = 'https://store.test/lavkoo-seller';

    expect(await _pressUpdate(tester, store), <String>[store]);
    expect(find.text('Cannot open the link'), findsNothing);
  });

  testWidgets('A platform that published no page is told in words',
      (WidgetTester tester) async {
    expect(await _pressUpdate(tester, ''), isEmpty);
    expect(find.text('Cannot open the link'), findsOneWidget);
  });
}
