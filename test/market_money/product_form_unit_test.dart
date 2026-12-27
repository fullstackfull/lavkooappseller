import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/discount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/repository/add_product_repository.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_next_screen.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/services/ai_service_interface.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/category_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import '../flows/support/flow_harness.dart';
import '../flows/support/scripted_adapter.dart';
import '../flows/support/unused_services.dart';
import 'support/money_store.dart';

class _UnusedAiService implements AiServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _UnusedCategoryService implements CategoryServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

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
  FlowHarness.useScreen(tester, size: const Size(1200, 3000));
  MarketMoney.lookUpWith(
      market == null ? null : () => MarketMoney.forScope(market));

  final DioClient client = await FlowHarness.client(ScriptedAdapter(
      (RecordedRequest request) => ScriptedAnswer.json(
          request.path == '/api/v1/attributes'
              ? <Object?>[
                  <String, Object?>{'id': 1, 'name': 'Size'},
                ]
              : <String, Object?>{
                  'images_full_url': <Object?>[],
                  'color_images_full_url': <Object?>[]
                })));
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final AddProductService service = AddProductService(
      shopRepoInterface: AddProductRepository(dioClient: client));
  final AddProductController form =
      AddProductController(shopServiceInterface: service);
  final VariationController sizes =
      VariationController(addProductServiceInterface: service);
  final SplashController splash =
      await loadedSplashController(config: _shop, shownCurrencyCode: 'SAR');

  await splash.getColorList();

  await FlowHarness
      .pump(tester, providers: <ChangeNotifierProvider<ChangeNotifier>>[
    ChangeNotifierProvider<AddProductController>.value(value: form),
    ChangeNotifierProvider<AddProductImageController>(
        create: (_) =>
            AddProductImageController(shopServiceInterface: service)),
    ChangeNotifierProvider<AddProductTaxController>(
        create: (_) =>
            AddProductTaxController(addProductServiceInterface: service)),
    ChangeNotifierProvider<DigitalProductController>(
        create: (_) =>
            DigitalProductController(addProductServiceInterface: service)),
    ChangeNotifierProvider<VariationController>.value(value: sizes),
    ChangeNotifierProvider<SplashController>.value(value: splash),
    ChangeNotifierProvider<AiController>(
        create: (_) => AiController(aiServiceInterface: _UnusedAiService())),
    ChangeNotifierProvider<CategoryController>(create: (_) => _NoCategories()),
    ChangeNotifierProvider<AuthController>(
        create: (_) =>
            AuthController(authServiceInterface: UnusedAuthService())),
    ChangeNotifierProvider<ThemeController>(
        create: (_) => ThemeController(sharedPreferences: preferences)),
    ChangeNotifierProvider<LocalizationController>(
        create: (_) => LocalizationController(sharedPreferences: preferences)),
  ]);
  await tester
      .runAsync(() => sizes.getAttributeList(Get.context!, product, 'en'));
  sizes.generateVariantTypes(Get.context!, product);

  navigatorKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => AddProductNextScreen(
          product: product,
          addProduct: AddProductModel(),
          onTabChanged: (_) {})));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));

  final ProductDiscountTextFieldWidget discount =
      tester.widget(find.byType(ProductDiscountTextFieldWidget));

  return (
    price: form.unitPriceController.text,
    discount: discount.controller!.text,
    shipping: form.shippingCostController.text,
    sizes: sizes.variantTypeList.map((size) => size.controller.text).toList(),
    pieces:
        sizes.variantTypeList.map((size) => size.qtyController.text).toList(),
    sent: sizes.processVariantData(Get.context!),
    unit: discount.currencyMark,
  );
}

class _NoCategories extends CategoryController {
  _NoCategories() : super(categoryServiceInterface: _UnusedCategoryService());

  @override
  List<CategoryModel> get categoryList => <CategoryModel>[];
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
