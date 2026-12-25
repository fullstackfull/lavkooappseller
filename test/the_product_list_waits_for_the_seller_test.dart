import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'market_selector/support/harness.dart';

ApiResponse _answer(dynamic body) => ApiResponse.withSuccess(
      Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: body,
      ),
    );

/// Answers who the seller is only when the test says so, as a slow connection does.
class _SlowProfile extends Fake implements ProfileServiceInterface {
  int asked = 0;
  final List<Completer<ApiResponse>> _waiting = <Completer<ApiResponse>>[];

  @override
  Future<dynamic> getSellerInfo() {
    asked++;
    _waiting.add(Completer<ApiResponse>());

    return _waiting.last.future;
  }

  void answer() {
    for (final Completer<ApiResponse> request in _waiting) {
      request.complete(_answer(<String, dynamic>{'id': 7, 'pos_status': 1}));
    }
    _waiting.clear();
  }
}

class _Products extends Fake implements ProductServiceInterface {
  final List<String> sellersAsked = <String>[];

  @override
  Future<dynamic> getBrandList(String languageCode) async =>
      _answer(<dynamic>[]);

  @override
  Future<dynamic> getSellerProductList({
    required String sellerId,
    required int offset,
    required String languageCode,
    required String search,
    FilterModel? filterModel,
  }) async {
    sellersAsked.add(sellerId);

    return _answer(<String, dynamic>{
      'total_size': 0,
      'limit': 20,
      'offset': 1,
      'products': <dynamic>[],
    });
  }
}

/// A seller who opens the products before the app has heard who they are was asked for as `products/null/all-products`, which the server
/// refuses, and the list stayed empty for as long as the app was open.
void main() {
  late _SlowProfile profile;
  late _Products products;
  late ProfileController seller;

  Future<void> open(WidgetTester tester, {required Widget screen}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    profile = _SlowProfile();
    products = _Products();
    seller = ProfileController(profileServiceInterface: profile);

    MarketHarness.useScreen(tester, MarketHarness.phone);
    await tester.pumpWidget(
      await MarketHarness.app(
        tester,
        providers: [
          ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(sharedPreferences: preferences),
          ),
          ChangeNotifierProvider<LocalizationController>(
            create: (_) =>
                LocalizationController(sharedPreferences: preferences),
          ),
          ChangeNotifierProvider<ProductController>(
            create: (_) => ProductController(productServiceInterface: products),
          ),
          ChangeNotifierProvider<ProfileController>.value(value: seller),
        ],
        home: screen,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets(
    'asks for the products once the seller is known, and for nobody before',
    (WidgetTester tester) async {
      await open(tester, screen: const ProductListMenuScreen(isTab: true));

      expect(products.sellersAsked, isEmpty);
      expect(find.byType(OrderShimmer), findsOneWidget);

      unawaited(seller.getSellerInfo());
      profile.answer();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));

      expect(products.sellersAsked, <String>['7']);
      expect(find.byType(OrderShimmer), findsNothing);
    },
  );

  testWidgets('asks who the seller is when a notification opened it', (
    WidgetTester tester,
  ) async {
    await open(
      tester,
      screen: const ProductListMenuScreen(fromNotification: true),
    );

    expect(profile.asked, 1);
    expect(products.sellersAsked, isEmpty);

    profile.answer();
    await tester.pump(const Duration(milliseconds: 100));
    profile.answer();
    await tester.pump(const Duration(seconds: 1));

    expect(products.sellersAsked, <String>['7']);
  });

  testWidgets('asks at once when the seller is already known', (
    WidgetTester tester,
  ) async {
    await open(tester, screen: const SizedBox.shrink());
    unawaited(seller.getSellerInfo());
    profile.answer();
    await tester.pump();

    unawaited(
      Navigator.of(tester.element(find.byType(SizedBox).first)).push(
        MaterialPageRoute<void>(builder: (_) => const ProductListMenuScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(products.sellersAsked, <String>['7']);
  });
}
