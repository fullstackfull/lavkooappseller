import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/settlement_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/services/order_edit_service_interface.dart';

import '../support/a_page_of_the_shop.dart';
import '../support/a_page_with_words.dart';
import 'support/an_order_and_its_server.dart';

/// SEL-05: what an edit left open is settled where the amount stands.
class _Till implements OrderEditServiceInterface {
  final List<Map<String, Object>> returned = <Map<String, Object>>[];
  final List<int> received = <int>[];
  ApiResponse answer =
      answered(<String, Object>{'status': 'success', 'message': 'ok'});

  @override
  Future<ApiResponse> returnAmountToCustomer(
      {required int orderId,
      required double amount,
      required String way,
      required String note}) async {
    returned.add(<String, Object>{
      'order': orderId,
      'amount': amount,
      'way': way,
      'note': note
    });
    return answer;
  }

  @override
  Future<ApiResponse> markDueAmountAsPaid(int orderId) async {
    received.add(orderId);
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoService implements OrderDetailsServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReadsAgain extends OrderDetailsController {
  _ReadsAgain() : super(orderDetailsServiceInterface: _NoService());

  int times = 0;

  @override
  Future<void> readOrderAgain(String orderID) async => times++;

  @override
  Future<void> getOrderBreakdown(String orderID) async {}
}

void main() {
  late _Till till;
  late _ReadsAgain details;

  Future<void> open(WidgetTester tester, Map<String, Object?> edit,
      {bool isGuest = false}) async {
    till = _Till();
    details = _ReadsAgain();
    final OrderDetailsModel line = OrderDetailsModel.fromJson(<String, dynamic>{
      'id': 1,
      'order_id': 102999,
      'qty': 1,
      'price': 10,
      'tax': 0,
      'discount': 0,
      'order': anOrderAsWritten(
          <String, Object?>{'edited_status': 1, 'is_guest': isGuest}),
      'latest_edit_history': edit,
    });
    await openInTheShop(tester, (_) => SettlementTicketWidget(line: line),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<OrderDetailsController>.value(value: details),
          ChangeNotifierProvider<OrderEditController>(
              create: (_) =>
                  OrderEditController(orderEditServiceInterface: till)),
        ]);
    await tester.pumpAndSettle();
  }

  const Map<String, Object?> cheaper = <String, Object?>{
    'order_return_amount': 40,
    'order_return_payment_status': 'pending',
  };

  testWidgets('money that goes back needs a word on how, and goes back once',
      (WidgetTester tester) async {
    await open(tester, cheaper);
    await tester.tap(find.text('Return the difference'));
    await tester.pumpAndSettle();

    final Finder send =
        find.widgetWithText(FilledButton, 'Return the difference');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(till.returned, isEmpty, reason: 'nothing was written about it yet');

    await tester.enterText(find.byType(TextFormField), 'transfer 118');
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(till.returned, <Map<String, Object>>[
      <String, Object>{
        'order': 102999,
        'amount': 40.0,
        'way': 'manually',
        'note': 'transfer 118'
      }
    ]);
    expect(find.text('The difference has gone back to the customer'),
        findsOneWidget);
    expect(details.times, 1);
  });

  testWidgets('a refusal is told and what was typed stays',
      (WidgetTester tester) async {
    await open(tester, cheaper);
    till.answer = ApiResponse.withError('The amount was returned already');
    await tester.tap(find.text('Return the difference'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'transfer 118');
    await tester.pumpAndSettle();
    await tester
        .tap(find.widgetWithText(FilledButton, 'Return the difference'));
    await tester.pumpAndSettle();

    expect(find.text('The amount was returned already'), findsOneWidget);
    expect(find.text('transfer 118'), findsOneWidget);
    expect(details.times, 0);
  });

  testWidgets('cash is recorded only for a balance that is paid in cash',
      (WidgetTester tester) async {
    await open(tester, const <String, Object?>{
      'order_due_amount': 60,
      'order_due_payment_status': 'unpaid'
    });
    expect(find.text('I have the cash'), findsNothing);

    await open(tester, const <String, Object?>{
      'order_due_amount': 60,
      'order_due_payment_status': 'unpaid',
      'order_due_payment_method': 'cash_on_delivery',
    });
    await tester.tap(find.text('I have the cash'));
    await tester.pumpAndSettle();
    expect(till.received, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'I have the cash'));
    await tester.pumpAndSettle();
    expect(till.received, <int>[102999]);
  });

  testWidgets('nothing is asked about what was settled',
      (WidgetTester tester) async {
    await open(tester, const <String, Object?>{
      'order_due_amount': 60,
      'order_due_payment_status': 'paid',
      'order_due_payment_method': 'cash_on_delivery',
      'order_return_amount': 40,
      'order_return_payment_status': 'returned',
    });
    expect(find.byType(OutlinedButton), findsNothing);
  });
}
