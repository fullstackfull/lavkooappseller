import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import 'support/a_page_with_words.dart';

class _CartService implements CartServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<CartController> _bill(WidgetTester tester, {required int stock}) async {
  await openWithWords(tester, const Scaffold());
  final CartController till =
      CartController(cartServiceInterface: _CartService())..resetUserCard();
  till.currentCartModel!
    ..cart = <CartModel>[
      CartModel(
          100,
          0,
          1,
          0,
          '',
          null,
          null,
          null,
          Product(
              id: 1,
              name: 'Cream',
              productType: 'physical',
              currentStock: stock,
              tax: 0,
              taxModel: 'exclude'),
          'exclude')
    ]
    ..couponAmount = 15
    ..extraDiscount = 10;

  return till;
}

void main() {
  for (final (String name, bool isIncrement, int stock) in <(
    String,
    bool,
    int
  )>[('less than one', false, 5), ('more than there are', true, 1)]) {
    testWidgets(
        'a step to $name is refused and the coupon and the discount stay on the bill',
        (WidgetTester tester) async {
      final CartController till = await _bill(tester, stock: stock);

      till.setQuantity(navigatorKey.currentContext!, isIncrement, 0,
          showToaster: true);
      await tester.pump(const Duration(milliseconds: 500));

      expect(till.currentCartModel!.cart!.single.quantity, 1);
      expect(till.currentCartModel!.couponAmount, 15);
      expect(till.currentCartModel!.extraDiscount, 10);
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });
  }

  testWidgets(
      'a step that is taken asks for the coupon and the discount again, as they were counted from the old total',
      (WidgetTester tester) async {
    final CartController till = await _bill(tester, stock: 5);

    till.setQuantity(navigatorKey.currentContext!, true, 0, showToaster: true);

    expect(till.currentCartModel!.cart!.single.quantity, 2);
    expect(till.currentCartModel!.couponAmount, 0);
    expect(till.currentCartModel!.extraDiscount, 0);
    expect(till.amount, 200);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
