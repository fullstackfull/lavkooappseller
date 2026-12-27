import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/helper/validation_helper.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/a_page_with_words.dart';

class _Orders implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Coupons implements CouponServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Till implements CartServiceInterface {
  @override
  Future<dynamic> getCustomerList(String type) => _people;

  @override
  Future<dynamic> customerSearch(String name) => _people;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final Future<Object> _people = Future<Object>.value(answered(<String, dynamic>{
  'customers': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 11,
      'f_name': 'Rana',
      'l_name': 'One',
      'phone': '+966500000011'
    },
    <String, dynamic>{
      'id': 12,
      'f_name': 'Sami',
      'l_name': 'Two',
      'phone': '+966500000012'
    },
  ],
}));

void main() {
  testWidgets(
      'the last customer of the list can be chosen for the filter, and the till keeps its own',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final OrderController orders =
        OrderController(orderServiceInterface: _Orders());
    final CustomerController people =
        CustomerController(cartServiceInterface: _Till());
    await openWithWords(
        tester,
        Builder(
            builder: (BuildContext context) => TextButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const CustomerSearchScreen(
                              fromOrderFilter: true))),
                  child: const Text('open'),
                )),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<ThemeController>.value(
              value: ThemeController(
                  sharedPreferences: await SharedPreferences.getInstance())),
          ChangeNotifierProvider<OrderController>.value(value: orders),
          ChangeNotifierProvider<CustomerController>.value(value: people),
          ChangeNotifierProvider<CouponController>.value(
              value: CouponController(couponServiceInterface: _Coupons())),
          ChangeNotifierProvider<CartController>.value(
              value: CartController(cartServiceInterface: _Till())),
        ]);
    people.setCustomerInfo(77, 'Buyer At The Till', '+966500000077', false, 5);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sami Two'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(orders.filterModel.selectedCustomerId, '12');
    expect(orders.customerOfTheFilter, 'Sami Two');
    expect(ValidationHelper.canOrderFilter(orders.filterModel), isTrue);
    expect(people.customerId, 77);
    expect(people.customerSelectedName, 'Buyer At The Till');
  });
}
