import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/info_item_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

void main() {
  Map<String, dynamic> wallet({List<String>? currencies}) => <String, dynamic>{
        'id': 1,
        'total_earning': 38111.6,
        'withdrawn': 0,
        'commission_given': 0,
        'pending_withdraw': 0,
        'delivery_charge_earned': 0,
        'collected_cash': 0,
        'total_tax_collected': 0,
        if (currencies != null) 'currencies': currencies,
      };

  Future<void> open(WidgetTester tester, Map<String, dynamic>? wallet) async {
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
      Scaffold(
          body: InfoItemWidget(
              seller: ProfileInfoModel(
                  wallet: wallet == null ? null : Wallet.fromJson(wallet)))),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SplashController>.value(value: splash)
      ],
    );
  }

  Iterable<String> written(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((Text text) => (text.data ?? text.textSpan?.toPlainText() ?? '')
          .replaceAll(RegExp('[\u2066-\u2069\u200e\u200f\u00a0]'), ' ')
          .trim());

  testWidgets('a balance of dirhams is never written as riyals',
      (WidgetTester tester) async {
    await open(tester, wallet(currencies: <String>['AED']));
    expect(written(tester),
        contains(allOf(contains('AED'), contains('38,111.60'))));
    expect(written(tester), everyElement(isNot(contains('SR'))));
  });

  testWidgets('riyals and dirhams added together say that they are',
      (WidgetTester tester) async {
    await open(tester, wallet(currencies: <String>['AED', 'SAR']));
    expect(written(tester), contains('38,111.60'));
    expect(written(tester), contains(contains('AED + SAR')));
  });

  testWidgets('a platform that does not name the money is written as before',
      (WidgetTester tester) async {
    await open(tester, wallet());
    expect(written(tester),
        contains(allOf(contains('SR'), contains('38,111.60'))));
  });

  testWidgets('a balance the platform keeps back is not shown as nothing',
      (WidgetTester tester) async {
    await open(tester, null);
    expect(written(tester), contains('—'));
    expect(written(tester), everyElement(isNot(contains('0.00'))));
  });
}
