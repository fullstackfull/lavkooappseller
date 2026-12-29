import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

import '../market_money/support/money_store.dart';
import 'a_page_with_words.dart';

/// Opens [page] on a phone of a shop that counts in riyals, in the words of [locale], with nothing on it
/// that takes time.
Future<void> openInTheShop(
  WidgetTester tester,
  WidgetBuilder page, {
  required List<SingleChildWidget> providers,
  double width = 390,
  double height = 1400,
  Brightness brightness = Brightness.dark,
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height);
  addTearDown(tester.view.reset);

  final SplashController riyals = await loadedSplashController(
    config: moneyStoreConfig(
        currencyModel: 'single_currency',
        symbolPosition: 'left',
        currencies: <Map<String, Object?>>[
          moneyStoreCurrency(1, 'SR', 'SAR', 1),
          moneyStoreCurrency(2, r'$', 'USD', 1),
        ]),
    shownCurrencyCode: 'SAR',
  );

  await openWithWords(
    tester,
    Builder(
      builder: (BuildContext context) => Theme(
        data: lavkooTheme(brightness, languageCode: locale.languageCode),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Scaffold(body: Builder(builder: page)),
        ),
      ),
    ),
    locale: locale,
    providers: <SingleChildWidget>[
      ChangeNotifierProvider<SplashController>.value(value: riyals),
      ...providers,
    ],
  );
}
