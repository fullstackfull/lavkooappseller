import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/other_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

class _Shop implements ShopServiceInterface {
  @override
  Future<dynamic> getShop() async => answered(<String, dynamic>{
        'id': 3,
        'name': 'Quillaia',
        'rating': 0,
        'stock_limit': 6
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Profile implements ProfileServiceInterface {
  @override
  Future<dynamic> getSellerInfo() async => answered(<String, dynamic>{
        'id': 3,
        'f_name': 'A',
        'l_name': 'B',
        'phone': '+966500000000',
        'pos_status': 1,
        'minimum_order_amount': 75,
        'free_delivery_status': 1,
        'free_delivery_over_amount': 300,
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'the smallest order and the amount of the free delivery open each in its own field',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ShopController shop = ShopController(shopServiceInterface: _Shop());
    final ProfileController profile =
        ProfileController(profileServiceInterface: _Profile());
    await shop.getShopInfo();
    await profile.getSellerInfo();

    await openWithWords(tester,
        Scaffold(body: Builder(builder: (_) => const OtherSetupScreen())),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<ShopController>.value(value: shop),
          ChangeNotifierProvider<ProfileController>.value(value: profile),
          ChangeNotifierProvider<SplashController>.value(
            value: await loadedSplashController(
              config: <String, dynamic>{
                ...moneyStoreConfig(
                    currencyModel: 'single_currency',
                    symbolPosition: 'left',
                    currencies: <Map<String, dynamic>>[
                      moneyStoreCurrency(1, 'SR', 'SAR', 1)
                    ]),
                'minimum_order_amount_status': 1,
                'minimum_order_amount_by_seller': 1,
                'free_delivery_status': 1,
                'free_delivery_responsibility': 'seller',
              },
              shownCurrencyCode: 'SAR',
            ),
          ),
        ]);

    final List<String> fields = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((EditableText field) => field.controller.text)
        .toList();
    expect(fields.take(2), <String>['75.0', '300.0']);
  });
}
