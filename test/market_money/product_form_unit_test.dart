import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_next_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';

import '../product_form/the_form_of_a_product.dart';
import 'support/money_store.dart';

/// A shop with its amounts in dollars that shows them in riyals, at 3.75 to the dollar.
final Map<String, dynamic> _shop = moneyStoreConfig(
  currencyModel: 'multi_currency',
  symbolPosition: 'left',
  decimals: 2,
  currencies: <Map<String, dynamic>>[
    moneyStoreCurrency(1, r'$', 'USD', 1),
    moneyStoreCurrency(2, 'SR', 'SAR', 3.75),
  ],
);

/// The markets a phone can work in, All Markets among them. None of them may change the money a stored product is priced in.
const List<MarketScope?> _markets = <MarketScope?>[
  null,
  MarketScope.saudiArabia,
  MarketScope.kuwait,
  MarketScope.bahrain
];

/// A product sold in one size, as the list the form is opened from answers it with the money of [unit] beside it.
Product _product(Map<String, dynamic> unit,
        {String option = 'S', String variant = 'S'}) =>
    Product.fromJson(<String, dynamic>{
      'id': 7,
      'name': 'Cream',
      'product_type': 'physical',
      'unit_price': 7.505,
      'purchase_price': 1,
      'discount': 1.255,
      'discount_type': 'flat',
      'shipping_cost': 0.505,
      'tax': 0,
      'tax_model': 'exclude',
      'current_stock': 9,
      'minimum_order_qty': 1,
      'colors_formatted': <Object>[],
      'choice_options': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'choice_1',
          'title': 'Size',
          'options': <String>[option]
        },
      ],
      'attributes': <int>[1],
      'variation': <Map<String, dynamic>>[
        <String, dynamic>{
          'type': variant,
          'price': 2.505,
          'sku': 's',
          'qty': 3
        },
      ],
      ...unit,
    });

/// What the boxes of the form hold once it is open: the price, the discount, the shipping cost and the price of the size, and the unit the discount is
/// offered in.
typedef _Form = ({
  String price,
  String discount,
  String shipping,
  List<String> sizes,
  List<String> pieces,
  Map<String, dynamic> sent,
  String unit
});

Future<_Form> _open(WidgetTester tester, Product? product,
    {MarketScope? market}) async {
  MarketMoney.lookUpWith(
      market == null ? null : () => MarketMoney.forScope(market));

  final FormOfAProduct it = await FormOfAProduct.open(tester,
      product: product,
      shop: _shop,
      page: (ProductDraft draft) => AddProductNextScreen(draft: draft));
  final List<VariantTypeModel> sizes = it.draft.kinds.variantTypeList;

  return (
    price: it.draft.form.unitPriceController.text,
    discount: it.draft.form.discountController.text,
    shipping: it.draft.form.shippingCostController.text,
    sizes: <String>[
      for (final VariantTypeModel size in sizes) size.controller.text
    ],
    pieces: <String>[
      for (final VariantTypeModel size in sizes) size.qtyController.text
    ],
    sent: it.draft.kinds.processVariantData(Get.context!),
    unit: await _moneyOfADiscount(tester, it.draft),
  );
}

/// What stands beside the field of a discount that is an amount.
Future<String> _moneyOfADiscount(
    WidgetTester tester, ProductDraft draft) async {
  draft.form.setDiscountTypeIndex(1, true);
  await tester.pump();

  final Finder field = find.byWidgetPredicate((Widget it) =>
      it is FigureFieldWidget &&
      it.controller == draft.form.discountController);
  final Finder line =
      find.ancestor(of: field, matching: find.byType(Row)).first;

  return tester
      .widget<Text>(find.descendant(of: line, matching: find.byType(Text)).last)
      .data!;
}

/// The form of a product is filled in with the amounts of ONE product, in the money the server names beside them, whichever market the phone works in: what
/// the form shows is what it sends back, and the server stores it as it was typed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => MarketMoney.lookUpWith(null));

  for (final MarketScope? market in _markets) {
    testWidgets(
        'is filled in with the money of its product, on a phone that works in ${market ?? 'no market'}',
        (WidgetTester tester) async {
      final _Form ofKuwait = await _open(
          tester,
          _product(
              <String, dynamic>{'currency': 'KWD', 'currency_decimals': 3}),
          market: market);
      expect(ofKuwait.price, '7.505');
      expect(ofKuwait.discount, '1.255');
      expect(ofKuwait.shipping, '0.505');
      expect(ofKuwait.sizes, <String>['2.505']);
      expect(ofKuwait.unit, 'KWD');

      final _Form ofThePlatform = await _open(
          tester,
          _product(
              <String, dynamic>{'currency': null, 'currency_decimals': null}),
          market: market);
      expect(ofThePlatform.price, '28.14');
      expect(ofThePlatform.discount, '4.71');
      expect(ofThePlatform.shipping, '1.89');
      expect(ofThePlatform.sizes, <String>['9.39']);
      expect(ofThePlatform.unit, 'SR');
    });
  }

  for (final (String option, String variant, String field)
      in <(String, String, String)>[
    ('75 ml', '75ml', '75ml'),
    ('1.5 L', '1.5L', '1_5L'),
  ]) {
    testWidgets(
        'keeps the price and the stock of the size "$option", which the server calls $variant',
        (WidgetTester tester) async {
      final _Form form = await _open(
          tester,
          _product(<String, dynamic>{'currency': 'KWD', 'currency_decimals': 3},
              option: option, variant: variant));

      expect(form.sizes, <String>['2.505']);
      expect(form.pieces, <String>['3']);
      expect(form.sent['qty_$field'], 3);
      expect(form.sent.keys, contains('price_$field'));
      expect(form.sent['sku_$field'], 's',
          reason: 'the code the shop gave this size stays');
      expect(form.sent['choice_options_1'], <String>[option]);
    });
  }

  testWidgets(
      'of a new product is in the money of the market the phone works in',
      (WidgetTester tester) async {
    expect((await _open(tester, null, market: MarketScope.kuwait)).unit, 'KWD');
    expect((await _open(tester, null)).unit, 'SR');
  });
}
