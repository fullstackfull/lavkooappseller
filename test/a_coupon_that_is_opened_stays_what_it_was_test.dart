import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';

class _Customers implements CouponServiceInterface {
  @override
  Future<dynamic> getCouponCustomerList(String search) async =>
      ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: <String, dynamic>{
          'customers': <Map<String, dynamic>>[
            if (search.isEmpty)
              <String, dynamic>{'id': 0, 'f_name': 'All', 'l_name': 'Customer'},
            <String, dynamic>{'id': 62, 'f_name': 'Nour', 'l_name': 'Khayali'},
          ],
        },
      ));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late CouponController coupon;
  setUp(() => coupon = CouponController(couponServiceInterface: _Customers()));

  Future<void> loadCustomers(WidgetTester tester, String search) async {
    await tester.pumpWidget(const SizedBox());
    await coupon.getCouponCustomerList(
        tester.element(find.byType(SizedBox)), search);
  }

  testWidgets('a coupon of ten in the hundred for one customer opens as that',
      (WidgetTester tester) async {
    final DateTime start = DateTime(2026, 12, 27), end = DateTime(2026, 12, 31);
    coupon.openForm(Coupons(
      couponType: 'discount_on_purchase',
      discountType: 'percentage',
      customerId: 62,
      startDate: start.toUtc().toIso8601String(),
      expireDate: end.toUtc().toIso8601String(),
    ));
    await loadCustomers(tester, '');

    expect(coupon.discountTypeName, 'percentage');
    expect(coupon.selectedCustomerIdForCoupon, 62);
    expect(coupon.searchCustomerController.text, 'Nour Khayali');
    expect(coupon.startDate, start);
    expect(coupon.endDate, end);
    expect(coupon.startDate!.isUtc, isFalse,
        reason: 'the day is written in the hour of the phone');
  });

  testWidgets(
      'a coupon for free delivery opens as that, and a new one after it starts afresh',
      (WidgetTester tester) async {
    coupon.openForm(Coupons(couponType: 'free_delivery', customerId: 62));
    expect(coupon.selectedCouponType, 'free_delivery');

    coupon.clearCouponData();
    expect(coupon.selectedCouponType, 'discount_on_purchase');
    expect(coupon.discountTypeName, 'amount');
    expect(coupon.selectedCustomerIdForCoupon, 0);
    expect(
        coupon.searchCustomerController.text, CouponController.everyCustomer);
    expect(coupon.startDate, isNull);
  });

  testWidgets('looking for a customer chooses nobody',
      (WidgetTester tester) async {
    coupon.clearCouponData();
    await loadCustomers(tester, 'Nour');
    expect(coupon.selectedCustomerIdForCoupon, 0);
  });
}
