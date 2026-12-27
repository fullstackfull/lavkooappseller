import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';

ApiResponse _answered(Object data) => ApiResponse.withSuccess(Response<dynamic>(
    requestOptions: RequestOptions(path: '/'), statusCode: 200, data: data));

class _AuthService implements AuthServiceInterface {
  @override
  Future<dynamic> login({String? emailAddress, String? password}) async =>
      _answered(<String, String>{'token': 'next'});

  @override
  Future<dynamic> updateToken() async => _answered(const <String, Object>{});

  @override
  bool isLoggedIn() => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OrderService implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(_answered(<String, Object>{
        'total_size': 1,
        'limit': 10,
        'offset': 1,
        'orders': <Map<String, Object>>[
          <String, Object>{
            'id': 124002,
            'order_status': 'delivered',
            'payment_status': 'paid'
          },
        ],
      }));
}

void main() {
  testWidgets(
      'the orders of the shop that signed out are gone when another shop signs in',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final AuthController auth =
        AuthController(authServiceInterface: _AuthService());
    final OrderController orders =
        OrderController(orderServiceInterface: _OrderService());
    await tester.pumpWidget(MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<OrderController>.value(value: orders),
        ChangeNotifierProvider<LocalizationController>(
            create: (_) =>
                LocalizationController(sharedPreferences: preferences)),
      ],
      child: MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
    ));
    await orders.getOrderList(null, 1, 'all', null);
    expect(orders.orderModel?.orders, hasLength(1));

    await auth.login(navigatorKey.currentContext!,
        emailAddress: 'next@example.test', password: 'typed');

    expect(orders.orderModel, isNull);
  });
}
