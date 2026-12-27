import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';

class _Shop implements ShopServiceInterface {
  bool isRefused = false;

  dynamic get _answer => isRefused
      ? ApiResponse.withError('This account cannot be changed')
      : ApiResponse.withSuccess(Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-information'),
          statusCode: 200,
          data: <String, dynamic>{}));

  @override
  Future<dynamic> setDefaultPaymentMethod(int id) async => _answer;

  @override
  Future<dynamic> deletePaymentMethod(int id) async => _answer;

  @override
  Future<dynamic> updateConfigStatus(bool status, int id) async => _answer;

  @override
  Future<dynamic> getPaymentInfoList(int? offset) async =>
      ApiResponse.withSuccess(Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-information/list'),
          statusCode: 200,
          data: <String, dynamic>{
            'data': <dynamic>[],
            'total_size': 0,
            'limit': 10,
            'offset': 1
          }));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _Shop service;
  late ShopController shop;

  Future<void> open(WidgetTester tester) async {
    rootBundle.clear();
    service = _Shop();
    shop = ShopController(shopServiceInterface: service);
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      locale: const Locale('en', 'US'),
      supportedLocales: const <Locale>[Locale('en', 'US')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalization.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate
      ],
      home: const Scaffold(body: Text('page')),
    ));
    for (int turn = 0;
        turn < 50 && find.text('page').evaluate().isEmpty;
        turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
  }

  testWidgets('an account made the default is not said to be deleted',
      (WidgetTester tester) async {
    await open(tester);

    await shop.setDefaultPaymentMethod(1);
    await tester.pump();

    expect(find.text('This account is the default now'), findsOneWidget);
    expect(find.text('Payment method deleted successfully'), findsNothing);
  });

  testWidgets('a refusal of the server is told', (WidgetTester tester) async {
    final List<Future<void> Function()> changes = <Future<void> Function()>[
      () => shop.setDefaultPaymentMethod(1),
      () => shop.deletePaymentMethodStatus(1, 0),
      () => shop.updatePaymentMethodStatus(true, 0, 1),
    ];

    for (final Future<void> Function() change in changes) {
      await open(tester);
      service.isRefused = true;
      await change();
      await tester.pump();

      expect(find.text('This account cannot be changed'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
