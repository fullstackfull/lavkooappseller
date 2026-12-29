import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/datasource/local/seller_session_token.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/repository/add_product_repository.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/repositories/auth_repository.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/repositories/product_repository.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';

import 'served_world.dart';

/// The seller app and the platform, with nothing written by hand between them (b:214).
///
/// The shop of the served world holds Saudi Arabia and the Emirates, with a product in each. The seller signs in, chooses a market, reads the
/// list and saves a product, all through the app's own client and repositories; what the server stored is read back through the server.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const int riyadhProduct = 811;
  const int dubaiProduct = 812;

  test('the address of a test is this machine\'s and no other', () async {
    for (final String other in <String>[
      'https://lavkoo.com',
      'http://lavkoo.com',
      'http://127.0.0.1.example.com',
      'https://127.0.0.1'
    ]) {
      expect(ServedWorld.isOfThisMachine(Uri.parse(other)), isFalse,
          reason: other);
    }
    await HttpOverrides.runWithHttpOverrides(() async {
      await expectLater(http.get(Uri.parse('https://lavkoo.com/')),
          throwsA(isA<StateError>()));
    }, OnlyThisMachine());
  });

  testWidgets(
      'a seller who chose the Emirates reads and adds products of the Emirates',
      (WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider<SplashController>(
      create: (_) => _ShopWithBrands(),
      child: MaterialApp(
          navigatorKey: navigatorKey, home: const SizedBox.shrink()),
    ));

    await tester.runAsync(() => ServedWorld.run((String address) async {
          final _SellerApp app = await _SellerApp.signedInAt(address);

          await app.choose(MarketScope.unitedArabEmirates);
          expect(await app.productIds(), <int>[dubaiProduct]);

          await app.add('Added in Dubai');
          expect(await app.productNames(), contains('Added in Dubai'));
          expect(await app.productIds(), hasLength(2));

          await app.choose(MarketScope.saudiArabia);
          expect(await app.productIds(), <int>[riyadhProduct],
              reason: 'the new product is not Saudi Arabia\'s');
        }));
  }, skip: ServedWorld.skipped != null);

  if (ServedWorld.skipped case final String why) {
    // ignore: avoid_print
    print('Skipped: $why');
  }
}

class _SellerApp {
  _SellerApp._(this._preferences, this._client);

  final SharedPreferences _preferences;
  final DioClient _client;

  /// A build with storefronts on, whose seller signs in through the sign-in screen's repository.
  static Future<_SellerApp> signedInAt(String address) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    // Where the app looks up the money of the market it works in, to name it beside the price of a new product.
    GetIt.instance.registerSingleton<SharedPreferences>(preferences);
    addTearDown(GetIt.instance.reset);
    final SellerSessionToken session =
        SellerSessionToken(preferences: preferences);
    await session.prime();
    final DioClient client = DioClient(address, Dio(),
        loggingInterceptor: _Quiet(),
        sharedPreferences: preferences,
        sessionToken: session,
        storefrontsEnabled: true);
    final AuthRepository auth = AuthRepository(
        dioClient: client,
        sharedPreferences: preferences,
        sessionToken: session);

    final ApiResponse answer = await auth.login(
        emailAddress: 'seller-one@example.test',
        password: 'password-of-the-test');
    await auth.saveUserToken(_dataOf(answer)['token'] as String);

    return _SellerApp._(preferences, client);
  }

  Future<void> choose(MarketScope market) async => expect(
      await SellerMarketChoice(_preferences, enabled: true).choose(market),
      isTrue);

  Future<List<int>> productIds() async => <int>[
        for (final Map<String, dynamic> product in await _products())
          product['id'] as int
      ]..sort();

  Future<List<String>> productNames() async => <String>[
        for (final Map<String, dynamic> product in await _products())
          product['name'] as String
      ];

  Future<void> add(String name) async {
    _dataOf(await AddProductRepository(
            dioClient: _client,
            sharedPreferences: _preferences,
            storefrontsEnabled: true)
        .addProduct(
            _product(),
            AddProductModel(
                titleList: <String>[name],
                descriptionList: <String>['<p>$name</p>'],
                languageList: <String?>['en'],
                colorCodeList: <String?>[]),
            <String, dynamic>{},
            <Map<String, dynamic>>[],
            'product.webp',
            'product.webp',
            true,
            false,
            <ColorImage>[],
            <String?>[],
            null,
            null,
            false,
            _client.token));
  }

  Future<List<Map<String, dynamic>>> _products() async {
    final ApiResponse answer = await ProductRepository(
            dioClient: _client, sharedPreferences: _preferences)
        .getSellerProductList(
            sellerId: '1', offset: 1, languageCode: 'en', search: '');

    return ((_dataOf(answer)['products'] as List<dynamic>))
        .cast<Map<String, dynamic>>();
  }

  static Map<String, dynamic> _dataOf(ApiResponse answer) {
    expect(answer.response?.statusCode, 200, reason: '${answer.error}');

    return answer.response!.data as Map<String, dynamic>;
  }

  static Product _product() => Product(
        productType: 'physical',
        code: 'FROMAPP01',
        unit: 'pc',
        categoryIds: <CategoryIds>[CategoryIds(id: '1', position: 0)],
        unitPrice: 25,
        discount: 0,
        discountType: 'flat',
        taxModel: 'exclude',
        taxIds: <int?>[],
        currentStock: 12,
        shippingCost: 0,
        multiplyWithQuantity: 0,
        minimumOrderQty: 1,
      );
}

class _ShopWithBrands extends SplashController {
  _ShopWithBrands() : super(serviceInterface: _NoService());

  @override
  ConfigModel? get configModel => ConfigModel(brandSetting: '1');
}

class _NoService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Quiet extends LoggingInterceptor {
  @override
  Future<void> onRequest(
          RequestOptions options, RequestInterceptorHandler handler) async =>
      handler.next(options);

  @override
  Future<void> onResponse(Response<dynamic> response,
          ResponseInterceptorHandler handler) async =>
      handler.next(response);

  @override
  Future<void> onError(
          DioException err, ErrorInterceptorHandler handler) async =>
      handler.next(err);
}
