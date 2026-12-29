import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/services/order_edit_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import '../support/a_page_of_the_shop.dart';
import '../support/a_page_with_words.dart';
import 'support/an_order_and_its_server.dart';

/// Reckons an order: every piece costs ten, whatever it is.
class _ReckoningServer implements OrderEditServiceInterface {
  final List<Map<String, int>> asked = <Map<String, int>>[];
  String? refusal;

  /// Where a test answers itself, the questions wait here.
  List<Completer<ApiResponse>>? waiting;

  @override
  Future<ApiResponse> editOrderValidation(
      {required Map<String, dynamic> data}) {
    final Map<String, int> pieces = <String, int>{
      for (final Map<String, dynamic> line
          in (jsonDecode(data['products'] as String) as List<dynamic>)
              .cast<Map<String, dynamic>>())
        '${line['id']}${line['variant']}': line['quantity'] as int,
    };
    asked.add(pieces);
    if (waiting != null) {
      waiting!.add(Completer<ApiResponse>());
      return waiting!.last.future;
    }

    return Future<ApiResponse>.value(refusal == null
        ? sumOf(pieces.values.fold(0, (int all, int one) => all + one) * 10)
        : answered(<String, Object?>{'status': 'error', 'message': refusal}));
  }

  static ApiResponse sumOf(num amount) => answered(<String, Object?>{
        'status': 'success',
        'order_amount': amount,
        'edit_due_amount': 0,
        'order_return_amount': 0,
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

OrderDetailsModel _aLine(int product, String name, {int pieces = 1}) =>
    OrderDetailsModel.fromJson(<String, dynamic>{
      'id': product,
      'order_id': 102999,
      'product_id': product,
      'qty': pieces,
      'price': 10,
      'tax': 0,
      'discount': 0,
      'variant': '',
      'current_price': 10,
      'current_stock': 4,
      'product_details': <String, dynamic>{
        'id': product,
        'name': name,
        'product_type': 'physical',
        'unit_price': 10,
        'minimum_order_qty': 1,
      },
      'order': anOrderAsWritten(<String, Object?>{'order_amount': 30}),
    });

void main() {
  late _ReckoningServer server;
  late OrderEditController edit;

  setUp(() {
    server = _ReckoningServer();
    edit = OrderEditController(orderEditServiceInterface: server);
  });

  Future<void> open(WidgetTester tester) async {
    await openInTheShop(
      tester,
      (_) => EditProductScreen(orderDetails: <OrderDetailsModel>[
        _aLine(1, 'Rose water', pieces: 2),
        _aLine(2, 'Amber mask'),
      ]),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<OrderEditController>.value(value: edit),
      ],
    );
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  bool maySave(WidgetTester tester) =>
      tester
          .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Save changes'))
          .onPressed !=
      null;

  testWidgets('a line that is touched is reckoned by the server and told apart',
      (WidgetTester tester) async {
    await open(tester);
    expect(server.asked, <Map<String, int>>[
      <String, int>{'1': 2, '2': 1}
    ]);
    expect(maySave(tester), isFalse, reason: 'nothing was changed yet');

    final Finder pieces = find.byType(LavkooStepperWidget).first;
    await tester.tap(
        find.descendant(of: pieces, matching: find.byIcon(Icons.add_rounded)));
    await tester.pump();
    await tester.tap(
        find.descendant(of: pieces, matching: find.byIcon(Icons.add_rounded)));
    await settle(tester);

    expect(server.asked, hasLength(2),
        reason: 'two touches in a row are one question');
    expect(server.asked.last, <String, int>{'1': 4, '2': 1});
    expect(find.text('That is all there is in stock'), findsOneWidget);
    expect(maySave(tester), isTrue);
  });

  testWidgets('what the order held is crossed out and can be put back',
      (WidgetTester tester) async {
    await open(tester);

    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await settle(tester);
    expect(find.text('Taken out'), findsOneWidget);
    expect(server.asked.last, <String, int>{'1': 2});
    expect(find.byIcon(Icons.close_rounded), findsNothing,
        reason: 'the last thing of an order stays in it');

    await tester.tap(find.text('Put it back'));
    await settle(tester);
    expect(server.asked.last, <String, int>{'1': 2, '2': 1});
    expect(maySave(tester), isFalse, reason: 'it is as it was');
  });

  testWidgets(
      'the same kind of a product is one line, however often it is added',
      (WidgetTester tester) async {
    await open(tester);
    final Product product = Product.fromJson(<String, dynamic>{
      'id': 3,
      'name': 'Oud soap',
      'product_type': 'physical',
      'unit_price': 10,
      'current_stock': 9,
      'minimum_order_qty': 1,
    });
    final ProductChoice only = ProductChoice.of(product).first;

    edit
      ..addToCart(product, only, 1)
      ..addToCart(product, only, 3);
    await settle(tester);

    expect(edit.cartList, hasLength(3));
    expect(server.asked.last, <String, int>{'1': 2, '2': 1, '3': 3});

    edit.addToCart(product, only, 0);
    await settle(tester);
    expect(server.asked.last, <String, int>{'1': 2, '2': 1});
  });

  testWidgets(
      'an order the server will not have cannot be saved, and it says why',
      (WidgetTester tester) async {
    await open(tester);
    server.refusal = 'Only four are left';

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await settle(tester);

    expect(find.text('Only four are left'), findsOneWidget);
    expect(maySave(tester), isFalse);
  });

  testWidgets('an answer to an earlier question is not listened to',
      (WidgetTester tester) async {
    await open(tester);
    server.waiting = <Completer<ApiResponse>>[];

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(server.waiting, hasLength(2));

    server.waiting!.last.complete(_ReckoningServer.sumOf(50));
    await tester.pump();
    server.waiting!.first.complete(_ReckoningServer.sumOf(40));
    await tester.pumpAndSettle();

    expect(edit.sum!.amount, 50);
    expect(edit.isLoading, isFalse);
  });
}
