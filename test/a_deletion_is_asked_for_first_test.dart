import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/services/shipping_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/payment_info_screen.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';

class _Shop implements ShopServiceInterface {
  final List<int> deleted = <int>[];

  ApiResponse _answer(Map<String, dynamic> data) =>
      ApiResponse.withSuccess(Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-information'),
          statusCode: 200,
          data: data));

  @override
  Future<dynamic> getPaymentInfoList(int? offset) async =>
      _answer(<String, dynamic>{
        'data': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 7,
            'method_name': 'Second account',
            'method_info': <String, dynamic>{'account_name': 'Shop'},
            'is_active': true,
            'is_default': false
          },
        ],
        'total_size': 1,
        'limit': 10,
        'offset': 1,
      });

  @override
  Future<dynamic> deletePaymentMethod(int id) async {
    deleted.add(id);

    return _answer(<String, dynamic>{});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Shipping implements ShippingServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets('a payout account is deleted after a yes, and stays after a no',
      (WidgetTester tester) async {
    rootBundle.clear();
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Shop service = _Shop();

    await tester.pumpWidget(MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<ShopController>.value(
            value: ShopController(shopServiceInterface: service)),
        ChangeNotifierProvider<ShippingController>.value(
            value: ShippingController(shippingServiceInterface: _Shipping())),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en', 'US'),
        supportedLocales: const <Locale>[Locale('en', 'US')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalization.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate
        ],
        home: const PaymentInfoScreen(),
      ),
    ));
    for (int turn = 0;
        turn < 50 && find.text('Second account').evaluate().isEmpty;
        turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }

    Future<void> answer(String word) async {
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(service.deleted, isEmpty,
          reason: 'nothing is deleted before the answer');
      await tester.tap(find.text(word).last);
      await tester.pumpAndSettle();
    }

    await answer('Cancel');
    expect(service.deleted, isEmpty);

    // The button says what it does, as every question of the app does now.
    await answer('Delete');
    expect(service.deleted, <int>[7]);
    expect(find.text('Second account'), findsNothing);
  });
}
