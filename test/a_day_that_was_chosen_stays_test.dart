import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';

class _NoCoupons implements CouponServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'leaving the calendar without a choice keeps the day that was chosen',
      (WidgetTester tester) async {
    final CouponController coupon =
        CouponController(couponServiceInterface: _NoCoupons())
          ..startDate = DateTime(2026, 12, 7);
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (BuildContext context) => TextButton(
                onPressed: () => coupon.selectDate('start', context),
                child: const Text('open')))));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Dec 7'), findsOneWidget,
        reason: 'the calendar opens on the day that was chosen');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(coupon.startDate, DateTime(2026, 12, 7));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(coupon.startDate, DateTime(2026, 12, 9));
  });
}
