import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/seller_market_grant.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';

import 'support/a_page_with_words.dart';

/// Egypt, Syria, a country that is made up, and a gateway that is made up: a seller works with them on the build they have today.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// As `GET api/v3/seller/seller-center/markets` answers it, with what it must never send and an app must never keep.
  List<Map<String, dynamic>> served() => <Map<String, dynamic>>[
        for (final (String country, String currency, int decimals)
            in <(String, String, int)>[
          ('SA', 'SAR', 2),
          ('AE', 'AED', 2),
          ('EG', 'EGP', 2),
          ('SY', 'SYP', 2),
          ('ZZ', 'ZZD', 3),
        ])
          <String, dynamic>{
            'country': country,
            'currency': currency,
            'currency_decimals': decimals,
            'active': true,
            'is_default': country == 'SA',
            'merchant_account': 'acct-of-the-owner',
          },
      ];

  Future<SellerMarketController> workingWith(List<String>? granted) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'storefront_server_markets':
          OfferedMarket.stored(OfferedMarket.listFromJson(served())),
    });
    final SharedPreferences stored = await SharedPreferences.getInstance();
    final SellerMarketController controller = SellerMarketController(
      marketChoice: SellerMarketChoice(stored, enabled: true),
      onMarketSwitched: () async {},
      storedMarkets: StoredServerMarkets(stored),
    );
    await controller.applyGrant(SellerMarketGrant.fromPrincipal(granted == null
        ? null
        : <String, dynamic>{'allowed_markets': granted}));

    return controller;
  }

  test('a seller sees the markets they were given, each in its own money',
      () async {
    final SellerMarketController controller =
        await workingWith(<String>['EG', 'SY', 'ZZ']);

    expect(<(String?, String?, int?)>[
      for (final MarketScope market in controller.markets)
        (market.countryCode, market.currencyCode, market.decimals),
    ], <(String?, String?, int?)>[
      ('EG', 'EGP', 2),
      ('SY', 'SYP', 2),
      ('ZZ', 'ZZD', 3),
    ]);
  });

  test('a seller who was given one market sees that one', () async {
    final SellerMarketController controller = await workingWith(<String>['AE']);

    expect(controller.markets.map((MarketScope market) => market.countryCode),
        <String>['AE']);
  });

  test('nothing of an account is kept on the phone, were it ever sent', () {
    expect(OfferedMarket.stored(OfferedMarket.listFromJson(served())),
        isNot(contains('acct-of-the-owner')));
  });

  for (final String language in <String>['ar', 'en']) {
    testWidgets(
        'a gateway nobody has heard of is written by its name, $language',
        (WidgetTester tester) async {
      await openWithWords(
          tester,
          Builder(
              builder: (BuildContext context) =>
                  Text(paymentMethodName(context, 'zigzag_pay'))),
          locale: Locale(language));

      expect(find.text('Zigzag Pay'), findsOneWidget);
    });
  }
}
