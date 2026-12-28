import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/single_child_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/barcode_scan_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/place_order_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import '../support/a_page_of_the_shop.dart';

/// The server behind the counter: it answers a question about the tax when the test says so, and writes down each sale.
class _Counter implements CartServiceInterface {
  final List<Completer<ApiResponse>> questions = <Completer<ApiResponse>>[];
  final List<PlaceOrderBody> sales = <PlaceOrderBody>[];
  List<TemporaryCartListModel> stored = <TemporaryCartListModel>[];

  static ApiResponse says(int status, Object data) =>
      ApiResponse.withSuccess(Response<Object>(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: data));

  @override
  Future<dynamic> getTaxAmount(PlaceOrderBody? placeOrderBody) {
    questions.add(Completer<ApiResponse>());

    return questions.last.future;
  }

  @override
  Future<dynamic> placeOrder(PlaceOrderBody placeOrderBody,
      {String? idempotencyKey}) async {
    sales.add(placeOrderBody);

    return says(200, <String, Object>{'message': 'not today'});
  }

  @override
  void addToCartList(List<TemporaryCartListModel> cartProductList) =>
      stored = cartProductList;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late _Counter server;
  late CartController till;
  late CustomerController customers;

  CartModel of(int id, String name, double price, {int quantity = 1}) =>
      CartModel.of(
          Product(
              id: id,
              name: name,
              unitPrice: price,
              productType: 'physical',
              currentStock: 50,
              discount: 0,
              discountType: 'flat',
              tax: 0,
              taxModel: 'exclude'),
          quantity: quantity);

  Future<void> openTheBill(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    server = _Counter();
    till = CartController(cartServiceInterface: server)..resetUserCard();
    customers = CustomerController(cartServiceInterface: server);
    final OfflineSalesController outbox = OfflineSalesController(
        cartServiceInterface: server,
        sharedPreferences: await SharedPreferences.getInstance(),
        hasSession: () => true,
        signedInSellerId: () => 'seller-1');

    await openInTheShop(
      tester,
      (_) => const PosScreen(),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<CartController>.value(value: till),
        ChangeNotifierProvider<CustomerController>.value(value: customers),
        ChangeNotifierProvider<CouponDiscountController>(
            create: (_) =>
                CouponDiscountController(cartServiceInterface: server)),
        ChangeNotifierProvider<BarcodeScanController>(
            create: (_) => BarcodeScanController(cartServiceInterface: server)),
        ChangeNotifierProvider<OfflineSalesController>.value(value: outbox),
      ],
    );
  }

  Future<void> put(WidgetTester tester, CartModel line) async {
    till.addToCart(navigatorKey.currentContext!, line);
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// The server prices and taxes the goods it was asked about.
  Future<void> answer(WidgetTester tester, int question, int product,
      {required double tax}) async {
    server.questions[question].complete(_Counter.says(200, <String, Object>{
      'total_tax_amount': tax,
      'modified_cart': <Object>[
        <String, Object>{'id': product, 'price': 100, 'quantity': 1},
      ],
    }));
    await tester.pump();
  }

  testWidgets('an answer about an earlier bill is not kept for the one in hand',
      (WidgetTester tester) async {
    await openTheBill(tester);
    await put(tester, of(1, 'Cream', 100));
    await put(tester, of(2, 'Mask', 50));
    expect(server.questions, hasLength(2));

    await answer(tester, 0, 1, tax: 15);
    expect(till.modifiedCart, isNull);
    expect(till.isTaxAwaited, isTrue);

    await answer(tester, 1, 2, tax: 22.5);
    expect(till.modifiedCart!.modifiedCart!.single.id, 2);
    expect(till.isTaxAwaited, isFalse);
  });

  testWidgets('no money is taken while the sum is still being asked for',
      (WidgetTester tester) async {
    await openTheBill(tester);
    await put(tester, of(1, 'Cream', 100));

    FilledButton pay() => tester.widget(find.byType(FilledButton));
    expect(pay().onPressed, isNull);
    await answer(tester, 0, 1, tax: 15);
    expect(pay().onPressed, isNotNull);
  });

  testWidgets(
      'where the tax was not answered the goods of this bill are sold, never those of the one before',
      (WidgetTester tester) async {
    await openTheBill(tester);
    await put(tester, of(1, 'Cream', 100));
    await answer(tester, 0, 1, tax: 15);

    till.removeFromCart(0);
    await put(tester, of(2, 'Mask', 50, quantity: 3));
    server.questions.last.complete(ApiResponse.withError('no answer'));
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.widgetWithText(FilledButton, 'Record the sale'));
    await tester.pump(const Duration(milliseconds: 700));

    final ModifiedCart sold = server.sales.single.modifiedCart!.single;
    expect((sold.id, sold.quantity, sold.price), (2, 3, 50));
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets(
      'a sale that is put aside keeps its customer, its discount and its time, and the next one is a walk-in',
      (WidgetTester tester) async {
    await openTheBill(tester);
    await put(tester, of(1, 'Cream', 100));
    customers.setCustomerInfo(4, 'Layla', '0500', true, 80);
    till.setExtraDiscountAmount(10, type: 'percent');
    await tester.pump();

    await tester.tap(find.descendant(
        of: find.byType(BillFootWidget),
        matching: find.byIcon(Icons.pause_rounded)));
    await tester.pump(const Duration(milliseconds: 700));

    expect(till.lines, isEmpty);
    expect(PosCustomerId.isWalkIn(customers.customerId), isTrue);
    expect(till.currentCartModel!.userId, 0);

    final TemporaryCartListModel held =
        TemporaryCartListModel.fromJson(server.stored.single.toJson());
    expect((held.userId, held.customerName, held.customerBalance),
        (4, 'Layla', 80));
    expect((held.extraDiscount, held.extraDiscountType), (10, 'percent'));
    expect(held.heldAt, isNotNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets(
      'taking up a sale puts the one in hand aside instead of losing it',
      (WidgetTester tester) async {
    await openTheBill(tester);
    await put(tester, of(1, 'Cream', 100));
    till.addToHoldUserList();
    customers.serveAWalkIn();
    await put(tester, of(2, 'Mask', 50));

    till.resumeHoldOrder(till.customerCartList.single, 0);
    await tester.pump(const Duration(milliseconds: 600));

    expect(till.lines.single.product!.name, 'Cream');
    expect(till.customerCartList.single.lines.single.product!.name, 'Mask');
  });
}
