import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/repository/add_product_repository.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/services/ai_service_interface.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/category_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../flows/support/flow_harness.dart';
import '../flows/support/scripted_adapter.dart';
import '../market_money/support/money_store.dart';
import '../support/a_page_with_words.dart';

const String attributesPath = '/api/v1/attributes';

/// A shop that writes in English and Arabic and counts in riyals.
Map<String, dynamic> get aShopInTwoLanguages => <String, dynamic>{
      ...moneyStoreConfig(
        currencyModel: 'single_currency',
        symbolPosition: 'left',
        decimals: 2,
        currencies: <Map<String, dynamic>>[
          moneyStoreCurrency(1, 'SR', 'SAR', 1),
        ],
      ),
      'unit': <String>['pc', 'ml'],
      'language': <Map<String, String>>[
        <String, String>{'code': 'en', 'name': 'english'},
        <String, String>{'code': 'sa', 'name': 'Arabic'},
      ],
    };

/// What the server answers where a test says nothing else: one attribute, no taxes, no pictures, and yes to every save.
ScriptedAnswer theUsualAnswer(RecordedRequest request) =>
    ScriptedAnswer.json(switch (request.path) {
      attributesPath => <Object?>[
          <String, Object?>{'id': 1, 'name': 'Size'},
        ],
      AppConstants.getTaxVatList => <Object?>[],
      _ => <String, Object?>{
          'images_full_url': <Object?>[],
          'color_images_full_url': <Object?>[],
          'message': 'Saved',
        },
    });

/// The form of a product as the app builds it, over a shop and a server that stand in the test.
class FormOfAProduct {
  FormOfAProduct._(this.server, this.draft);

  final ScriptedAdapter server;
  final ProductDraft draft;

  /// Opens [page] on the draft of [product], or of a new one.
  static Future<FormOfAProduct> open(
    WidgetTester tester, {
    required Widget Function(ProductDraft draft) page,
    Product? product,
    bool isCopy = false,
    Map<String, dynamic>? shop,
    ScriptedServer answers = theUsualAnswer,
    List<Map<String, Object?>> categories = const <Map<String, Object?>>[],
    Size size = const Size(1200, 3000),
  }) async {
    FlowHarness.useScreen(tester, size: size);

    final ScriptedAdapter server = ScriptedAdapter(answers);
    final DioClient client = await FlowHarness.client(server);
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final AddProductService service = AddProductService(
        shopRepoInterface: AddProductRepository(dioClient: client));
    final SplashController splash = await loadedSplashController(
        config: shop ?? aShopInTwoLanguages, shownCurrencyCode: 'SAR');
    await splash.getColorList();

    await FlowHarness
        .pump(tester, providers: <ChangeNotifierProvider<ChangeNotifier>>[
      ChangeNotifierProvider<AddProductController>(
          create: (_) => AddProductController(shopServiceInterface: service)),
      ChangeNotifierProvider<AddProductImageController>(
          create: (_) =>
              AddProductImageController(shopServiceInterface: service)),
      ChangeNotifierProvider<AddProductTaxController>(
          create: (_) =>
              AddProductTaxController(addProductServiceInterface: service)),
      ChangeNotifierProvider<DigitalProductController>(
          create: (_) =>
              DigitalProductController(addProductServiceInterface: service)),
      ChangeNotifierProvider<VariationController>(
          create: (_) =>
              VariationController(addProductServiceInterface: service)),
      ChangeNotifierProvider<SplashController>.value(value: splash),
      ChangeNotifierProvider<AiController>(
          create: (_) => AiController(aiServiceInterface: _UnusedAiService())),
      ChangeNotifierProvider<CategoryController>(
          create: (_) => CategoryController(
              categoryServiceInterface: _Categories(categories))),
      ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(authServiceInterface: _SignedIn())),
      ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(sharedPreferences: preferences)),
      ChangeNotifierProvider<LocalizationController>(
          create: (_) =>
              LocalizationController(sharedPreferences: preferences)),
    ]);

    final ProductDraft draft =
        ProductDraft.of(Get.context!, original: product, isCopy: isCopy);
    addTearDown(draft.dispose);
    await tester.runAsync(() => draft.load(Get.context!));

    navigatorKey.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => page(draft)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    return FormOfAProduct._(server, draft);
  }

  /// Sends the product and gives back the fields the server was asked to store. An accepted product leads to the list of
  /// the products, which needs the rest of the app, so nothing is drawn after it.
  Future<Map<String, Object?>> save(WidgetTester tester) async {
    server.requests.clear();
    await tester.runAsync(() => draft.send(Get.context!));

    return server.requests
        .lastWhere(
            (RecordedRequest request) => request.path.contains('/products/'))
        .fields;
  }
}

class _Categories implements CategoryServiceInterface {
  _Categories(this._all);

  final List<Map<String, Object?>> _all;

  @override
  Future<dynamic> getCategoryList(String languageCode) async => answered(_all);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _SignedIn implements AuthServiceInterface {
  @override
  String getUserToken() => FlowHarness.sessionToken;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _UnusedAiService implements AiServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
