import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';

import '../support/a_page_with_words.dart';
import 'support/an_order_and_its_server.dart';

void main() {
  group('the next step', () {
    const Map<String, OrderStep?> ofTheShop = <String, OrderStep?>{
      'pending': OrderStep.accept,
      'confirmed': OrderStep.prepare,
      'processing': OrderStep.send,
      'out_for_delivery': OrderStep.arrive,
      'delivered': null,
      'returned': null,
      'failed': null,
      'canceled': null,
    };

    for (final MapEntry<String, OrderStep?> stand in ofTheShop.entries) {
      test('after ${stand.key} is ${stand.value?.name ?? 'none'}', () {
        final Order order =
            anOrder(<String, Object?>{'order_status': stand.key});
        expect(OrderStep.after(order), stand.value);
      });
    }

    test('of an order the platform delivers ends once it is prepared', () {
      Order inTheirHands(String status) => anOrder(<String, Object?>{
            'order_status': status,
            'shipping_responsibility': 'inhouse_shipping',
          });

      expect(OrderStep.after(inTheirHands('confirmed')), OrderStep.prepare);
      expect(OrderStep.after(inTheirHands('processing')), isNull);
      expect(OrderStep.after(inTheirHands('out_for_delivery')), isNull);
    });

    test('of a sale at the till is none', () {
      expect(OrderStep.after(anOrder(<String, Object?>{'order_type': 'POS'})),
          isNull);
    });

    test('leads on from where the step before it ended', () {
      for (int at = 1; at < OrderStep.values.length; at++) {
        expect(OrderStep.values[at].from, OrderStep.values[at - 1].to);
      }
    });
  });

  group('the sheet that asks', () {
    late OrderServer server;
    late OrderDesk desk;

    Future<void> ask(WidgetTester tester, Widget sheet) async {
      server = OrderServer();
      desk = OrderDesk(server);
      await desk.open(tester, (_) => sheet);
    }

    testWidgets('moves nothing until it is told to, and then this order only',
        (WidgetTester tester) async {
      await ask(tester,
          OrderStepSheetWidget(order: anOrder(), step: OrderStep.accept));
      expect(find.text('Order 102999'), findsOneWidget);
      expect(server.changes, isEmpty);

      await tester.tap(find.text('Accept the order'));
      await tester.pumpAndSettle();
      expect(server.changes, <Map<String, dynamic>>[
        <String, dynamic>{
          'order_id': 102999,
          'order_status': 'confirmed',
          'payment_status': 'unpaid',
        }
      ]);
      expect(find.text('Order accepted'), findsOneWidget);
    });

    testWidgets('makes the list be read again, once it is done',
        (WidgetTester tester) async {
      await ask(tester,
          OrderStepSheetWidget(order: anOrder(), step: OrderStep.accept));
      final int movedBefore = desk.orders.movedOn.value;
      await tester.tap(find.text('Accept the order'));
      await tester.pumpAndSettle();

      expect(server.pagesAsked, <(int, String)>[(1, 'all')]);
      expect(desk.orders.movedOn.value, movedBefore + 1);
    });

    testWidgets('tells the words of the server when it refuses',
        (WidgetTester tester) async {
      await ask(tester,
          OrderStepSheetWidget(order: anOrder(), step: OrderStep.accept));
      server.toAChange = answered(<String, Object>{
        'success': 0,
        'message': 'This order was cancelled a moment ago',
      });
      await tester.tap(find.text('Accept the order'));
      await tester.pumpAndSettle();

      expect(
          find.text('This order was cancelled a moment ago'), findsOneWidget);
      expect(find.text('Order accepted'), findsNothing);
      expect(server.pagesAsked, isEmpty);
    });

    testWidgets('asks before an order is cancelled',
        (WidgetTester tester) async {
      await ask(tester, CancelOrderSheetWidget(order: anOrder()));
      expect(find.byType(FilledButton), findsNothing);
      expect(server.changes, isEmpty);

      await tester.tap(find.text('Cancel the order'));
      await tester.pumpAndSettle();
      expect(server.changes.single['order_status'], 'canceled');
    });
  });
}
