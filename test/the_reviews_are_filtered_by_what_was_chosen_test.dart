import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/services/review_service_interface.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_filter_bottom_sheet_widget.dart';

import 'support/a_page_with_words.dart';

class _Reviews implements ReviewServiceInterface {
  final List<List<Object?>> asked = <List<Object?>>[];

  @override
  Future<dynamic> filterProductReviewList(
      int? productId, String? customerId, int status, String? from, String? to,
      {String? search}) async {
    asked.add(<Object?>[productId, customerId, status, from, to]);
    return answered(<String, dynamic>{'reviews': <Object>[], 'total_size': 0});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Products implements ProductServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Coupons implements CouponServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _Reviews reviews;
  late CouponController coupons;

  Future<void> open(WidgetTester tester) async {
    reviews = _Reviews();
    coupons = CouponController(couponServiceInterface: _Coupons());
    await openWithWords(
      tester,
      Scaffold(
        body: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const ReviewFilterBottomSheetWidget()),
            child: const Text('open'),
          ),
        ),
      ),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<ProductReviewController>(
            create: (_) =>
                ProductReviewController(reviewServiceInterface: reviews)),
        ChangeNotifierProvider<ProductController>(
            create: (_) =>
                ProductController(productServiceInterface: _Products())),
        ChangeNotifierProvider<CouponController>.value(value: coupons),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'a state chosen alone is asked for every customer, not for one called "all"',
      (WidgetTester tester) async {
    await open(tester);

    await tester.tap(find.text('غير مفعّل'));
    await tester.pump();
    await tester.tap(find.text('تطبيق الفلتر'));
    await tester.pumpAndSettle();

    expect(reviews.asked, <List<Object?>>[
      <Object?>[0, null, 0, null, null],
    ]);
  });

  testWidgets('a customer chosen alone is enough to filter by',
      (WidgetTester tester) async {
    await open(tester);
    coupons.setCustomerInfo(41, 'Huda Mithali', true);

    await tester.tap(find.text('تطبيق الفلتر'));
    await tester.pumpAndSettle();

    expect(reviews.asked, <List<Object?>>[
      <Object?>[0, '41', 3, null, null],
    ]);
  });
}
