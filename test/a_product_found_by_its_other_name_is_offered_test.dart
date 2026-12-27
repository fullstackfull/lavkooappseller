import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/services/clearance_sale_service_interface.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_search_suggestion_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

class _Sale implements ClearanceSaleServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getSellerProductList
          ? Future<Object?>.value(answered(<String, Object?>{
              'total_size': 1,
              'limit': 10,
              'offset': 1,
              'products': <Object>[
                <String, Object?>{
                  'id': 53,
                  'name': 'قناع للشعر ماء الورد',
                  'request_status': 1,
                  'unit_price': 10,
                  'purchase_price': 5,
                  'tax': 0,
                  'discount': 0,
                  'current_stock': 5,
                  'images': <Object>[],
                  'reviews_count': 0
                },
              ],
            }))
          : throw UnimplementedError();
}

class _Profile implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'a product the server found by its English name is offered under its Arabic one',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: SearchSuggestion()),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SplashController>.value(
            value: await loadedSplashController(
              config: moneyStoreConfig(
                  currencyModel: 'single_currency',
                  symbolPosition: 'left',
                  currencies: <Map<String, dynamic>>[
                    moneyStoreCurrency(1, 'SR', 'SAR', 1)
                  ]),
              shownCurrencyCode: 'SAR',
            ),
          ),
          ChangeNotifierProvider<ClearanceSaleController>(
              create: (_) =>
                  ClearanceSaleController(chatServiceInterface: _Sale())),
          ChangeNotifierProvider<ProfileController>(
              create: (_) =>
                  ProfileController(profileServiceInterface: _Profile())),
        ]);

    await tester.enterText(find.byType(TextFormField), 'rose');
    await tester.pumpAndSettle();

    expect(find.textContaining('قناع للشعر'), findsWidgets);
  });
}
