import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_setup_bottom_sheet.dart';

import '../support/a_page_with_words.dart';
import 'support/an_order_and_its_server.dart';

/// The sheet that sets an order up keeps what is wrong beside its field, sends only what belongs to the
/// chosen way of delivery, and stays where it is when the server refuses.
void main() {
  late OrderServer server;

  Future<void> open(WidgetTester tester, Order order) async {
    server = OrderServer();
    final OrderDesk desk = OrderDesk(server);
    desk.details.initOrderStatusList('sellerwise_shipping');
    await desk.open(
      tester,
      (BuildContext context) => TextButton(
        onPressed: () => OrderSetupBottomSheet.show(context,
            order: order, isOnlyDigital: false),
        child: const Text('Open'),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> touch(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words));
    await tester.tap(find.text(words));
    await tester.pumpAndSettle();
  }

  /// The message that hangs over everything goes by itself.
  Future<void> letTheMessageGo(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 8));

  testWidgets('says that nothing was changed instead of sending it',
      (WidgetTester tester) async {
    await open(tester, anOrder());
    await touch(tester, 'Update');

    expect(find.text('You have not changed anything yet.'), findsOneWidget);
    expect(server.changes, isEmpty);
  });

  testWidgets('wants a courier where the shop brings the order itself',
      (WidgetTester tester) async {
    await open(tester, anOrder());
    await touch(tester, 'Your own');
    await touch(tester, 'Update');

    expect(find.text('Choose who delivers it.'), findsOneWidget);
    expect(server.changes, isEmpty);
  });

  testWidgets('sends the courier and leaves out what belongs to a company',
      (WidgetTester tester) async {
    await open(
        tester,
        anOrder(<String, Object?>{
          'third_party_delivery_service_name': 'Fast Parcels',
          'third_party_delivery_tracking_id': 'FP-1',
        }));
    await touch(tester, 'Your own');
    await touch(tester, 'Omar Salem');
    await touch(tester, 'Update');

    expect(server.changes.single, <String, dynamic>{
      'order_id': 102999,
      'order_status': 'pending',
      'payment_status': 'unpaid',
      'delivery_type': 'by_self_delivery_man',
      'delivery_man_id': 12,
    });
    expect(find.byType(OrderSetupBottomSheet), findsNothing);
    await letTheMessageGo(tester);
  });

  testWidgets('stays open with what was chosen when the server refuses',
      (WidgetTester tester) async {
    await open(tester, anOrder());
    server.toAChange = answered(<String, Object>{
      'success': 0,
      'message': 'The offline payment is not confirmed yet',
    });
    await touch(tester, 'Paid');
    await touch(tester, 'Update');

    expect(server.changes.single['payment_status'], 'paid');
    expect(find.byType(OrderSetupBottomSheet), findsOneWidget);
    expect(
        find.text('The offline payment is not confirmed yet'), findsOneWidget);
    await letTheMessageGo(tester);
  });

  testWidgets('asks nothing about the way where the platform delivers',
      (WidgetTester tester) async {
    await open(
        tester,
        anOrder(<String, Object?>{
          'shipping_responsibility': 'inhouse_shipping',
        }));
    expect(find.text('Your own'), findsNothing);
  });
}
